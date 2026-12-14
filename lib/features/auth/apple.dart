import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'auth_repository.dart';

/// Apple devices only. Apple expects it wherever Google sign-in is offered.
final appleAvailableProvider = Provider<bool>(
    (ref) => defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS);

final appleSheetProvider = Provider<AppleSheet>((ref) => (nonceHash) async {
      try {
        final c = await SignInWithApple.getAppleIDCredential(
          scopes: [AppleIDAuthorizationScopes.email, AppleIDAuthorizationScopes.fullName],
          nonce: nonceHash,
        );
        final token = c.identityToken;
        if (token == null) throw const AuthException(AuthError.apple);
        // Apple gives the name only the very first time.
        final name = [c.givenName, c.familyName].whereType<String>().join(' ').trim();
        return (identityToken: token, authorizationCode: c.authorizationCode, name: name.isEmpty ? null : name);
      } on SignInWithAppleAuthorizationException catch (e) {
        if (e.code == AuthorizationErrorCode.canceled) return null;
        rethrow;
      }
    });
