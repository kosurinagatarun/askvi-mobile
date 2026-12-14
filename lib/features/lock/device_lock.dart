import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

/// The phone's or computer's own lock: fingerprint, face or passcode.
abstract class DeviceLock {
  Future<bool> available();
  Future<bool> authenticate(String reason);
  Future<bool> enabled();
  Future<void> setEnabled(bool on);
}

class PluginDeviceLock implements DeviceLock {
  static const _store = FlutterSecureStorage(mOptions: MacOsOptions(usesDataProtectionKeychain: false));
  static const _key = 'appLock';
  final _auth = LocalAuthentication();

  @override
  Future<bool> available() async {
    try {
      return await _auth.isDeviceSupported();
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await _auth.authenticate(localizedReason: reason, persistAcrossBackgrounding: true);
    } catch (_) {
      return false; // cancelled, or no lock set on the device
    }
  }

  @override
  Future<bool> enabled() async {
    try {
      return await _store.read(key: _key) == '1';
    } catch (_) {
      return false;
    }
  }

  // Signing out clears the whole secure store, this setting included.
  @override
  Future<void> setEnabled(bool on) => _store.write(key: _key, value: on ? '1' : '0');
}

final deviceLockProvider = Provider<DeviceLock>((ref) => PluginDeviceLock());

/// How long the app may be out of sight before it asks again.
final lockAfterProvider = Provider<Duration>((ref) => const Duration(minutes: 1));
