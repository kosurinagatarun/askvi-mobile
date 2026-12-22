import 'package:flutter/foundation.dart';
import 'dart:typed_data';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../books/pdf_cache.dart';
import '../../core/api_client.dart';
import '../../core/env.dart';
import '../../design/adaptive/states.dart';
import '../../l10n/l10n.dart';
import '../company/intake.dart';
import 'demo_workspace.dart';

typedef Json = Map<String, dynamic>;

/// The signed-in workspace calls. Screens read the server's JSON as it is.
abstract class Workspace {
  Future<Json> get(String path);
  Future<Json> post(String path, Json body, {Duration? wait});
  Future<Json> put(String path, Json body);
  Future<Json> patch(String path, Json body);

  /// Sends one file as `file`: a receipt to read, or to keep with a document.
  Future<Json> file(String path, PickedDocument document);

  /// A file to go with a chat message. Answers with its `id` and `name`.
  Future<Json> attach(PickedDocument document, {String? companyId});
  Future<void> upload(String companyId, String type, PickedDocument document, {String? expiry});

  /// A spoken question as text.
  Future<String> hear(PickedDocument audio, String sessionId);

  /// Raw audio (16 kHz mono 16-bit) for live dictation. Answers with the words so far.
  Future<Json> sendBytes(String path, Uint8List bytes);

  /// A whole recording, used when live words are not available.
  Future<Json> dictateWhole(PickedDocument audio, String language);
  Future<void> delete(String path);
  Future<void> ticketFile(String ticketId, PickedDocument document, {String? messageId});
}

class ApiWorkspace implements Workspace {
  ApiWorkspace(this._api);
  final ApiClient _api;

  @override
  Future<Json> get(String path) => _api.send(path);

  @override
  Future<Json> post(String path, Json body, {Duration? wait}) {
    if (!path.endsWith('/pdf')) PdfCache.changed();
    return _api.send(path, method: 'POST', data: body, receiveTimeout: wait);
  }

  @override
  Future<Json> put(String path, Json body) {
    PdfCache.changed();
    return _api.send(path, method: 'PUT', data: body);
  }

  @override
  Future<Json> patch(String path, Json body) {
    PdfCache.changed();
    return _api.send(path, method: 'PATCH', data: body);
  }

  @override
  Future<Json> file(String path, PickedDocument document) => _api.send(
    path,
    method: 'POST',
    data: FormData.fromMap({
      'file': MultipartFile.fromBytes(document.bytes, filename: document.name, contentType: DioMediaType.parse(fileType(document.name))),
    }),
    receiveTimeout: const Duration(seconds: 90),
  );

  @override
  Future<Json> attach(PickedDocument document, {String? companyId}) => _api.send(
    '/chats/attachments',
    method: 'POST',
    data: FormData.fromMap({'companyId': ?companyId, 'file': MultipartFile.fromBytes(document.bytes, filename: document.name)}),
    receiveTimeout: const Duration(seconds: 60),
  );

  @override
  Future<void> upload(String companyId, String type, PickedDocument document, {String? expiry}) async {
    await _api.send(
      '/companies/$companyId/documents',
      method: 'POST',
      data: FormData.fromMap({'type': type, 'file': MultipartFile.fromBytes(document.bytes, filename: document.name), if (expiry != null) 'expiry': expiry}),
      receiveTimeout: const Duration(seconds: 60),
    );
  }

  @override
  Future<String> hear(PickedDocument audio, String sessionId) async {
    final answer = await _api.send(
      '/voice',
      method: 'POST',
      data: FormData.fromMap({'sessionId': sessionId, 'audio': MultipartFile.fromBytes(audio.bytes, filename: audio.name)}),
      receiveTimeout: const Duration(seconds: 60),
    );
    return answer['text'] as String? ?? '';
  }

  @override
  Future<Json> sendBytes(String path, Uint8List bytes) =>
      _api.send(path, method: 'POST', data: bytes, receiveTimeout: const Duration(seconds: 15));

  @override
  Future<Json> dictateWhole(PickedDocument audio, String language) => _api.send(
    '/dictate',
    method: 'POST',
    data: FormData.fromMap({'language': language, 'audio': MultipartFile.fromBytes(audio.bytes, filename: audio.name)}),
    receiveTimeout: const Duration(seconds: 90),
  );

