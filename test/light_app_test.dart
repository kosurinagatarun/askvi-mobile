import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/help/help_data.dart';
import 'package:askvi_app/features/shell/nav.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'app_helpers.dart';
import 'workspace_test.dart' as ws show Fake;

/// The LIGHT app (owner decision 2026-12-16): daily actions only; reading and set-up live on the website.

/// A demo workspace whose Vi answer links to a website-only page and to an in-app page.
class LightFake extends ws.Fake {
  @override
  Future<Json> post(String path, Json body, {Duration? wait}) async {
    if (path == '/conversations/turn') {
      posts.add((path, body));
      return {
        'conversationId': 'demo-chat',
        'answer': '[Open the balance sheet](/app/accounting/reports/balance-sheet?companyId=c1)\n\n[Open the invoices](/app/accounting/sales/invoices)',
      };
    }
    return super.post(path, body, wait: wait);
  }
}

AppLocalizations _l(Locale locale) => lookupAppLocalizations(locale);

Future<ws.Fake> boot(WidgetTester t, {Size size = const Size(390, 844), Locale locale = const Locale('en'), ws.Fake? fake, String? path}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  t.platformDispatcher.localesTestValue = [locale];
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearLocalesTestValue);
  final workspace = fake ?? ws.Fake();
  await t.pumpWidget(ProviderScope(overrides: [workspaceProvider.overrideWithValue(workspace)], child: const AskViApp()));
  await t.pumpAndSettle();
  await signInDemo(t);
  if (path != null) await open(t, path);
  return workspace;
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

/// A link in an answer: its paragraph is as wide as the bubble, so the tap goes on the first letters.
Future<void> tapLink(WidgetTester t, Finder paragraph) async {
  await t.ensureVisible(paragraph);
  await t.pumpAndSettle();
  await t.tapAt(t.getTopLeft(paragraph) + const Offset(12, 8));
  await t.pumpAndSettle();
}

Finder field(String label) => find.descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first, matching: find.byType(TextField)).first;

void noProblems(WidgetTester t, String where) => expect(t.takeException(), isNull, reason: where);

/// Every screen that only the website has in the light app.
List<String> hiddenLabels(AppLocalizations l) => [
  l.navBank,
  l.navVat,
  l.navJournals,
  l.navChart,
  l.navLedger,
  l.navReports,
  l.navCreditNotes,
  l.navPaymentsIn,
  l.navPaymentsOut,
  l.navVendorCredits,
  l.navBooksSettings,
  l.navSecurity,
  l.navApiKeys,
  l.navPayrollReports,
  l.payrollSettings,
  l.payOvHistory,
  l.payTTitle,
];

List<String> booksMenu(AppLocalizations l) => [l.navInvoices, l.navEstimates, l.lightSalesReceipts, l.navExpenses, l.navBills, l.navCustomers, l.navSuppliers, l.navProducts, l.profitAndLoss];

List<String> moreMenu(AppLocalizations l) => [l.navDocuments, l.navSettings, l.lightSubscription, l.navAbout, l.navTeam, l.navHelp, l.navRefer, l.inboxTitle, l.navNotifications, l.navLanguage, l.navSupport];

