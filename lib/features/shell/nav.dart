import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../../design/icons.dart';
import '../company/firm_access.dart';
import '../workspace/workspace.dart';

typedef Label = String Function(AppLocalizations);

class NavPage {
  const NavPage(this.path, this.label, this.icon);
  final String path;
  final Label label;
  final IconData icon;
}

class NavArea {
  const NavArea(this.path, this.label, this.icon, this.selectedIcon, [this.pages = const []]);
  final String path;
  final Label label;
  final IconData icon;
  final IconData selectedIcon;
  final List<NavPage> pages;
}

/// The menu people see (Light app: only daily actions). Tabs, rail and side panel are built from it.
final navAreas = <NavArea>[
  NavArea('/home', (l) => l.navHome, TI.home, TI.homeFilled, [
    NavPage('/home/search', (l) => l.navSearch, TI.search),
    NavPage('/home/notifications', (l) => l.navNotifications, TI.bell),
    NavPage('/home/inbox', (l) => l.inboxTitle, TI.mail),
  ]),
  NavArea('/company', (l) => l.navCompany, TI.company, TI.company, [
    NavPage('/company/compliance', (l) => l.navCompliance, TI.compliance),
    NavPage('/company/documents', (l) => l.navDocuments, TI.documents),
    NavPage('/company/people', (l) => l.navPeople, TI.people),
    NavPage('/company/requests', (l) => l.navRequests, TI.requests),
  ]),
  NavArea('/vi', (l) => l.navVi, TI.star, TI.starFilled),
  NavArea('/books', (l) => l.navBooks, TI.books, TI.booksFilled, [
    NavPage('/books/invoices', (l) => l.navInvoices, TI.invoices),
    NavPage('/books/estimates', (l) => l.navEstimates, TI.documents),
    NavPage('/books/receipts', (l) => l.lightSalesReceipts, TI.download),
    NavPage('/books/expenses', (l) => l.navExpenses, TI.expenses),
    NavPage('/books/bills', (l) => l.navBills, TI.bills),
    NavPage('/books/customers', (l) => l.navCustomers, TI.customers),
    NavPage('/books/suppliers', (l) => l.navSuppliers, TI.people),
    NavPage('/books/products', (l) => l.navProducts, TI.overview),
    NavPage('/books/profit-loss', (l) => l.profitAndLoss, TI.reports),
  ]),
  NavArea('/more', (l) => l.navMore, TI.more, TI.more, [
    NavPage('/more/documents', (l) => l.navDocuments, TI.documents),
    NavPage('/more/settings', (l) => l.navSettings, TI.settings),
    NavPage('/more/billing', (l) => l.lightSubscription, TI.billing),
    NavPage('/more/about', (l) => l.navAbout, TI.about),
    NavPage('/more/team', (l) => l.navTeam, TI.team),
    NavPage('/more/help', (l) => l.navHelp, TI.help),
    NavPage('/more/refer', (l) => l.navRefer, TI.gift),
    NavPage('/more/inbox', (l) => l.inboxTitle, TI.mail),
    NavPage('/more/notifications', (l) => l.navNotifications, TI.bell),
    NavPage('/more/language', (l) => l.navLanguage, TI.language),
    NavPage('/more/support', (l) => l.navSupport, TI.tickets),
  ]),
];

/// Screens that still exist (and keep their routes so nothing breaks) but are not in any menu:
/// the website is where they are used. Nothing in the app links to them.
final hiddenPages = <String, List<NavPage>>{
  '/books': [
    NavPage('/books/bank', (l) => l.navBank, TI.bank),
    NavPage('/books/reports', (l) => l.navReports, TI.reports),
    NavPage('/books/vat', (l) => l.navVat, TI.vat),
    NavPage('/books/journals', (l) => l.navJournals, TI.history),
    NavPage('/books/credit-notes', (l) => l.navCreditNotes, TI.invoices),
    NavPage('/books/payments-received', (l) => l.navPaymentsIn, TI.download),
    NavPage('/books/payments-made', (l) => l.navPaymentsOut, TI.send),
    NavPage('/books/vendor-credits', (l) => l.navVendorCredits, TI.bills),
    NavPage('/books/chart', (l) => l.navChart, TI.overview),
    NavPage('/books/ledger', (l) => l.navLedger, TI.reports),
    NavPage('/books/payroll', (l) => l.navPayroll, TI.payroll),
    NavPage('/books/gratuity', (l) => l.navGratuity, TI.gratuity),
  ],
  '/more': [
    NavPage('/more/company-settings', (l) => l.menuCompany, TI.settings),
    NavPage('/more/help-support', (l) => l.menuHelp, TI.help),
    NavPage('/more/profile', (l) => l.navProfile, TI.people),
    NavPage('/more/alerts', (l) => l.navNotifications, TI.bell),
    NavPage('/more/reminders', (l) => l.navReminders, TI.bell),
    NavPage('/more/books-settings', (l) => l.navBooksSettings, TI.books),
    NavPage('/more/security', (l) => l.navSecurity, TI.lock),
    NavPage('/more/api-keys', (l) => l.navApiKeys, TI.link),
  ],
};

/// The visible pages of an area plus the hidden ones: what the router builds routes for.
List<NavPage> routedPages(NavArea area) => [...area.pages, ...?hiddenPages[area.path]];

/// A page by path, visible or hidden.
NavPage pageAt(String path) => [for (final a in navAreas) ...routedPages(a)].firstWhere((p) => p.path == path);

/// A bottom tab. Home also covers the company pages, and Payroll the payroll pages
/// that live under Books in the address.
class AppTab {
  const AppTab(this.path, this.label, this.icon, this.selectedIcon, this.owns);
  final String path;
  final Label label;
  final IconData icon;
  final IconData selectedIcon;
  final bool Function(String location) owns;
}

