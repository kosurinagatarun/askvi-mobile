/// Build-time config: flutter run --dart-define=API_BASE=https://console.askvi.ae
class Env {
  static const apiBase = String.fromEnvironment('API_BASE', defaultValue: '');
  /// With no API_BASE the app runs in demo mode (any 6-digit code signs in).
  static bool get hasApi => apiBase.isNotEmpty;
}
