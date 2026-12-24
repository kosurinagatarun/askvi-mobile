import 'package:flutter/foundation.dart';

/// Build-time config: flutter run --dart-define=API_BASE=https://console.askvi.ae
class Env {
  static const _given = String.fromEnvironment('API_BASE');

  /// The real server. Anything built for people to install always talks to it, even when
  /// API_BASE was forgotten: 1.0.33 to 1.0.36 for Android went out in sample mode that way.
  static const live = 'https://api.askvi.ae';

  static const apiBase = _given != '' ? _given : (kDebugMode ? '' : live);

  /// Sample mode (made-up company, any 6-digit code signs in) exists only in debug runs and tests.
  static const hasApi = apiBase != '';
}
