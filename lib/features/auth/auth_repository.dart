import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/env.dart';
import '../../core/token_store.dart';

/// AskVi's own sign-in. The app only knows these calls; what sits behind
/// them on the server can change without an app update.
///   POST /api/mobile/v1/auth/request-code  {email}                 -> 204
///   POST /api/mobile/v1/auth/verify-code   {email, code, device}   -> {access, refresh, expiresIn}
///   POST /api/mobile/v1/auth/refresh       {refresh}               -> {access, refresh, expiresIn}
///   POST /api/mobile/v1/auth/logout        {refresh} + Bearer      -> 204
///   POST /api/mobile/v1/auth/two-step      {code} + Bearer         -> {access, refresh, expiresIn, mfa}
///   GET  /api/mobile/v1/auth/google/start?challenge=…              -> ae.askvi.app://auth#ticket=…
///   POST /api/mobile/v1/auth/google/finish {ticket, verifier}      -> {access, refresh, expiresIn, mfa}
///   POST /api/mobile/v1/auth/apple         {identityToken, nonce, authorizationCode, name} -> same
/// What Apple's own sign-in sheet hands back.
typedef AppleProof = ({String identityToken, String? authorizationCode, String? name});

/// Shows Apple's sheet; null when the person closed it.
typedef AppleSheet = Future<AppleProof?> Function(String nonceHash);

/// Opens the system browser and returns the address the sign-in came back to.
typedef SignInBrowser = Future<String> Function(String url, String callbackScheme);

abstract class AuthRepository {
  bool get signedIn;

  /// Waiting for the authenticator code; not signed in until it is given.
  bool get needsTwoStep;
  Future<void> passTwoStep(String code);

  /// False when the person closed the browser.
  Future<bool> signInWithGoogle(SignInBrowser browser);

  /// False when the person closed Apple's sheet.
  Future<bool> signInWithApple(AppleSheet sheet);
  Stream<bool> get changes;
  Future<String?> accessToken();

  /// A new access token after the server refused [stale], or null if it could not be renewed.
  Future<String?> renew(String stale);
  Future<void> restore();
  Future<void> sendCode(String email);
  /// [name] and [mobile] are sent only when the person is creating an account.
  Future<void> verifyCode(String email, String code, {String? name, String? mobile});
  Future<void> signOut();
}

enum AuthError { codeFormat, tooMany, send, wrongCode, verify, wrongTwoStep, google, apple }

