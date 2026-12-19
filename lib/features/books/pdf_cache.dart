/// PDFs already fetched, so Preview, Download and Share of one document ask the server once.
/// Anything saved in the app makes them stale; so does ten minutes, for changes made on the website.
class PdfCache {
  static int _writes = 0;

  /// Called for every change the app sends to the server.
  static void changed() => _writes++;

  final _kept = <String, ({int writes, DateTime at, Future<Map<String, dynamic>> file})>{};
  final _ready = <String>{};

  bool _fresh(String key) {
    final hit = _kept[key];
    return hit != null && hit.writes == _writes && DateTime.now().difference(hit.at) < const Duration(minutes: 10);
  }

  bool ready(String key) => _fresh(key) && _ready.contains(key);

  Future<Map<String, dynamic>> fetch(String key, Future<Map<String, dynamic>> Function() load) {
    if (_fresh(key)) return _kept[key]!.file;
    _ready.remove(key);
    final file = load();
    _kept[key] = (writes: _writes, at: DateTime.now(), file: file);
    file.then((_) => _ready.add(key), onError: (Object _) {
      _kept.remove(key);
    });
    return file;
  }
}
