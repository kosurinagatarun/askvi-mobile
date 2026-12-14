import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'env.dart';

/// Text in both languages. Arabic falls back to English when admin left it empty.
class OText {
  const OText(this.en, this.ar);
  final String en, ar;
  String of(String language) => language == 'ar' && ar.isNotEmpty ? ar : en;
}

/// One intro slide, or the welcome screen, as admin set it.
class OScreen {
  const OScreen({required this.id, required this.ribbons, required this.hand, required this.title, required this.body, this.photo});
  final String id;

  /// 'right', 'left' or 'both'.
  final String ribbons;
  final OText hand, title, body;

  /// A path under /api/mobile/v1/content/photos/, or null for no picture.
  final String? photo;
}

class OnboardingContent {
  const OnboardingContent({required this.version, this.intro, this.welcome});
  final int version;

  /// Null: use the built-in slides. Empty: no slides at all.
  final List<OScreen>? intro;

  /// Null: use the built-in welcome screen.
  final OScreen? welcome;

  static final _photo = RegExp(r'^/api/mobile/v1/content/photos/[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$');

  /// Reads what the server sent. Anything that does not fit is dropped, never trusted:
  /// the app only ever fetches pictures from its own server, at the one known path.
  static OnboardingContent? parse(Object? json) {
    try {
      if (json is! Map) return null;
      final version = json['version'];
      OText text(Object? v, int max) {
        final m = v is Map ? v : const {};
        String one(Object? s) => s is String ? s.trim().substring(0, s.trim().length > max ? max : s.trim().length) : '';
        return OText(one(m['en']), one(m['ar']));
      }

      OScreen? screen(Object? v) {
        if (v is! Map) return null;
        final title = text(v['title'], 90), body = text(v['body'], 320);
        if (title.en.isEmpty || body.en.isEmpty) return null;
        final photo = v['photo'];
        final ribbons = v['ribbons'];
        return OScreen(
          id: v['id'] is String ? v['id'] as String : '',
          ribbons: ribbons == 'left' || ribbons == 'both' ? ribbons as String : 'right',
          hand: text(v['hand'], 40),
          title: title,
          body: body,
          photo: photo is String && _photo.hasMatch(photo) ? photo : null,
        );
      }

      final intro = json['intro'];
      return OnboardingContent(
        version: version is int ? version : 0,
        intro: intro is List ? [for (final s in intro.take(6)) ?screen(s)] : null,
        welcome: screen(json['welcome']),
      );
    } catch (_) {
      return null;
    }
  }
}

/// The intro and welcome content from the server, with the screens the app was built
/// with as the fallback. The copy kept on the phone is read when the app starts, and
/// a fresh one is fetched in the background for the next start.
class Onboarding {
  const Onboarding({this.content, this.directory});
  final OnboardingContent? content;
  final Directory? directory;

  static const none = Onboarding();

  static Future<Onboarding> start({required bool pending}) async {
    if (!Env.hasApi) return none;
    try {
      final dir = Directory('${(await getApplicationSupportDirectory()).path}/onboarding');
      await dir.create(recursive: true);
      final file = File('${dir.path}/content.json');
      var content = await file.exists() ? OnboardingContent.parse(jsonDecode(await file.readAsString())) : null;
      if (content == null && pending) {
        // Nothing kept yet and the screens are about to show: wait a moment, no longer.
        content = await refresh(dir, wait: const Duration(milliseconds: 1500));
      } else {
        unawaited(refresh(dir));
      }
      return Onboarding(content: content, directory: dir);
    } catch (_) {
      return none;
    }
  }

  /// Fetches the content, keeps it and its pictures on the phone, and returns it. Never throws.
  static Future<OnboardingContent?> refresh(Directory dir, {Duration wait = const Duration(seconds: 6), Dio? dio}) async {
    try {
      final client = dio ?? Dio(BaseOptions(baseUrl: Env.apiBase, connectTimeout: const Duration(seconds: 4), receiveTimeout: wait));
      final res = await client
          .get<String>('/api/mobile/v1/content/onboarding', options: Options(responseType: ResponseType.plain))
          .timeout(wait + const Duration(seconds: 2));
      if (res.statusCode != 200 || res.data == null) return null;
      final content = OnboardingContent.parse(jsonDecode(res.data!));
      if (content == null) return null;
      final wanted = {
        for (final s in [...?content.intro, ?content.welcome]) ?_idOf(s.photo),
      };
      for (final id in wanted) {
        final f = File('${dir.path}/$id');
        if (await f.exists()) continue;
        try {
          final bytes = await client.get<List<int>>(
            '/api/mobile/v1/content/photos/$id',
            options: Options(responseType: ResponseType.bytes),
          );
          if (bytes.statusCode == 200 && bytes.data != null && bytes.data!.length <= 1048576) await f.writeAsBytes(bytes.data!);
        } catch (_) {} // The picture is fetched over the network when it is shown.
      }
      await File('${dir.path}/content.json').writeAsString(res.data!);
      await for (final f in dir.list()) {
        final name = f.uri.pathSegments.last;
        if (name != 'content.json' && !wanted.contains(name)) await f.delete();
      }
      return content;
    } catch (_) {
      return null;
    }
  }

  static String? _idOf(String? photo) => photo?.split('/').last;

  /// The picture on the phone if it was kept, otherwise the one on the server.
  ImageProvider? photoFor(OScreen screen) {
    final id = _idOf(screen.photo);
    if (id == null) return null;
    final f = directory == null ? null : File('${directory!.path}/$id');
    return f != null && f.existsSync() ? FileImage(f) : NetworkImage('${Env.apiBase}${screen.photo}');
  }
}

final onboardingProvider = Provider<Onboarding>((_) => Onboarding.none);
