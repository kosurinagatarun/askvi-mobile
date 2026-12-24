import 'package:askvi_app/core/api_client.dart';
import 'package:askvi_app/core/prefs.dart';
import 'package:askvi_app/features/referrals/install_referrer.dart';
import 'package:askvi_app/features/referrals/referrals.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_helpers.dart';
import 'workspace_test.dart' as ws show Fake, opened, start, tap;

final l = lookupAppLocalizations(const Locale('en'));

Finder field(String label) => find.descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first, matching: find.byType(TextField)).first;

class _FirmRun extends ws.Fake {
  @override
  Future<Json> get(String path) async => path == '/profile' ? {...await super.get(path), 'referrals': false} : super.get(path);
}

void main() {
  test('the code is read from the Play Store referrer', () {
    expect(referralCodeIn('utm_source=referral&utm_medium=askvi&askvi_ref=AB12CD'), 'AB12CD');
    expect(referralCodeIn('utm_source%3Dreferral%26askvi_ref%3Dab12-cd'), 'AB12CD');
    expect(referralCodeIn('utm_source=google-play&utm_medium=organic'), isNull);
    expect(referralCodeIn('askvi_ref=<script>'), isNull);
    expect(referralCodeIn(null), isNull);
  });

  testWidgets('More lists Refer and earn', (t) async {
    await ws.start(t, '/more');
    await ws.tap(t, find.text(l.navRefer).last);
    expect(find.text(l.referJoin), findsOneWidget);
  });

  testWidgets('an account a firm looks after has no Refer and earn', (t) async {
    await ws.start(t, '/more', fake: _FirmRun());
    expect(find.text(l.navRefer), findsNothing);
    expect(find.text(l.menuHelp), findsWidgets);
  });

  testWidgets('join needs a name and the terms, then shows the link, stats and people', (t) async {
    final shared = <String>[];
    final fake = await ws.start(t, '/more/refer', overrides: [textSharerProvider.overrideWithValue((text) async => shared.add(text))]);
    expect(find.text(l.referJoinSub), findsOneWidget);
    expect(find.textContaining('20%'), findsOneWidget);

    await ws.tap(t, find.text(l.referReadTerms));
    expect('${ws.opened.single}', referralTermsUrl);

    await t.enterText(field(l.fullName), 'Sara Mansour');
    await ws.tap(t, find.text(l.referJoin));
    expect(find.text(l.referMustAgree), findsOneWidget);
    expect(fake.posts.where((p) => p.$1 == '/referrals/join'), isEmpty);

    await ws.tap(t, find.text(l.referAgree));
    await ws.tap(t, find.text(l.referJoin));
    expect(fake.posts.last.$1, '/referrals/join');
    expect(fake.posts.last.$2, {'name': 'Sara Mansour', 'phone': '+971501234567'});

    expect(find.text('https://askvi.ae/r/SARA24'), findsOneWidget);
    expect(find.text('SARA24'), findsOneWidget);
    expect(find.text('14'), findsOneWidget); // visits
    expect(find.text('Omar H.'), findsOneWidget);
    expect(find.text(l.referStatusPaid), findsOneWidget);
    expect(find.text('AED 69.80'), findsWidgets);

    await ws.tap(t, find.text(l.shareLabel));
    expect(shared.single, contains('https://askvi.ae/r/SARA24'));
  });

  testWidgets('a referral code is checked and the answer shown', (t) async {
    final fake = await ws.start(t, '/more/refer');
    await ws.tap(t, find.text(l.applyCode));
    expect(find.text(l.referCodeEmpty), findsOneWidget);

    await t.enterText(field(l.referCodeLabel), 'nope1');
    await ws.tap(t, find.text(l.applyCode));
    expect(fake.posts.last.$2, {'code': 'NOPE1', 'platform': 'android'});
    expect(find.text('We could not find that code. Check it and try again.'), findsOneWidget);

    await t.enterText(field(l.referCodeLabel), 'ravi-88');
    await ws.tap(t, find.text(l.applyCode));
    expect(fake.posts.last.$2['code'], 'RAVI88');
    expect(find.text(l.referredBy('Ravi K.')), findsOneWidget);
    expect(find.text(l.haveCodeTitle), findsNothing); // only while a code can still be added
  });

  group('install referrer', () {
    Future<(ws.Fake, AppPrefs)> launch(WidgetTester t, String? referrer, {ApiException? fail}) async {
      final fake = ws.Fake()..failWrites = fail;
      final prefs = AppPrefs(referrer: true);
      await t.pumpWidget(ProviderScope(
        overrides: [
          workspaceProvider.overrideWithValue(fake),
          appPrefsProvider.overrideWithValue(prefs),
          installReferrerProvider.overrideWithValue(() async => referrer),
        ],
        child: const AskViApp(),
      ));
      await t.pumpAndSettle();
      await signInDemo(t);
      await t.pumpAndSettle();
      return (fake, prefs);
    }

    testWidgets('claims the code once after sign-in', (t) async {
      final (fake, prefs) = await launch(t, 'utm_source=referral&askvi_ref=RAVI88');
      expect(fake.posts.where((p) => p.$1 == '/referrals/claim').single.$2, {'code': 'RAVI88', 'platform': 'android'});
      expect(prefs.referrer, isFalse);
      expect(find.text(l.referAutoLinked), findsOneWidget);
    });

    testWidgets('no code: nothing sent, not asked again', (t) async {
      final (fake, prefs) = await launch(t, 'utm_source=google-play&utm_medium=organic');
      expect(fake.posts.where((p) => p.$1 == '/referrals/claim'), isEmpty);
      expect(prefs.referrer, isFalse);
    });

    testWidgets('offline: tried again next time', (t) async {
      final (_, prefs) = await launch(t, 'askvi_ref=RAVI88', fail: const ApiException(ApiError.offline));
      expect(prefs.referrer, isTrue);
    });
  });
}
