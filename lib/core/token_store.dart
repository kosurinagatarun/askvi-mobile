import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class Tokens {
  const Tokens(this.access, this.refresh, this.expiresAt, {this.needsTwoStep = false});
  final String access;
  final String refresh;
  final DateTime expiresAt;

  /// The email or Google step is done, the authenticator code is not.
  final bool needsTwoStep;
  bool get expiringSoon => DateTime.now().isAfter(expiresAt.subtract(const Duration(seconds: 60)));
}

abstract class TokenStore {
  Future<Tokens?> read();
  Future<void> write(Tokens t);
  Future<void> clear();
}

class SecureTokenStore implements TokenStore {
  // The data-protection keychain needs a signing team; the Mac login keychain does not.
  static const _s = FlutterSecureStorage(mOptions: MacOsOptions(usesDataProtectionKeychain: false));
  @override
  Future<Tokens?> read() async {
    final a = await _s.read(key: 'access'), r = await _s.read(key: 'refresh'), e = await _s.read(key: 'exp');
    if (a == null || r == null || e == null) return null;
    final two = await _s.read(key: 'twoStep');
    return Tokens(a, r, DateTime.fromMillisecondsSinceEpoch(int.parse(e)), needsTwoStep: two == '1');
  }

  @override
  Future<void> write(Tokens t) async {
    await _s.write(key: 'access', value: t.access);
    await _s.write(key: 'refresh', value: t.refresh);
    await _s.write(key: 'exp', value: t.expiresAt.millisecondsSinceEpoch.toString());
    await _s.write(key: 'twoStep', value: t.needsTwoStep ? '1' : '0');
  }

  @override
  Future<void> clear() => _s.deleteAll();
}

class MemoryTokenStore implements TokenStore {
  Tokens? _t;
  @override
  Future<Tokens?> read() async => _t;
  @override
  Future<void> write(Tokens t) async => _t = t;
  @override
  Future<void> clear() async => _t = null;
}