class AuthException implements Exception {
  const AuthException(this.error);
  final AuthError error;
}

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._store, {Dio? dio})
    : _dio = dio ?? Dio(BaseOptions(baseUrl: '${Env.apiBase}/api/mobile/v1/auth', connectTimeout: const Duration(seconds: 15)));
  final TokenStore _store;
  final Dio _dio;
  final _ctrl = StreamController<bool>.broadcast();
  Tokens? _t;
  Future<String?>? _refreshing;

  @override
  bool get signedIn => _t != null && !_t!.needsTwoStep;
  @override
  bool get needsTwoStep => _t?.needsTwoStep ?? false;
  @override
  Stream<bool> get changes => _ctrl.stream;

  @override
  Future<void> restore() async {
    try {
      _t = await _store.read();
    } catch (_) {
      // An unreadable key store must not stop the app from opening.
      _t = null;
      try {
        await _store.clear();
      } catch (_) {}
    }
    _ctrl.add(signedIn);
  }

  Tokens _parse(Map<String, dynamic> j) => Tokens(
        j['access'] as String,
        j['refresh'] as String,
        DateTime.now().add(Duration(seconds: (j['expiresIn'] as num).toInt())),
        needsTwoStep: j['mfa'] == 'required',
      );

  Future<void> _set(Tokens t) async {
    _t = t;
    await _store.write(t);
    _ctrl.add(signedIn);
  }

  @override
  Future<String?> accessToken() async => signedIn ? _current() : null;

  Future<String?> _current() async {
    final t = _t;
    if (t == null) return null;
    if (!t.expiringSoon) return t.access;
    // If it cannot be renewed right now, try the old one and keep the session.
    return await _shared(t) ?? _t?.access;
  }

  @override
  Future<String?> renew(String stale) async {
    final t = _t;
    if (t == null) return null;
    if (t.access != stale) return t.access; // another call already renewed it
    return _shared(t);
  }

  // One refresh at a time; concurrent callers share it.
  Future<String?> _shared(Tokens t) => _refreshing ??= _refresh(t).whenComplete(() => _refreshing = null);

  Future<String?> _refresh(Tokens t) async {
    try {
      final r = await _dio.post<Map<String, dynamic>>('/refresh', data: {'refresh': t.refresh});
      final n = _parse(r.data!);
      if (!identical(_t, t)) return null; // signed out while waiting: stay signed out
      await _set(n);
      return n.access;
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      if ((status == 400 || status == 401) && identical(_t, t)) await _clear();
      return null; // offline or server trouble: keep the session
    } catch (_) {
      return null;
    }
  }

  Future<void> _clear() async {
    _t = null;
    await _store.clear();
    _ctrl.add(false);
  }

  @override
  Future<void> sendCode(String email) async {
    try {
      await _dio.post('/request-code', data: {'email': email});
    } on DioException catch (e) {
      throw AuthException(e.response?.statusCode == 429 ? AuthError.tooMany : AuthError.send);
    }
  }

  @override
  Future<void> verifyCode(String email, String code, {String? name, String? mobile}) async {
    try {
      final r = await _dio.post<Map<String, dynamic>>('/verify-code', data: {
        'email': email,
        'code': code,
        'device': 'flutter',
        if (name != null && name.isNotEmpty) 'name': name,
        if (mobile != null && mobile.isNotEmpty) 'phone': mobile,
      });
      await _set(_parse(r.data!));
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw AuthException(
        status == 429
            ? AuthError.tooMany
            : status == 401 || status == 400
            ? AuthError.wrongCode
            : AuthError.verify,
      );
    }
  }

  @override
  Future<void> passTwoStep(String code) async {
    final access = await _current();
    if (access == null) throw const AuthException(AuthError.verify);
    try {
      final r = await _dio.post<Map<String, dynamic>>('/two-step',
          data: {'code': code}, options: Options(headers: {'Authorization': 'Bearer $access'}));
      await _set(_parse(r.data!));
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      throw AuthException(status == 429
          ? AuthError.tooMany
          : status == 401 || status == 400
              ? AuthError.wrongTwoStep
              : AuthError.verify);
    }
  }

  @override
  Future<bool> signInWithGoogle(SignInBrowser browser) async {
    // The verifier never leaves the app until the end, so a stolen return address is useless.
    final random = Random.secure();
    final verifier = _base64(List.generate(32, (_) => random.nextInt(256)));
    final challenge = _base64(sha256.convert(ascii.encode(verifier)).bytes);
    try {
      final back = await browser('${_dio.options.baseUrl}/google/start?challenge=$challenge', 'ae.askvi.app');
      final ticket = Uri.splitQueryString(Uri.parse(back).fragment)['ticket'];
      if (ticket == null) throw const AuthException(AuthError.google);
      final r = await _dio.post<Map<String, dynamic>>('/google/finish', data: {'ticket': ticket, 'verifier': verifier});
      await _set(_parse(r.data!));
      return true;
    } on PlatformException catch (e) {
      if (e.code == 'CANCELED') return false;
      throw const AuthException(AuthError.google);
    } on DioException catch (e) {
      throw AuthException(e.response?.statusCode == 429 ? AuthError.tooMany : AuthError.google);
    }
  }

  @override
  Future<bool> signInWithApple(AppleSheet sheet) async {
    // Apple signs the hash; the server gets the nonce itself and compares.
    final random = Random.secure();
    final nonce = _base64(List.generate(32, (_) => random.nextInt(256)));
    try {
      final proof = await sheet(sha256.convert(ascii.encode(nonce)).toString());
      if (proof == null) return false;
      final r = await _dio.post<Map<String, dynamic>>('/apple', data: {
        'identityToken': proof.identityToken,
        'nonce': nonce,
        'authorizationCode': ?proof.authorizationCode,
        'name': ?proof.name,
      });
      await _set(_parse(r.data!));
      return true;
    } on DioException catch (e) {
      throw AuthException(e.response?.statusCode == 429 ? AuthError.tooMany : AuthError.apple);
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(AuthError.apple);
    }
  }

  static String _base64(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

  @override
  Future<void> signOut() async {
    final t = _t;
    await _clear();
    if (t != null) {
      try {
        await _dio.post(
          '/logout',
          data: {'refresh': t.refresh},
          options: Options(headers: {'Authorization': 'Bearer ${t.access}'}),
        );
      } catch (_) {}
    }
  }
}

/// Used when API_BASE is not set (design review, tests): any 6-digit code signs in.
class DemoAuthRepository implements AuthRepository {
  bool _in = false;
  final _ctrl = StreamController<bool>.broadcast();
  @override
  bool get signedIn => _in;
  @override
  bool get needsTwoStep => false;
  @override
  Future<void> passTwoStep(String code) async {}
  @override
  Future<bool> signInWithGoogle(SignInBrowser browser) async {
    _in = true;
    _ctrl.add(true);
    return true;
  }

  @override
  Future<bool> signInWithApple(AppleSheet sheet) async {
    _in = true;
    _ctrl.add(true);
    return true;
  }

  @override
  Stream<bool> get changes => _ctrl.stream;
  @override
  Future<String?> accessToken() async => null;
  @override
  Future<String?> renew(String stale) async => null;
  @override
  Future<void> restore() async {}
  @override
  Future<void> sendCode(String email) async {}
  @override
  Future<void> verifyCode(String email, String code, {String? name, String? mobile}) async {
    if (!RegExp(r'^\d{6}$').hasMatch(code)) throw const AuthException(AuthError.codeFormat);
    _in = true;
    _ctrl.add(true);
  }

  @override
  Future<void> signOut() async {
    _in = false;
    _ctrl.add(false);
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) => Env.hasApi ? ApiAuthRepository(SecureTokenStore()) : DemoAuthRepository());

/// Rebuilds whatever depends on being signed in or out.
final signedInProvider = Provider<bool>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  final sub = repo.changes.listen((_) => ref.invalidateSelf());
  ref.onDispose(sub.cancel);
  return repo.signedIn;
});
