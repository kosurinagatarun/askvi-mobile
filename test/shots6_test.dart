// The screens the other picture tests do not reach. Runs only with SHOTS=1.
import 'dart:io';
import 'package:askvi_app/core/prefs.dart';
import 'package:askvi_app/design/theme.dart';
import 'package:askvi_app/features/auth/setup_screen.dart';
import 'package:askvi_app/l10n/l10n.dart';
import 'package:askvi_app/design/widgets.dart';

import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart' show loadFonts, shot, dir, on, shotKey;

void main() {
  final l = lookupAppLocalizations(const Locale('en'));
  Future<void> ready(WidgetTester t) async {
    Directory(dir).createSync(recursive: true);
    await loadFonts();
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
  }

  testWidgets('remaining items', (t) async {
    await ready(t);
    await t.pumpWidget(RepaintBoundary(key: shotKey, child: const ProviderScope(child: AskViApp())));
    await t.pumpAndSettle();
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/welcome');
    await t.pumpAndSettle();
    await signInDemo(t);
    final log = StringBuffer();
    Future<void> closeAll() async {
      for (var i = 0; i < 4; i++) {
        final nav = Navigator.of(t.element(find.byType(Scaffold).last), rootNavigator: true);
        if (nav.canPop()) {
          nav.pop();
          await t.pumpAndSettle();
        }
      }
    }

    Future<void> step(String name, String route, [List<Finder Function()> taps = const []]) async {
      try {
        await closeAll();
        GoRouter.of(t.element(find.byType(Scaffold).first)).go(route);
        await t.pumpAndSettle();
        for (final f in taps) {
          final found = f();
          await t.ensureVisible(found);
          await t.tap(found, warnIfMissed: false);
          await t.pumpAndSettle();
        }
        await shot(t, name);
        log.writeln('ok $name');
      } catch (e) {
        log.writeln('FAIL $name: ${e.toString().split('\n').first}');
      }
    }

    await step('s9-grat', '/books/gratuity');
    await step('s9-setaside', '/books/gratuity', [() => find.text(l.recordSetAside)]);
    await step('s9-calc', '/books/gratuity', [() => find.text(l.calculateOne), () => find.byType(DropdownButton<int>), () => find.text('Priya Menon').last, () => find.text(l.calculate)]);
    await step('s9-credit', '/books/invoices/inv-1', [() => find.text(l.creditNote)]);
    await step('s9-run', '/books/payroll/runs/run-1', [() => find.text('Priya Menon')]);
    await step('s9-billing', '/more/billing');
    await step('s9-help', '/more/help');
    File('$dir/log.txt').writeAsStringSync(log.toString());
  }, skip: !on);
}
