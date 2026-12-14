import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/core/prefs.dart';
import 'package:askvi_app/features/lock/device_lock.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'app_helpers.dart';
import 'lock_test.dart' show FakeLock;

void main() {
  final l = lookupAppLocalizations(const Locale('en'));

  Future<AppPrefs> start(WidgetTester t, AppPrefs prefs, [Size size = const Size(390, 844)]) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = size;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(
      overrides: [appPrefsProvider.overrideWithValue(prefs), deviceLockProvider.overrideWithValue(FakeLock())],
      child: const AskViApp(),
    ));
    await t.pumpAndSettle();
    return prefs;
  }

  Future<void> tap(WidgetTester t, String text) async {
    await t.ensureVisible(find.text(text));
    await t.pumpAndSettle();
    await t.tap(find.text(text));
    await t.pumpAndSettle();
  }

  for (final size in const [Size(360, 640), Size(1024, 768)]) {
    testWidgets('a new install: intro, sign in, set up, Home ($size)', (t) async {
      final prefs = await start(t, AppPrefs(intro: true, setup: true), size);
      expect(find.text(l.introDatesTitle), findsOneWidget);
      await tap(t, l.nextLabel);
      await tap(t, l.nextLabel);
      expect(find.text(l.introViTitle), findsOneWidget);
      await tap(t, l.getStarted);
      expect(prefs.intro, isFalse);

      await signInDemo(t);
      expect(find.text(l.setupNotifyTitle), findsWidgets);
      final allow = find.widgetWithText(ApButton, l.allowNotificationsLabel);
      await t.ensureVisible(allow);
      await t.tap(allow);
      await t.pumpAndSettle();
      expect(find.text(l.setupCameraTitle), findsOneWidget);
      await tap(t, l.notNow);
      expect(find.text(l.setupLockTitle), findsOneWidget);
      await tap(t, l.notNow);
      await tap(t, l.goHome);
      expect(find.text(l.homeTitle), findsOneWidget);
      expect(prefs.setup, isFalse);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('the intro can be skipped', (t) async {
    await start(t, AppPrefs(intro: true));
    await tap(t, l.skipLabel);
    expect(find.text(l.welcomeTitle), findsOneWidget);
  });

  testWidgets('choosing Arabic turns the app right to left', (t) async {
    final prefs = await start(t, AppPrefs());
    prefs.useLanguage('ar');
    await t.pumpAndSettle();
    final ar = lookupAppLocalizations(const Locale('ar'));
    expect(Directionality.of(t.element(find.text(ar.createAccount))), TextDirection.rtl);
  });
}