bool _payrollPath(String p) => p.startsWith('/books/payroll') || p.startsWith('/books/gratuity');

final appTabs = <AppTab>[
  AppTab('/home', (l) => l.navHome, TI.home, TI.homeFilled, (p) => p.startsWith('/home') || p.startsWith('/company')),
  AppTab('/books', (l) => l.navBooks, TI.books, TI.booksFilled, (p) => p.startsWith('/books') && !_payrollPath(p)),
  AppTab('/vi', (l) => l.navVi, TI.star, TI.starFilled, (p) => p.startsWith('/vi')),
  AppTab('/books/payroll', (l) => l.navPayroll, TI.payroll, TI.payroll, _payrollPath),
  AppTab('/more', (l) => l.navMore, TI.more, TI.more, (p) => p.startsWith('/more')),
];

/// The phone's bottom menu: Home, Ask Vi and Menu. Every section page belongs to Menu.
final phoneTabs = <AppTab>[
  AppTab('/home', (l) => l.navHome, TI.home, TI.homeFilled, (p) => p.startsWith('/home') || p == '/company' || p == '/company/add' || p == '/company/edit'),
  AppTab('/vi', (l) => l.navVi, TI.star, TI.starFilled, (p) => p.startsWith('/vi')),
  AppTab('/more', (l) => l.navMenu, TI.more, TI.more, (_) => true),
];

int phoneTabOf(String location) => phoneTabs.indexWhere((t) => t.owns(location));

/// The first page of each section in the phone's Menu: going back from one returns to Menu,
/// or to Home when that is where the person came from.
const sectionRoots = {'/company', '/books', '/books/payroll', '/books/reports', '/company/compliance', '/company/documents'};

/// Home or Menu, whichever was on screen last.
String lastPhoneRoot = '/home';

/// Forms that fill the phone's screen, with their own buttons at the bottom instead of the menu.
final _fullForm = RegExp(r'^(/books/(invoices/new|invoices/[^/]+/edit|receipts/new|(expenses|bills)/[^/]+|payroll/employees/[^/]+)|/company/edit|/more/support/new)$');
bool isFullForm(String location) => _fullForm.hasMatch(location);

int tabOf(String location) {
  final i = appTabs.indexWhere((t) => t.owns(location));
  return i < 0 ? 0 : i;
}

class SubTab {
  const SubTab(this.path, this.label);
  final String path;
  final Label label;
}

final _companyTabs = <SubTab>[
  SubTab('/company', (l) => l.navOverview),
  SubTab('/company/compliance', (l) => l.navCompliance),
  SubTab('/company/documents', (l) => l.navDocuments),
  SubTab('/company/people', (l) => l.navPeople),
  SubTab('/company/requests', (l) => l.navRequests),
];
final _booksTabs = <SubTab>[
  SubTab('/books', (l) => l.navOverview),
  SubTab('/books/invoices', (l) => l.navInvoices),
  SubTab('/books/estimates', (l) => l.navEstimates),
  SubTab('/books/receipts', (l) => l.lightSalesReceipts),
  SubTab('/books/expenses', (l) => l.navExpenses),
  SubTab('/books/bills', (l) => l.navBills),
  SubTab('/books/customers', (l) => l.navCustomers),
  SubTab('/books/suppliers', (l) => l.navSuppliers),
  SubTab('/books/products', (l) => l.navProducts),
  SubTab('/books/profit-loss', (l) => l.profitAndLoss),
];
final _payrollTabs = <SubTab>[
  SubTab('/books/payroll', (l) => l.navOverview),
  SubTab('/books/payroll/payslips', (l) => l.payslipsTitle),
  SubTab('/books/payroll/payments', (l) => l.paymentsShort),
  SubTab('/books/payroll/employees', (l) => l.employeesTitle),
  SubTab('/books/gratuity', (l) => l.navGratuity),
];

/// The chip row of a page that is one of a group (company, books, payroll), or null.
/// What the company's firm closed is left out.
List<SubTab>? subTabsFor(String location, [FirmAccess? firm]) {
  for (final group in [_companyTabs, _booksTabs, _payrollTabs]) {
    if (!group.any((s) => s.path == location)) continue;
    final open = [for (final s in group) if (pathOpen(firm, s.path)) s];
    return open.length < 2 ? null : open;
  }
  return null;
}

/// An area's pages as rows, for screens without the side panel.
/// Refer and earn is not shown when a firm looks after the whole account. The server says so in the profile.
bool offersReferrals(WidgetRef ref) {
  final profile = ref.watch(remoteProvider('/profile'));
  return !profile.isLoading && profile.value?['referrals'] != false;
}

class AreaMenu extends ConsumerWidget {
  const AreaMenu(this.areaPath, {super.key});
  final String areaPath;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final refer = areaPath != '/more' || offersReferrals(ref);
    final firm = firmOf(ref);
    final pages = [for (final p in navAreas.firstWhere((a) => a.path == areaPath).pages) if ((refer || p.path != '/more/refer') && pathOpen(firm, p.path)) p];
    return Padding(
      padding: const EdgeInsets.only(top: AP.s4),
      child: ApCard(
        child: Column(
          children: [
            for (var i = 0; i < pages.length; i++) ...[
              if (i > 0) Divider(height: 1, color: AP.line2),
              ApRow(
                title: pages[i].label(context.l10n),
                icon: pages[i].icon,
                trailing: Icon(TI.chevronForward, color: AP.t3),
                onTap: () => context.go(pages[i].path),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
