import 'package:flutter/foundation.dart';
import 'dart:convert';

import 'package:askvi_app/core/token_store.dart';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/auth/auth_repository.dart';
import 'package:askvi_app/features/company/companies.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fake_server.dart';

const half = {'access': 'a1', 'refresh': 'r1', 'expiresIn': 3600, 'mfa': 'required'};
const full = {'access': 'a2', 'refresh': 'r2', 'expiresIn': 3600, 'mfa': 'allowed'};

Future<(int, Object?)?> server(dynamic o) async => switch (o.path as String) {
      '/request-code' => (204, null),
      '/verify-code' => (200, half),
      '/two-step' => (o.data as Map)['code'] == '111111' && o.headers['Authorization'] == 'Bearer a1' ? (200, full) : (401, {'error': 'no'}),
      '/google/finish' => (200, full),
      '/apple' => (200, full),
      _ => (204, null),
    };

void main() {
  test('with two-step on, the email code alone does not sign in', () async {
    final store = MemoryTokenStore();
    final repo = ApiAuthRepository(store, dio: dioFor(FakeServer(server)));
    await repo.verifyCode('a@b.ae', '123456');
    expect(repo.signedIn, false);
    expect(repo.needsTwoStep, true);
    expect(await repo.accessToken(), isNull);

    // Closing the app at this point does not skip the step.
    final again = ApiAuthRepository(store, dio: dioFor(FakeServer(server)));
    await again.restore();
    expect(again.needsTwoStep, true);

    await expectLater(repo.passTwoStep('000000'), throwsA(isA<AuthException>().having((e) => e.error, 'error', AuthError.wrongTwoStep)));
    await repo.passTwoStep('111111');
    expect(repo.signedIn, true);
    expect(await repo.accessToken(), 'a2');
  });

  test('Google: the app proves it started the sign-in it finishes', () async {
    final fake = FakeServer(server);
    final repo = ApiAuthRepository(MemoryTokenStore(), dio: dioFor(fake));
    late Uri opened;
    final ok = await repo.signInWithGoogle((url, scheme) async {
      opened = Uri.parse(url);
      expect(scheme, 'ae.askvi.app');
      return 'ae.askvi.app://auth#ticket=abc';
    });
    expect(ok, true);
    expect(repo.signedIn, true);
    expect(opened.path, '/google/start');
    final sent = fake.seen.single.data as Map;
    expect(sent['ticket'], 'abc');
    final verifier = sent['verifier'] as String;
    expect(verifier.length, 43);
    expect(opened.queryParameters['challenge'], base64Url.encode(sha256.convert(ascii.encode(verifier)).bytes).replaceAll('=', ''));
  });

  test('Google: closing the browser is not an error, a bad return is', () async {
    final repo = ApiAuthRepository(MemoryTokenStore(), dio: dioFor(FakeServer(server)));
    expect(await repo.signInWithGoogle((_, _) async => throw PlatformException(code: 'CANCELED')), false);
    await expectLater(
      repo.signInWithGoogle((_, _) async => 'ae.askvi.app://auth#nothing=1'),
      throwsA(isA<AuthException>().having((e) => e.error, 'error', AuthError.google)),
    );
    expect(repo.signedIn, false);
  });

  test('Apple: it signs the hash, the server gets the nonce; closing is not an error', () async {
    final fake = FakeServer(server);
    final repo = ApiAuthRepository(MemoryTokenStore(), dio: dioFor(fake));
    expect(await repo.signInWithApple((_) async => null), false);
    expect(fake.seen, isEmpty);

    late String signed;
    final ok = await repo.signInWithApple((hash) async {
      signed = hash;
      return (identityToken: 'jwt', authorizationCode: 'code', name: null);
    });
    expect(ok, true);
    expect(repo.signedIn, true);
    final sent = fake.seen.single.data as Map;
    expect(sent.keys.toSet(), {'identityToken', 'nonce', 'authorizationCode'});
    expect(signed, sha256.convert(ascii.encode(sent['nonce'] as String)).toString());

    await expectLater(
      repo.signInWithApple((_) async => throw StateError('no sheet')),
      throwsA(isA<AuthException>().having((e) => e.error, 'error', AuthError.apple)),
    );
  });

  testWidgets('creating an account sends the name and mobile with the code', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final l = lookupAppLocalizations(const Locale('en'));
    Map? verified;
    final repo = ApiAuthRepository(MemoryTokenStore(), dio: dioFor(FakeServer((o) async {
      if (o.path == '/verify-code') {
        verified = o.data as Map;
        return (200, full);
      }
      return (204, null);
    })));
    await t.pumpWidget(ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repo), companiesProvider.overrideWith((ref) async => const [])],
      child: const AskViApp(),
    ));
    await t.pumpAndSettle();
    await t.tap(find.text(l.createAccount));
    await t.pumpAndSettle();
    // Nothing is sent until all three are filled in.
    await t.tap(find.widgetWithText(ApButton, l.sendCode));
    await t.pumpAndSettle();
    expect(find.text(l.errName), findsOneWidget);
    expect(find.text(l.errMobile), findsOneWidget);
    final fields = find.byType(TextField);
    await t.enterText(fields.at(0), 'Sara Mansour');
    await t.enterText(fields.at(1), 'sara@falconbay.ae');
    await t.enterText(fields.at(2), '+971 50 123 4567');
    await t.tap(find.widgetWithText(ApButton, l.sendCode));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), '123456');
    await t.tap(find.widgetWithText(ApButton, l.verify));
    await t.pumpAndSettle();
    expect(verified?['name'], 'Sara Mansour');
    expect(verified?['phone'], '+971 50 123 4567');
    expect(verified?['email'], 'sara@falconbay.ae');
    expect(repo.signedIn, true);
  });

  testWidgets('the Apple button is on Apple devices only', (t) async {
    final l = lookupAppLocalizations(const Locale('en'));
    for (final apple in [true, false]) {
      debugDefaultTargetPlatformOverride = apple ? TargetPlatform.iOS : TargetPlatform.android;
      await t.pumpWidget(ProviderScope(key: UniqueKey(), child: const AskViApp()));
      await t.pumpAndSettle();
      await t.tap(find.text(l.signIn));
      await t.pumpAndSettle();
      expect(find.text(l.continueWithApple), apple ? findsOneWidget : findsNothing);
      expect(find.text(l.continueWithGoogle), findsOneWidget);
    }
    debugDefaultTargetPlatformOverride = null;
  });

  for (final (name, size) in [('phone', const Size(390, 844)), ('desktop', const Size(1440, 900))]) {
    testWidgets('$name: email code, then two-step code, then Home', (t) async {
      t.view.physicalSize = size;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      final l = lookupAppLocalizations(const Locale('en'));
      final repo = ApiAuthRepository(MemoryTokenStore(), dio: dioFor(FakeServer(server)));
      await t.pumpWidget(ProviderScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(repo),
          companiesProvider.overrideWith((ref) async => const []),
        ],
        child: const AskViApp(),
      ));
      await t.pumpAndSettle();
      await t.tap(find.text(l.signIn));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), 'a@b.ae');
      await t.tap(find.widgetWithText(ApButton, l.sendCode));
      await t.pumpAndSettle();
      await t.enterText(find.byType(TextField), '123456');
      await t.tap(find.widgetWithText(ApButton, l.verify));
      await t.pumpAndSettle();

      expect(find.text(l.twoStepTitle), findsOneWidget);
      await t.enterText(find.byType(TextField), '000000');
      await t.tap(find.widgetWithText(ApButton, l.verify));
      await t.pumpAndSettle();
      expect(find.text(l.errTwoStep), findsOneWidget);
      await t.enterText(find.byType(TextField), '111111');
      await t.tap(find.widgetWithText(ApButton, l.verify));
      await t.pumpAndSettle();
      expect(find.text(l.homeTitle), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
}
