import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'auth_repository.dart';

/// Windows needs a different way back from the browser; it comes with the desktop work.
final googleAvailableProvider = Provider<bool>((ref) => switch (defaultTargetPlatform) {
      TargetPlatform.android || TargetPlatform.iOS || TargetPlatform.macOS => true,
      _ => false,
    });

final signInBrowserProvider = Provider<SignInBrowser>(
    (ref) => (url, scheme) => FlutterWebAuth2.authenticate(url: url, callbackUrlScheme: scheme));
