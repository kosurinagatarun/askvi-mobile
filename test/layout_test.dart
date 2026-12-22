import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/shell/nav.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'app_helpers.dart';

/// Every menu page at every size, in both languages. Any overflow fails the test.
const sizes = {
  'small phone': Size(360, 640),
  'phone': Size(390, 844),
  'sideways phone': Size(844, 390),
  'tablet': Size(834, 1194),
  'small tablet': Size(600, 960),
  'sideways small tablet': Size(960, 600),
  'sideways tablet': Size(1024, 768),
  'large tablet': Size(1032, 1376),
  'sideways large tablet': Size(1366, 1024),
  'desktop': Size(1440, 900),
};

void main() {
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final locale in const [Locale('en'), Locale('ar')]) {
      testWidgets('$name ${locale.languageCode}: sign in and open every page', (t) async {
        t.view.physicalSize = size;
        t.view.devicePixelRatio = 1;
        t.platformDispatcher.localesTestValue = [locale];
        addTearDown(t.view.reset);
        addTearDown(t.platformDispatcher.clearLocalesTestValue);
        final l = lookupAppLocalizations(locale);

        await t.pumpWidget(const ProviderScope(child: AskViApp()));
        await t.pumpAndSettle();
        expect(
          Directionality.of(t.element(find.text(l.createAccount))),
          locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        );
        await t.ensureVisible(find.text(l.createAccount));
        await signInDemo(t);
        expect(find.text(l.handNeverMiss), findsOneWidget);

        for (final area in navAreas) {
          for (final path in [area.path, ...area.pages.map((p) => p.path), if (area.path == '/company') ...['/company/add', '/company/requests/req-1'], if (area.path == '/books') ...['/books/invoices/new', '/books/invoices/inv-1', '/books/invoices/inv-1/edit', '/books/bills/b-2', '/books/payroll/runs/run-1/payslips', '/books/bank/1000', '/books/payroll/employees', '/books/payroll/runs/run-1', '/books/payroll/runs/run-1/payments', '/books/payroll/employees/new', '/books/payroll/employees/emp-1', '/books/payroll/settings'], if (area.path == '/more') ...['/more/support/new', '/more/support/tkt-1']]) {
            GoRouter.of(t.element(find.byType(Scaffold).first)).go(path);
            await t.pumpAndSettle();
            expect(t.takeException(), isNull, reason: path);
          }
        }
      });
    }
  }

  testWidgets('the menu follows the window width', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    final l = lookupAppLocalizations(const Locale('en'));
    await t.pumpWidget(const ProviderScope(child: AskViApp()));
    await t.pumpAndSettle();
    await signInDemo(t);

    // Phone: tabs; an area lists its pages.
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/company');
    await t.pumpAndSettle();
    expect(find.text(l.navDocuments), findsWidgets);
    expect(find.text(l.talkToAdvisor), findsNothing);

    // Desktop: the side panel takes over and the place is kept.
    t.view.physicalSize = const Size(1440, 900);
    await t.pumpAndSettle();
    expect(find.text(l.talkToAdvisor), findsOneWidget);
    expect(find.text(l.fieldExpiry), findsWidgets);
    await t.tap(find.text(l.navDocuments));
    await t.pumpAndSettle();
    expect(find.text(l.uploadDocument), findsOneWidget);

    // Choosing a company in the dialog changes the whole workspace.
    await t.tap(find.text('Al Noor Trading LLC'));
    await t.pumpAndSettle();
    await t.tap(find.text('Al Noor Services FZE'));
    await t.pumpAndSettle();
    expect(find.text('Al Noor Services FZE'), findsOneWidget);

    await t.tap(find.widgetWithText(ApButton, l.signOut));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(ApButton, l.signOut).last);
    await t.pumpAndSettle();
    expect(find.text(l.createAccount), findsOneWidget);
  });
}
