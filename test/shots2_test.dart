import 'dart:io';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart' show loadFonts, shot, dir, on, shotKey;

void main() {
  testWidgets('sheet shots', (t) async {
    Directory(dir).createSync(recursive: true);
    await loadFonts();
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(key: shotKey, child: const ProviderScope(child: AskViApp())));
    await t.pumpAndSettle();
    await signInDemo(t);
    void go(String p) => GoRouter.of(t.element(find.byType(Scaffold).first)).go(p);
    Future<void> tapText(String s) async { await t.tap(find.text(s).first); await t.pumpAndSettle(); }
    // switcher
    go('/company'); await t.pumpAndSettle();
    await t.tap(find.text('Al Noor Trading LLC').first); await t.pumpAndSettle();
    await shot(t, 'sheet-switch');
    Navigator.of(t.element(find.byType(Scaffold).last), rootNavigator: true).pop(); await t.pumpAndSettle();
    // customer
    go('/books/customers'); await t.pumpAndSettle();
    for (final s in ['Add customer', 'New customer']) { if (find.text(s).evaluate().isNotEmpty) { await tapText(s); break; } }
    await shot(t, 'sheet-customer');
    Navigator.of(t.element(find.byType(Scaffold).last), rootNavigator: true).pop(); await t.pumpAndSettle();
    // sign out
    go('/more'); await t.pumpAndSettle();
    await tapText('Sign out');
    await shot(t, 'sheet-signout');
  }, skip: !on);
}
