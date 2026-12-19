import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:askvi_app/features/books/imports_screen.dart';
import 'package:askvi_app/features/books/payroll_history.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'app_helpers.dart';

/// Each screen the website-parity work added, opened in demo mode on a phone: it must load its
/// demo answer, show its heading and something from the demo books, and never overflow or throw.
/// (route, heading, a line of demo data the screen shows)
List<(String, String, String?)> screens(AppLocalizations l) => [
  ('/books/credit-notes', l.navCreditNotes, 'CN-0001'),
  ('/books/payments-received', l.navPaymentsIn, 'INV-0006'),
  ('/books/payments-made', l.navPaymentsOut, 'CS-1042'),
  ('/books/suppliers', l.navSuppliers, 'Desert Office Rentals'),
  ('/books/vendor-credits', l.navVendorCredits, 'DOR-CR-3'),
  ('/books/chart', l.navChart, 'Share capital'),
  ('/books/ledger', l.navLedger, 'City Stationery'),
  ('/books/reports/profit-and-loss', l.profitAndLoss, 'Office supplies'),
  ('/books/reports/balance-sheet', l.balanceSheet, 'Share capital'),
  ('/books/reports/trial-balance', l.rptTrialBalance, 'VAT payable'),
  ('/books/reports/cash-flow', l.rptCashFlow, null),
  ('/books/reports/receivables', l.rptReceivables, 'Gulf Star Supplies LLC'),
  ('/books/reports/payables', l.rptPayables, 'Desert Office Rentals'),
  ('/books/bank/1000/reconcile', l.navReconcile, 'POS CITY STATIONERY'),
  ('/books/payroll/settings', l.payrollSettings, 'accounts@alnoor.example'),
  ('/books/payroll/reports', l.navPayrollReports, 'Priya Menon'),
  ('/more/reminders', l.navReminders, 'owner@alnoor.example'),
  ('/more/books-settings', l.navBooksSettings, 'INV-0008'),
  ('/more/security', l.navSecurity, null),
  ('/more/api-keys', l.navApiKeys, 'askvi_live_7Hq2'),
];

Future<void> boot(WidgetTester t, Locale locale) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.localesTestValue = [locale];
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearLocalesTestValue);
  await t.pumpWidget(const ProviderScope(child: AskViApp()));
  await t.pumpAndSettle();
  await signInDemo(t);
}

Future<void> open(WidgetTester t, String path) async {
  GoRouter.of(t.element(find.byType(Scaffold).first)).go(path);
  await t.pumpAndSettle();
}

Future<void> tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder);
  await t.pumpAndSettle();
  await t.tap(finder);
  await t.pumpAndSettle();
}

/// A screen the light app no longer links to, opened on top as the app used to.
Future<void> push(WidgetTester t, Widget screen) async {
  Navigator.of(t.element(find.byType(Scaffold).first)).push(MaterialPageRoute<void>(builder: (_) => screen));
  await t.pumpAndSettle();
}

/// Closes the screen that was pushed on top.
Future<void> back(WidgetTester t) async {
  Navigator.of(t.element(find.byType(Scaffold).last)).pop();
  await t.pumpAndSettle();
}

/// Closes the sheet that [inside] is on.
Future<void> close(WidgetTester t, Finder inside) async {
  Navigator.of(t.element(inside.first)).pop();
  await t.pumpAndSettle();
}

/// The page is drawn, with nothing thrown or overflowing, no "Try again", and [heading] on it.
void shows(WidgetTester t, String heading, String where) {
  expect(t.takeException(), isNull, reason: where);
  expect(find.text(heading), findsWidgets, reason: '$where heading');
  expect(find.text(lookupAppLocalizations(Localizations.localeOf(t.element(find.text(heading).first))).retry), findsNothing, reason: '$where loaded');
}

