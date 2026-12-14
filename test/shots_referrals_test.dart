// Refer and earn pictures. Runs only with SHOTS=1.
import 'dart:io';
import 'package:askvi_app/l10n/l10n.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart' show loadFonts, shot, dir, on, shotKey;

void main() {
  final l = lookupAppLocalizations(const Locale('en'));
  testWidgets('refer and earn', (t) async {
    Directory(dir).createSync(recursive: true);
    await loadFonts();
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(key: shotKey, child: const ProviderScope(child: AskViApp())));
    await t.pumpAndSettle();
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/welcome');
    await t.pumpAndSettle();
    await signInDemo(t);
    Future<void> go(String route) async {
      GoRouter.of(t.element(find.byType(Scaffold).first)).go(route);
      await t.pumpAndSettle();
    }

    await go('/more');
    await shot(t, 'r1-more');
    await go('/more/refer');
    await shot(t, 'r2-join');
    await t.tap(find.text(l.referAgree));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text(l.referJoin));
    await t.tap(find.text(l.referJoin));
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await shot(t, 'r3-dashboard');
    await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await t.pumpAndSettle();
    await shot(t, 'r4-people');
    await t.drag(find.byType(Scrollable).first, const Offset(0, -1200));
    await t.pumpAndSettle();
    await shot(t, 'r5-code');
  }, skip: !on);
}