  @override
  Future<void> delete(String path) async {
    PdfCache.changed();
    await _api.send(path, method: 'DELETE');
  }

  @override
  Future<void> ticketFile(String ticketId, PickedDocument document, {String? messageId}) async {
    await _api.send(
      '/tickets/$ticketId/files',
      method: 'POST',
      data: FormData.fromMap({'messageId': ?messageId, 'file': MultipartFile.fromBytes(document.bytes, filename: document.name)}),
      receiveTimeout: const Duration(seconds: 60),
    );
  }
}

/// The server checks the type a file says it is.
String fileType(String name) => switch (name.split('.').last.toLowerCase()) {
  'pdf' => 'application/pdf',
  'png' => 'image/png',
  'jpg' || 'jpeg' => 'image/jpeg',
  'webp' => 'image/webp',
  'heic' || 'heif' => 'image/heic',
  _ => 'application/octet-stream',
};

final workspaceProvider = Provider<Workspace>((ref) => Env.hasApi ? ApiWorkspace(ref.watch(apiClientProvider)) : DemoWorkspace());

/// One GET, by path. Dropped when no screen shows it, so one account's data
/// can never appear under another.
final remoteProvider = FutureProvider.autoDispose.family<Json, String>(
  (ref, path) => ref.watch(workspaceProvider).get(path),
  retry: (_, _) => null,
);

/// Loading, error, retry and data for one GET.
class Remote extends ConsumerWidget {
  const Remote(this.path, {super.key, required this.builder});
  final String path;
  final Widget Function(Json data, Future<void> Function() refresh) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ApAsync<Json>(
    value: ref.watch(remoteProvider(path)),
    onRetry: () => ref.invalidate(remoteProvider(path)),
    data: (data) => builder(data, () => ref.refresh(remoteProvider(path).future)),
  );
}

List<Json> rowsOf(Object? value) => value is List ? value.whereType<Map>().map((m) => m.cast<String, dynamic>()).toList() : const [];

/// Opens a file link outside the app (browser or the phone's viewer).
final linkOpenerProvider = Provider<Future<bool> Function(Uri)>(
  (ref) => (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

void toast(BuildContext context, String message) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

/// Runs a change and says plainly if it did not happen. Returns whether it did.
Future<bool> attempt(BuildContext context, Future<void> Function() change) async {
  final l = context.l10n;
  try {
    await change();
    return true;
  } catch (e) {
    if (context.mounted) {
      final reason = e is ApiException && e.error == ApiError.rejected ? e.code : null;
      toast(context, switch (reason) {
        'too_large' => l.scanTooLarge,
        'unsupported' => l.scanUnsupported,
        // Sentences from the server are shown; short codes are not.
        final text? when text.contains(' ') => text,
        _ => describeError(l, e).$1,
      });
    }
    return false;
  }
}

/// Signs a file link request and opens it.
Future<void> openFile(BuildContext context, WidgetRef ref, String path) async {
  final open = ref.read(linkOpenerProvider);
  final l = context.l10n;
  await attempt(context, () async {
    final url = Uri.tryParse((await ref.read(workspaceProvider).get(path))['url'] as String? ?? '');
    if (url == null || !(url.isScheme('https') || url.isScheme('http')) || !await open(url)) {
      if (context.mounted) toast(context, l.cannotOpen);
    }
  });
}

/// Fetches a file through its signed link and puts it where the person chooses.
Future<void> downloadFile(BuildContext context, WidgetRef ref, String path, String name, Future<bool> Function(String, Uint8List) save, {bool toastSaved = true}) async {
  final l = context.l10n;
  var saved = false;
  final ok = await attempt(context, () async {
    final url = Uri.tryParse((await ref.read(workspaceProvider).get(path))['url'] as String? ?? '');
    if (url == null || !url.isScheme('https')) {
      if (context.mounted) toast(context, l.cannotOpen);
      return;
    }
    final client = HttpClient();
    try {
      final response = await (await client.getUrl(url)).close();
      if (response.statusCode != 200) throw const HttpException('download failed');
      final bytes = Uint8List.fromList(await response.expand((c) => c).toList());
      saved = await save(name, bytes);
    } finally {
      client.close();
    }
  });
  if (ok && saved && toastSaved && context.mounted) toast(context, l.pdfSaved);
}
