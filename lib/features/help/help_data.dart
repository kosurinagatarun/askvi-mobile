import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../workspace/workspace.dart';

/// Help centre data from GET /api/mobile/v1/help and /help/{id}.
/// The last good answer of each request is kept in memory only, so a dropped connection still shows something.
class HelpRepository {
  HelpRepository(this._workspace);
  final Workspace _workspace;

  static final Map<String, Json> _lists = {};
  static final Map<String, Json> _articles = {};

  /// True when the answer came from memory because the request failed.
  static final Set<String> _stale = {};
  static bool wasStale(String key) => _stale.contains(key);

  static String listKey(String query, String lang) => '${query.trim().toLowerCase()}|$lang';

  Future<Json> list(String query, String lang) async {
    final key = listKey(query, lang);
    final q = Uri.encodeQueryComponent(query.trim());
    try {
      final data = await _workspace.get('/help?q=$q&platform=app&lang=$lang');
      _lists[key] = data;
      _stale.remove('l:$key');
      return data;
    } catch (_) {
      final kept = _lists[key];
      if (kept == null) rethrow;
      _stale.add('l:$key');
      return kept;
    }
  }

  Future<Json> article(String id, String lang) async {
    final key = '$id|$lang';
    try {
      final data = await _workspace.get('/help/${Uri.encodeComponent(id)}?lang=$lang');
      _articles[key] = data;
      _stale.remove('a:$key');
      return data;
    } catch (_) {
      final kept = _articles[key];
      if (kept == null) rethrow;
      _stale.add('a:$key');
      return kept;
    }
  }
}

final helpRepositoryProvider = Provider<HelpRepository>((ref) => HelpRepository(ref.watch(workspaceProvider)));

/// Key is "query|lang".
final helpListProvider = FutureProvider.autoDispose.family<Json, String>((ref, key) {
  final i = key.lastIndexOf('|');
  return ref.watch(helpRepositoryProvider).list(key.substring(0, i), key.substring(i + 1));
});

/// Key is "id|lang".
final helpArticleProvider = FutureProvider.autoDispose.family<Json, String>((ref, key) {
  final i = key.lastIndexOf('|');
  return ref.watch(helpRepositoryProvider).article(key.substring(0, i), key.substring(i + 1));
});

/// A question waiting for the Ask Vi tab: the tab puts it in the message box and clears it.
class ViPrefill extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String? text) => state = text;
}

final viPrefillProvider = NotifierProvider<ViPrefill, String?>(ViPrefill.new);
