// Pictures of the forms and searchable lists on a phone with its own button bar. Runs only with SHOTS=1.
import 'dart:io';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart' show dir, loadFonts, on, shot, shotKey;

void main() {
  for (final (tag, dark) in [('f', false), ('g', true)]) {
    testWidgets('forms $tag', (t) async {
      final l = lookupAppLocalizations(const Locale('en'));
      Directory(dir).createSync(recursive: true);
      await loadFonts();
      debugDisableShadows = false;
      t.view.physicalSize = const Size(393, 852) * 2;
      t.view.devicePixelRatio = 2;
      t.view.padding = const FakeViewPadding(top: 70, bottom: 96);
      t.view.viewPadding = const FakeViewPadding(top: 70, bottom: 96);
      addTearDown(t.view.reset);
      if (dark) t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
      await t.pumpWidget(RepaintBoundary(key: shotKey, child: const ProviderScope(child: AskViApp())));
      await t.pumpAndSettle();
      await signInDemo(t);
      Future<void> go(String p) async {
        GoRouter.of(t.element(find.byType(Scaffold).first)).go(p);
        await t.pumpAndSettle();
      }

      for (final p in ['invoices', 'vendor-credits', 'estimates', 'receipts', 'expenses', 'bills', 'customers', 'suppliers', 'products', 'credit-notes', 'payments-received', 'journals', 'payroll/employees', 'receipts/new', 'expenses/new', 'payroll/employees/new']) {
        await go('/books/$p');
        await shot(t, '$tag-${p.replaceAll('/', '-')}');
      }
      await go('/books/invoices');
      await t.tap(find.text(l.statusUnpaid).first);
      await shot(t, '$tag-invoices-unpaid');
      for (final (p, button) in [('estimates', l.newEstimate), ('customers', l.addCustomer), ('suppliers', l.salesAddSupplier), ('products', l.addProduct), ('journals', l.newJournal)]) {
        await go('/books/$p');
        await t.tap(find.widgetWithText(ApButton, button).first);
        await shot(t, '$tag-form-$p');
        Navigator.of(t.element(find.widgetWithText(ApButton, l.cancel).evaluate().isEmpty ? find.byType(TextField).first : find.widgetWithText(ApButton, l.cancel).first)).pop();
        await t.pumpAndSettle();
      }
      debugDisableShadows = true;
    }, skip: !on);
  }
}
