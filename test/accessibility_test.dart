import 'package:askvi_app/features/shell/nav.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'app_helpers.dart';

/// Every page: buttons big enough to tap and named for a screen reader, text
/// readable against its background, and nothing breaking with large text.
final paths = [
  for (final area in navAreas) ...[area.path, ...area.pages.map((p) => p.path)],
  '/company/add', '/company/requests/req-1', '/books/invoices/new', '/books/invoices/inv-1', '/books/invoices/inv-1/edit', '/books/bills/b-2', '/books/payroll/runs/run-1/payslips', '/books/payroll/settings', '/books/bank/1000',
  '/books/payroll/employees', '/books/bills/new', '/books/expenses/new', '/books/payroll/runs/run-1', '/books/payroll/runs/run-1/payments', '/books/payroll/employees/new', '/books/payroll/employees/emp-1', '/more/support/new', '/more/support/tkt-1',
];

Future<void> open(WidgetTester t, {required Size size, double textScale = 1, bool dark = false}) async {
  if (dark) t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
  addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
  await t.pumpWidget(const ProviderScope(child: AskViApp()));
  await t.pumpAndSettle();
}

Future<void> go(WidgetTester t, String path) async {
  GoRouter.of(t.element(find.byType(Scaffold).first)).go(path);
  await t.pumpAndSettle();
}

void main() {
  for (final MapEntry(key: name, value: size) in const {'phone': Size(390, 844), 'desktop': Size(1440, 900)}.entries) {
    for (final dark in [false, true])
    testWidgets('$name${dark ? ' dark' : ''}: tap size, labels and contrast', (t) async {
      final handle = t.ensureSemantics();
      await open(t, size: size, dark: dark);
      final problems = <String>[];
      Future<void> check(String where) async {
        for (final guideline in [if (name == 'phone') androidTapTargetGuideline, labeledTapTargetGuideline, textContrastGuideline]) {
          final result = await guideline.evaluate(t);
          if (!result.passed) problems.add('$where: ${result.reason}');
        }
      }

      await check('/welcome');
      await signInDemo(t);
      for (final path in paths) {
        await go(t, path);
        await check(path);
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
      handle.dispose();
    });
  }

  testWidgets('small phone with text twice the size: nothing overflows', (t) async {
    await open(t, size: const Size(360, 640), textScale: 2);
    final problems = <String>[];
    await signInDemo(t);
    expect(find.text('Continue'), findsNothing);
    expect(find.byType(TextField), findsNothing, reason: 'signed in, so the pages below are really opened');
    for (final path in paths) {
      await go(t, path);
      if (t.takeException() case final error?) problems.add('$path: ${'$error'.split('\n').first}');
    }
    expect(problems, isEmpty, reason: problems.join('\n'));
  });
}