/// The screens the last round of builders added, some reached only by a push from another screen.
Future<void> newScreens(WidgetTester t, AppLocalizations l, {bool all = true}) async {
  // VAT: every box of the return and the returns on record.
  await open(t, '/books/vat');
  shows(t, l.navVat, 'vat');
  expect(find.text(l.vatReturnsOnRecord), findsOneWidget);
  expect(find.text(l.vatBoxStandardIn('Dubai')), findsOneWidget);

  // Team: the invitation waiting for you, who has access, and the invitation you sent.
  await open(t, '/more/team');
  shows(t, l.navTeam, 'team');
  expect(find.text(l.teamInviteTo('Desert Rose Events LLC')), findsOneWidget);
  expect(find.text(l.teamAccept), findsOneWidget);
  expect(find.text(l.teamPendingTitle), findsOneWidget);
  expect(find.text('pro@example.com'), findsOneWidget);

  // A euro invoice: its own currency first, the rate, and the payment sheet with the rate of the day.
  await open(t, '/books/invoices/inv-eur');
  shows(t, l.invoiceTitle, 'euro invoice');
  expect(find.text('INV-0008'), findsWidgets);
  expect(find.text(l.totalInDirham), findsOneWidget);
  await tap(t, find.widgetWithText(ApButton, l.recordPayment));
  shows(t, l.salesFxRate('EUR'), 'euro payment sheet');
  expect(find.text('4.0123'), findsOneWidget);
  expect(find.text(l.salesFxAedReceived), findsOneWidget);
  await close(t, find.text(l.salesFxAedReceived));
  if (!all) return;

  // Import data, pushed from Books settings; QuickBooks is connected, so its full history can be brought in.
  await open(t, '/more/books-settings');
  shows(t, l.navBooksSettings, 'books settings');
  expect(find.text(l.bsetLogo), findsWidgets);
  expect(find.text(l.periodOpenBadge), findsOneWidget);
  // The light app no longer links to imports (website only): the screen is kept, so it is opened directly.
  await push(t, const ImportsScreen());
  shows(t, l.impTitle, 'imports');
  await tap(t, find.text(l.impSourceQbo));
  shows(t, l.impHistTitle, 'quickbooks history');
  expect(find.text(l.impConnectedTo('Al Noor Trading (QuickBooks)')), findsOneWidget);
  await tap(t, find.text(l.impLoadFrom(l.impSourceQbo)));
  shows(t, l.impStepAccounts, 'imports accounts');
  await back(t);

  // Payroll: the overview's new parts, then its history (pushed) on each tab.
  await open(t, '/books/payroll');
  shows(t, l.payOvChartTitle, 'payroll overview');
  expect(find.widgetWithText(ApRow, l.payOvHistory), findsNothing, reason: 'history is website only now');
  await push(t, const PayrollHistoryScreen());
  shows(t, l.payHLede, 'payroll history');
  expect(find.textContaining(l.payHVersion(2)), findsWidgets);
  await tap(t, find.text(l.payHTabJournals(2)));
  shows(t, l.payHLedger, 'payroll journals');
  await tap(t, find.text(l.payHTabAudit(3)));
  shows(t, 'Payment verified', 'payroll audit');
  await back(t);

  // Bank file templates, pushed from payroll settings.
  await open(t, '/books/payroll/settings');
  await tap(t, find.widgetWithText(ApRow, l.payTTitle));
  shows(t, l.payTHelp, 'payroll templates');
  expect(find.text('Emirates NBD salary upload'), findsOneWidget);
  await back(t);

  // WPS payments: the four steps, the file check and the bank-file templates.
  await open(t, '/books/payroll/runs/run-1/payments');
  shows(t, l.payWValidation, 'payroll payments');
  expect(find.text(l.payWDownloadTemplate('Emirates NBD salary upload')), findsOneWidget);

  // A new estimate in its sheet.
  await open(t, '/books/estimates');
  shows(t, l.navEstimates, 'estimates');
  await tap(t, find.widgetWithText(ApButton, l.newEstimate));
  shows(t, l.estValidUntil, 'estimate editor');
  await close(t, find.text(l.estValidUntil));

  // A saved bill: its lines, and the files kept with it.
  await open(t, '/books/bills/b-2');
  shows(t, l.editBill, 'bill editor');
  expect(find.text('Brochures'), findsOneWidget);
  expect(find.text(l.spendFiles), findsOneWidget);
  expect(find.text('print.pdf'), findsOneWidget);

  // Documents: a page of 50, then the rest.
  await open(t, '/company/documents');
  shows(t, l.docShowMore, 'documents');
  expect(find.text(l.docShowing(50, 56)), findsOneWidget);
  await tap(t, find.text(l.docShowMore));
  expect(t.takeException(), isNull);
  expect(find.text(l.docShowing(56, 56)), findsOneWidget);
  expect(find.text(l.docShowMore), findsNothing);
}

void main() {
  testWidgets('phone en: every parity screen opens with its heading and demo data', (t) async {
    final l = lookupAppLocalizations(const Locale('en'));
    await boot(t, const Locale('en'));
    for (final (path, heading, sample) in screens(l)) {
      await open(t, path);
      expect(t.takeException(), isNull, reason: path);
      expect(find.text(heading), findsWidgets, reason: '$path heading');
      expect(find.text(l.retry), findsNothing, reason: '$path loaded');
      if (sample != null) expect(find.textContaining(sample, findRichText: true), findsWidgets, reason: '$path shows $sample');
    }
  });

  testWidgets('phone ar: reports, reconcile and settings open right to left without overflow', (t) async {
    final l = lookupAppLocalizations(const Locale('ar'));
    await boot(t, const Locale('ar'));
    for (final path in ['/books/reports/profit-and-loss', '/books/reports/receivables', '/books/bank/1000/reconcile', '/books/payroll/reports', '/more/reminders', '/more/api-keys']) {
      await open(t, path);
      expect(t.takeException(), isNull, reason: path);
      final (_, heading, _) = screens(l).firstWhere((s) => s.$1 == path);
      expect(find.text(heading), findsWidgets, reason: '$path heading');
      expect(Directionality.of(t.element(find.text(heading).first)), TextDirection.rtl);
    }
  });

  testWidgets('phone en: the newest screens open from where they are reached, with their demo data', (t) async {
    await boot(t, const Locale('en'));
    await newScreens(t, lookupAppLocalizations(const Locale('en')));
  });

  testWidgets('phone ar: VAT, team with an invitation and a euro invoice read right to left', (t) async {
    final l = lookupAppLocalizations(const Locale('ar'));
    await boot(t, const Locale('ar'));
    await newScreens(t, l, all: false);
    expect(Directionality.of(t.element(find.text(l.invoiceTitle).first)), TextDirection.rtl);
  });

  testWidgets('the demo key is listed and the demo trial balance balances', (t) async {
    final l = lookupAppLocalizations(const Locale('en'));
    await boot(t, const Locale('en'));
    await open(t, '/more/api-keys');
    expect(find.textContaining('Shop till'), findsOneWidget);
    await open(t, '/books/reports/trial-balance');
    // The demo trial balance balances: no warning.
    expect(find.text(l.rptTbNotBalanced), findsNothing);
  });
}
