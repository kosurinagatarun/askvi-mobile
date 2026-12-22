// Screens the main picture test does not reach, in dark: SHOTS=1 SHOT_DIR=/some/dir flutter test test/shots_dark_test.dart
import 'dart:io';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart';

void main() {
  testWidgets('shots dark extra', (t) async {
    Directory(dir).createSync(recursive: true);
    await loadFonts();
    debugDisableShadows = false;
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
    await t.pumpWidget(RepaintBoundary(key: shotKey, child: const ProviderScope(child: AskViApp())));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'sara@example.com');
    await t.testTextInput.receiveAction(TextInputAction.done);
    await t.pumpAndSettle();
    await shot(t, 'p-1-code');
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/welcome');
    await t.pumpAndSettle();
    for (final (name, path) in [('p-1b-create', '/create-account'), ('p-1c-signin', '/sign-in')]) {
      GoRouter.of(t.element(find.byType(Scaffold).first)).go(path);
      await t.pumpAndSettle();
      await shot(t, name);
    }
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/welcome');
    await t.pumpAndSettle();
    await signInDemo(t);
    Future<void> go(String path) async {
      GoRouter.of(t.element(find.byType(Scaffold).first)).go(path);
      await t.pumpAndSettle();
    }

    for (final (name, question) in [('p-2-answer', 'What is my profit?'), ('p-3-card', 'Add a customer')]) {
      await go('/home');
      await go('/vi');
      await t.enterText(find.byType(TextField).last, question);
      await t.testTextInput.receiveAction(TextInputAction.send);
      await t.pumpAndSettle();
      if (find.byTooltip('Send').evaluate().isNotEmpty) {
        await t.tap(find.byTooltip('Send'));
        await t.pumpAndSettle();
      }
      await shot(t, name);
    }
    await go('/home');
    await t.tap(find.textContaining('Al Noor Trading').first);
    await t.pumpAndSettle();
    await shot(t, 'p-4-companies');
    await t.tapAt(const Offset(10, 10));
    await t.pumpAndSettle();
    await go('/books/invoices/new');
    await t.tap(find.textContaining('202').first);
    await t.pumpAndSettle();
    await shot(t, 'p-5-date');
    await t.tapAt(const Offset(10, 10));
    await t.pumpAndSettle();
    await go('/books/expenses/new');
    await shot(t, 'p-6-expense');
    await go('/books/payroll');
    await shot(t, 'p-7-payroll');
    await go('/books/payroll/settings');
    await shot(t, 'p-8-payset');
    await go('/books/bank/1000');
    await shot(t, 'p-9-bank');
    await go('/books/payroll/runs/run-1/payslips');
    await shot(t, 'p-9b-payslips');
    debugDisableShadows = true;
  }, skip: !on);
}
