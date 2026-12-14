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

    await step('s10-settings', '/books/payroll/settings');
    await step('s10-role', '/books/payroll/settings', [() => find.text('accounts@alnoor.example')]);
    await step('s10-payments', '/books/payroll/runs/run-1/payments');
    await step('s10-record', '/books/payroll/runs/run-1/payments', [() => find.text(l.recordPayment)]);
    File('$dir/log.txt').writeAsStringSync(log.toString());
  }, skip: !on);
}
