import 'dart:io';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:askvi_app/design/theme.dart';
import 'package:askvi_app/features/auth/setup_screen.dart';
import 'package:askvi_app/l10n/l10n.dart';
import 'shots_test.dart' show loadFonts, shot, shotKey, dir, on;

void main() {
  testWidgets('shots sign-in', (t) async {
    Directory(dir).createSync(recursive: true);
    await loadFonts();
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(key: shotKey, child: const ProviderScope(child: AskViApp())));
    await t.pumpAndSettle();
    await t.runAsync(() => Future.delayed(const Duration(seconds: 2)));
    await t.pump(const Duration(seconds: 1));
    await shot(t, 'p-welcome2');
    await t.tap(find.text('Sign in'));
    await t.pumpAndSettle();
    await shot(t, 'p-signin');
    await t.enterText(find.byType(TextField), 'sara@alnoor-trading.ae');
    await t.tap(find.text('Send code'));
    await t.pumpAndSettle();
    await shot(t, 'p-signin-code');
  }, skip: !on);

  testWidgets('shots setup', (t) async {
    Directory(dir).createSync(recursive: true);
    await loadFonts();
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(
      key: shotKey,
      child: ProviderScope(
        child: MaterialApp(
          theme: buildTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SetupScreen(),
        ),
      ),
    ));
    await t.pumpAndSettle();
    await shot(t, 'p-setup1');
  }, skip: !on);
}