void main() {
  testWidgets('(a) phone: the menus hold exactly the light items and none of the website-only ones', (t) async {
    final l = _l(const Locale('en'));
    await boot(t);
    List<String> labels(String area) => [for (final p in navAreas.firstWhere((a) => a.path == area).pages) p.label(l)];
    expect(labels('/books'), booksMenu(l));
    expect(labels('/more'), moreMenu(l));
    // The approved phone design (owner, 2026-12-22): Books shows nine places less profit and loss, which
    // is under "Bank, VAT, payments and more"; Menu is a short list; Payroll shows its reports and settings.
    final booksGrid = booksMenu(l)..remove(l.profitAndLoss);
    final menu = [l.navBooks, l.navPayroll, l.navCompliance, l.navReports, l.navDocuments, l.menuCompany, l.menuHelp, l.navRefer];
    for (final area in navAreas) {
      for (final page in area.pages) {
        expect(hiddenLabels(l), isNot(contains(page.label(l))), reason: '${page.path} must not be in a menu');
      }
    }
    // What the phone really shows on the Books and More pages, and on the payroll tab.
    for (final (path, shown) in [('/books', [...booksGrid, l.booksMore]), ('/more', menu)]) {
      await open(t, path);
      noProblems(t, path);
      for (final label in shown) {
        expect(find.text(label), findsWidgets, reason: '$path shows $label');
      }
      for (final label in hiddenLabels(l)) {
        if (path == '/more' && label == l.navReports) continue;
        expect(find.text(label), findsNothing, reason: '$path must not show $label');
      }
    }
    // One tap further in, everything else is still there.
    await open(t, '/books');
    await tap(t, find.text(l.booksMore));
    for (final label in [l.navBank, l.navVat, l.navPaymentsIn, l.navPaymentsOut, l.navCreditNotes, l.navVendorCredits, l.navJournals, l.profitAndLoss, l.navLedger, l.navChart]) {
      expect(find.text(label), findsWidgets, reason: 'more in Books shows $label');
    }
    await tap(t, find.text(l.navBank));
    noProblems(t, 'bank');
    await open(t, '/more/company-settings');
    for (final label in [l.navCompany, l.navPeople, l.navTeam, l.lightSubscription, l.navBooksSettings, l.payrollSettings, l.navApiKeys]) {
      expect(find.text(label), findsWidgets, reason: 'company settings shows $label');
    }
    await open(t, '/more/help-support');
    for (final label in [l.navHelp, l.navSupport, l.navRequests, l.legalTitle, l.navAbout]) {
      expect(find.text(label), findsWidgets, reason: 'help shows $label');
    }
    await open(t, '/more/settings');
    for (final label in [l.lightSettingsProfile, l.navSecurity, l.inboxTitle, l.navNotifications, l.navLanguage]) {
      expect(find.text(label), findsWidgets, reason: 'your settings show $label');
    }
    await open(t, '/books/payroll');
    noProblems(t, 'payroll');
    for (final label in [l.payslipsTitle, l.paymentsShort, l.employeesTitle, l.navGratuity, l.navPayrollReports, l.payrollSettings]) {
      expect(find.text(label), findsWidgets, reason: 'payroll shows $label');
    }
    for (final label in hiddenLabels(l)) {
      if (label == l.navPayrollReports || label == l.payrollSettings) continue;
      expect(find.text(label), findsNothing, reason: 'payroll must not show $label');
    }
  });

  testWidgets('(a) tablet 834x1194: the menus hold the light items only', (t) async {
    final l = _l(const Locale('en'));
    await boot(t, size: const Size(834, 1194), path: '/books');
    for (final (path, shown) in [('/books', booksMenu(l)), ('/more', moreMenu(l)), ('/books/invoices', <String>[]), ('/books/payroll', <String>[])]) {
      await open(t, path);
      noProblems(t, 'tablet $path');
      for (final label in shown) {
        expect(find.text(label), findsWidgets, reason: '$path shows $label');
      }
      for (final label in hiddenLabels(l)) {
        expect(find.text(label), findsNothing, reason: '$path must not show $label');
      }
    }
  });

  testWidgets('(b) invoice: Preview, Download, Share on the detail; Save and Save & send on the new form', (t) async {
    final l = _l(const Locale('en'));
    final fake = await boot(t, path: '/books/invoices/inv-1');
    noProblems(t, 'invoice detail');
    for (final label in [l.lightPreview, l.lightDownload, l.lightShare]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await open(t, '/books/invoices/new');
    noProblems(t, 'new invoice');
    expect(find.text(l.saveDraft), findsOneWidget);
    expect(find.widgetWithText(ApButton, l.issueInvoice), findsOneWidget);
    expect(find.text(l.lightSaveSend), findsOneWidget);
    // Save & send: saved, issued, then the email sheet opens.
    await t.enterText(field(l.customerName), 'Gulf Star Supplies LLC');
    await t.enterText(field(l.lineDescription), 'Consulting');
    await t.enterText(field(l.lineQuantity), '2');
    await t.enterText(field('${l.linePrice} (AED)'), '1000');
    await t.pumpAndSettle();
    await t.ensureVisible(find.text(l.lightSaveSend));
    await t.pumpAndSettle();
    await t.tap(find.text(l.lightSaveSend));
    // The save button keeps its spinner while the email sheet is open, so the screen never goes still.
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    expect(fake.posts.any((p) => p.$1.endsWith('/invoices')), isTrue, reason: 'the invoice is saved');
    noProblems(t, 'save and send');
    expect(find.text(l.sendEmail), findsWidgets, reason: 'the email sheet opened');
    await t.enterText(field(l.emailLabel), 'accounts@gulfstar.example');
    await t.tap(find.widgetWithText(ApButton, l.sendEmail));
    for (var i = 0; i < 8; i++) {
      await t.pump(const Duration(milliseconds: 300));
    }
    final sent = fake.posts.where((p) => p.$1.endsWith('/documents/inv-1/send'));
    expect(sent, hasLength(1), reason: 'the email goes');
    expect(sent.single.$2['to'], 'accounts@gulfstar.example');
    noProblems(t, 'after sending');
  });

  testWidgets('(c) profit and loss: figures, no export buttons, a signed link to the full reports', (t) async {
    final l = _l(const Locale('en'));
    final fake = await boot(t, path: '/books/profit-loss');
    noProblems(t, 'profit and loss');
    expect(find.text(l.profitAndLoss), findsWidgets);
    expect(find.textContaining('AED'), findsWidgets, reason: 'figures are shown');
    for (final word in ['PDF', 'CSV', 'Excel', 'Share']) {
      expect(find.textContaining(word), findsNothing, reason: 'no $word button');
    }
    expect(find.text(l.lightFullReports), findsOneWidget);
    await tap(t, find.text(l.lightFullReports));
    final link = fake.posts.where((p) => p.$1 == '/links/web');
    expect(link, hasLength(1));
    expect(link.single.$2['path'], startsWith('/app/accounting/reports/profit-and-loss'));
    noProblems(t, 'after the link');
  });

  testWidgets('(d) subscription: plan, status and usage, with no amounts, pay or coupon; Upgrade only explains', (t) async {
    final l = _l(const Locale('en'));
    await boot(t, path: '/more/billing');
    noProblems(t, 'subscription');
    expect(find.text('Al Noor Trading LLC'), findsOneWidget);
    expect(find.text('AskVi Business'), findsWidgets);
    expect(find.text(l.planActive), findsOneWidget);
    expect(find.text(l.usageThisMonth), findsWidgets);
    expect(find.text(l.usageAiRequests), findsWidgets);
    for (final pattern in [RegExp(r'AED|USD|EUR|\$|د\.إ'), RegExp(r'pay |payment|coupon|checkout|buy|subscribe', caseSensitive: false)]) {
      expect(find.textContaining(pattern), findsNothing, reason: '$pattern');
    }
    expect(find.text(l.billingOnWebsite), findsNothing);
    // The one button on each plan is Upgrade (owner, 2026-12-22), and it only says to use the website.
    expect(find.byType(ApButton).evaluate().length, find.widgetWithText(ApButton, l.upgradePlan).evaluate().length);
  });

  testWidgets('(e) help: search finds articles, an article opens with steps, and Ask Vi about this fills the Vi box', (t) async {
    final l = _l(const Locale('en'));
    await boot(t, path: '/more/help');
    noProblems(t, 'help home');
    expect(find.text(l.helpPopular), findsOneWidget);
    await t.enterText(find.byType(TextField).first, 'employee');
    await t.pump(const Duration(milliseconds: 500));
    await t.pumpAndSettle();
    expect(find.text(l.helpResults), findsOneWidget);
    expect(find.text('Add an employee'), findsOneWidget);
    await tap(t, find.text('Add an employee'));
    noProblems(t, 'help article');
    expect(find.text(l.helpStepsTitle), findsOneWidget);
    expect(find.text('Open the Payroll tab.'), findsOneWidget);
    expect(find.text(l.helpOpenScreen), findsWidgets);
    await tap(t, find.text(l.helpAskViAbout));
    noProblems(t, 'vi');
    final box = find.byWidgetPredicate((w) => w is TextField && w.controller?.text == 'Add an employee');
    expect(box, findsOneWidget, reason: 'the question is waiting in the Ask Vi box');
    // An article that does not exist says so.
    await open(t, '/more/help/no-such-article');
    noProblems(t, 'missing article');
    expect(find.text(l.helpArticleMissing), findsOneWidget);
  });

  testWidgets('(f) sales receipts: list, validation, save and Preview/Download/Share', (t) async {
    final l = _l(const Locale('en'));
    final fake = await boot(t, path: '/books/receipts');
    noProblems(t, 'receipts');
    expect(find.text('Walk-in customer'), findsOneWidget);
    expect(find.text('SR-0001'), findsOneWidget);
    await tap(t, find.text(l.rcptNew));
    noProblems(t, 'new receipt');
    await tap(t, find.widgetWithText(ApButton, l.lightSave));
    expect(find.text(l.invoiceIncomplete), findsOneWidget);
    expect(fake.posts.where((p) => p.$1.endsWith('/receipts')), isEmpty);
    await t.enterText(field(l.customerName), 'Marina Cafe');
    await t.enterText(field(l.lineDescription), 'Coffee beans');
    await t.enterText(field(l.lineQuantity), '2');
    await t.enterText(field('${l.linePrice} (AED)'), '50');
    await t.pumpAndSettle();
    await tap(t, find.widgetWithText(ApButton, l.lightSave));
    final body = fake.posts.singleWhere((p) => p.$1.endsWith('/receipts')).$2;
    expect(body['customerName'], 'Marina Cafe');
    expect(body['key'], startsWith('app-'));
    expect(body['paidInto'], '1000');
    expect(body['lines'], [
      {'description': 'Coffee beans', 'quantity': 2, 'unitPrice': '50', 'vat': 'standard'},
    ]);
    noProblems(t, 'after save');
    // The saved receipt's own page, with its three PDF actions.
    expect(find.text(l.rcptViewTitle), findsWidgets);
    expect(find.text('SR-0002'), findsWidgets);
    expect(find.text(l.rcptPreview), findsOneWidget);
    expect(find.text(l.savePdfLabel), findsOneWidget);
    expect(find.text(l.rcptShare), findsOneWidget);
    // The new one is on the list too.
    await open(t, '/books/receipts');
    expect(find.text('Marina Cafe'), findsOneWidget);
  });

  testWidgets('(g) Vi: a website-only page opens the signed web link, an in-app page still navigates', (t) async {
    final l = _l(const Locale('en'));
    final fake = await boot(t, fake: LightFake(), path: '/vi');
    await tap(t, find.text(l.viSuggestDue));
    noProblems(t, 'vi answer');
    expect(find.textContaining('Open the balance sheet', findRichText: true), findsOneWidget);
    await tapLink(t, find.textContaining('Open the balance sheet', findRichText: true));
    final link = fake.posts.where((p) => p.$1 == '/links/web');
    expect(link, hasLength(1));
    expect(link.single.$2['path'], '/app/accounting/reports/balance-sheet?companyId=c1');
    // Whatever the phone could not open is said plainly, never an exception.
    noProblems(t, 'after the web link');
    await tapLink(t, find.textContaining('Open the invoices', findRichText: true));
    noProblems(t, 'in-app link');
    expect(GoRouter.of(t.element(find.byType(Scaffold).first)).state.uri.path, '/books/invoices');
    expect(fake.posts.where((p) => p.$1 == '/links/web'), hasLength(1), reason: 'an in-app page needs no web link');
  });

  testWidgets('Arabic right to left: menus, invoice actions and profit and loss', (t) async {
    final l = _l(const Locale('ar'));
    final fake = await boot(t, locale: const Locale('ar'), path: '/books');
    noProblems(t, 'books');
    for (final label in [...booksMenu(l)..remove(l.profitAndLoss), l.booksMore]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    for (final label in hiddenLabels(l)) {
      expect(find.text(label), findsNothing, reason: label);
    }
    expect(Directionality.of(t.element(find.text(l.navInvoices).first)), TextDirection.rtl);
    await open(t, '/books/invoices/inv-1');
    noProblems(t, 'invoice');
    for (final label in [l.lightPreview, l.lightDownload, l.lightShare]) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
    await open(t, '/books/profit-loss');
    noProblems(t, 'profit and loss');
    await tap(t, find.text(l.lightFullReports));
    expect(fake.posts.where((p) => p.$1 == '/links/web'), hasLength(1));
  });

  testWidgets('Arabic right to left: subscription, help and receipts', (t) async {
    final l = _l(const Locale('ar'));
    await boot(t, locale: const Locale('ar'), path: '/more/billing');
    noProblems(t, 'subscription');
    expect(find.widgetWithText(ApButton, l.upgradePlan), findsWidgets);
    await open(t, '/more/help');
    noProblems(t, 'help');
    expect(find.text(l.helpPopular), findsOneWidget);
    await open(t, '/books/receipts');
    noProblems(t, 'receipts');
    expect(find.text('SR-0001'), findsOneWidget);
    await open(t, '/books/receipts/new');
    noProblems(t, 'new receipt');
    expect(Directionality.of(t.element(find.text(l.lightSave))), TextDirection.rtl);
  });

  test('the Vi box takes a question from Help once', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    container.read(viPrefillProvider.notifier).set('How do I add an employee?');
    expect(container.read(viPrefillProvider), 'How do I add an employee?');
    container.read(viPrefillProvider.notifier).set(null);
    expect(container.read(viPrefillProvider), isNull);
  });
}
