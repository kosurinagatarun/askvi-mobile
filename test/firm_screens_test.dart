import 'package:askvi_app/design/icons.dart';
import 'package:askvi_app/features/company/companies.dart';
import 'package:askvi_app/features/company/firm_access.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'app_helpers.dart';
import 'workspace_test.dart' as ws show Fake;

/// What a client sees on the phone, the tablet and the computer when their firm keeps some parts.
Future<void> boot(WidgetTester t, FirmAccess? firm, {Size size = const Size(390, 844), Locale locale = const Locale('en')}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.localesTestValue = [locale];
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearLocalesTestValue);
  await t.pumpWidget(ProviderScope(overrides: [
    workspaceProvider.overrideWithValue(ws.Fake()),
    companiesProvider.overrideWith((ref) async => [Company(id: 'demo-1', name: 'Harrington Trading LLC', firm: firm)]),
  ], child: const AskViApp()));
  await t.pumpAndSettle();
  await signInDemo(t);
}

Future<void> open(WidgetTester t, String path) async {
  GoRouter.of(t.element(find.byType(Scaffold).first)).go(path);
  await t.pumpAndSettle();
}

final l = lookupAppLocalizations(const Locale('en'));
const none = FirmAccess(name: 'Ashford Advisory', books: [], payroll: false);
const some = FirmAccess(name: 'Ashford Advisory', books: ['estimates', 'expenses'], payroll: false);

void main() {
  testWidgets('Home: no shortcut and no totals for closed parts', (t) async {
    await boot(t, none);
    for (final word in [l.quickInvoice, l.quickExpense, l.quickScan, l.homeOwedToYou, l.homeYouOwe]) {
      expect(find.text(word), findsNothing, reason: word);
    }
    expect(find.text(l.navDocuments), findsWidgets);
    expect(find.text(l.navRequests), findsWidgets);
  });

  testWidgets('Home: only the ticked shortcut', (t) async {
    await boot(t, some);
    expect(find.text(l.quickInvoice), findsNothing);
    expect(find.text(l.quickExpense), findsOneWidget);
    expect(find.text(l.quickScan), findsOneWidget);
    expect(find.text(l.homeOwedToYou), findsNothing);
  });

  testWidgets('Menu, search and settings leave out what is closed', (t) async {
    await boot(t, none);
    await open(t, '/more');
    for (final word in [l.navBooks, l.navPayroll, l.navReports]) {
      expect(find.text(word), findsNothing, reason: word);
    }
    expect(find.text(l.navCompliance), findsWidgets);
    await open(t, '/more/company-settings');
    expect(find.text(l.payrollSettings), findsNothing);
    expect(find.text(l.navBooksSettings), findsNothing);
    await open(t, '/home/search');
    expect(find.text(l.navInvoices), findsNothing);
    expect(find.text(l.navDocuments), findsWidgets);
  });

  testWidgets('Books: open places only, no totals, and the plus offers only what is ticked', (t) async {
    await boot(t, some);
    await open(t, '/books');
    expect(find.text(l.cashAndBank), findsNothing);
    expect(find.text(l.navInvoices), findsNothing);
    expect(find.text(l.booksMore), findsNothing);
    expect(find.text(l.navEstimates), findsWidgets);
    expect(find.text(l.navExpenses), findsWidgets);
    await t.tap(find.byIcon(TI.plus).last);
    await t.pumpAndSettle();
    expect(find.text(l.actEstimate), findsOneWidget);
    expect(find.text(l.actExpense), findsOneWidget);
    for (final word in [l.actInvoice, l.actBill, l.actPaySupplier, l.actReceivePayment, l.actReceipt]) {
      expect(find.text(word), findsNothing, reason: word);
    }
  });

  testWidgets('an old link to a closed part says who looks after it', (t) async {
    await boot(t, some);
    for (final path in ['/books/invoices', '/books/invoices/new', '/books/bank', '/books/payroll', '/books/payroll/runs/run-1', '/books/reports/balance-sheet', '/more/books-settings']) {
      await open(t, path);
      expect(find.text(l.firmClosedTitle('Ashford Advisory')), findsWidgets, reason: path);
      expect(find.text(l.firmContact), findsWidgets, reason: path);
      expect(find.byIcon(TI.plus), findsNothing, reason: path);
    }
  });

  testWidgets('computer and tablet: no Books or Payroll in the menus', (t) async {
    for (final size in const [Size(1366, 900), Size(820, 1180)]) {
      await boot(t, none, size: size);
      expect(find.text(l.navBooks), findsNothing, reason: '$size');
      expect(find.text(l.navPayroll), findsNothing, reason: '$size');
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('Arabic says it too', (t) async {
    await boot(t, none, locale: const Locale('ar'));
    await open(t, '/books');
    expect(find.text(lookupAppLocalizations(const Locale('ar')).firmContact), findsWidgets);
  });

  testWidgets('no firm: everything as before', (t) async {
    await boot(t, null);
    expect(find.text(l.quickInvoice), findsOneWidget);
    expect(find.text(l.homeOwedToYou), findsOneWidget);
    await open(t, '/more');
    expect(find.text(l.navBooks), findsWidgets);
    expect(find.text(l.navPayroll), findsWidgets);
    await open(t, '/books');
    expect(find.text(l.cashAndBank), findsOneWidget);
    expect(find.text(l.booksMore), findsOneWidget);
  });
}
