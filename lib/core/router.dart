import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'prefs.dart';
import '../features/settings/profile_screen.dart';
import '../features/auth/auth_repository.dart';
import '../features/auth/intro_screen.dart';
import 'onboarding.dart';
import '../features/legal/agreements_screen.dart';
import '../features/legal/legal_screen.dart';
import '../features/auth/setup_screen.dart';
import '../features/settings/language_about.dart';
import '../features/auth/sign_in_screen.dart';
import '../features/auth/two_step_screen.dart';
import '../features/auth/create_account_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/auth/code_step.dart' show authHold;
import '../features/books/books_screens.dart';
import '../features/books/estimate_screens.dart';
import '../features/books/ledger_screens.dart';
import '../features/books/spend_screens.dart';
import '../features/books/invoice_screens.dart';
import '../features/books/payroll_edit.dart';
import '../features/books/payroll_settings.dart';
import '../features/books/receipts_screens.dart';
import '../features/help/help_screens.dart';
import '../features/books/payroll_payments.dart';
import '../features/books/payslips.dart';
import '../features/books/sales_more.dart';
import '../features/books/reports_more.dart';
import '../features/books/profit_loss.dart';
import '../features/books/payroll_reports.dart';
import '../features/settings/more_settings.dart';
import '../features/books/payroll_screens.dart';
import '../features/support/help_billing_screens.dart';
import '../features/support/ticket_screens.dart';
import '../features/referrals/referrals.dart';
import '../features/company/add_company_screen.dart';
import '../features/company/company_screen.dart';
import '../features/company/edit_company_screen.dart';
import '../features/company/firm_access.dart';
import '../features/inbox/inbox_screen.dart';
import '../features/home/home_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/app_shell.dart';
import '../features/shell/nav.dart';
import '../features/shell/search_screen.dart';
import '../features/shell/simple_screens.dart';
import '../features/vi/vi_screen.dart';
import '../features/workspace/compliance_screen.dart';
import '../features/workspace/documents_screen.dart';
import '../features/workspace/notifications_screen.dart';
import '../features/workspace/people_screen.dart';
import '../features/workspace/requests_screens.dart';
import '../features/workspace/team_screen.dart';

Widget _areaRoot(NavArea area) => switch (area.path) {
  '/home' => const HomeScreen(),
  '/company' => const CompanyScreen(),
  '/more' => const MoreScreen(),
  '/vi' => const ViScreen(),
  '/books' => const BooksOverviewScreen(),
  _ => ComingSoon(area.label, menuOf: area.pages.isEmpty ? null : area.path),
};

Widget _page(NavPage page) => switch (page.path) {
  '/home/search' => const SearchScreen(),
  '/home/notifications' => const NotificationsScreen(),
  '/home/inbox' => const InboxScreen(),
  '/company/compliance' => const ComplianceScreen(),
  '/company/documents' => const DocumentsScreen(),
  '/company/people' => const PeopleScreen(),
  '/company/requests' => const RequestsScreen(),
  '/books/invoices' => const InvoicesScreen(),
  '/books/estimates' => const EstimatesScreen(),
  '/books/products' => const ProductsScreen(),
  '/books/profit-loss' => const ProfitLossScreen(),
  '/books/journals' => const JournalsScreen(),
  '/books/bills' => const SpendScreen('bill'),
  '/books/expenses' => const SpendScreen('expense'),
  '/books/bank' => const BankScreen(),
  '/books/reports' => const ReportsScreen(),
  '/books/vat' => const VatScreen(),
  '/books/customers' => const CustomersScreen(),
  '/books/payroll' => const PayrollScreen(),
  '/books/gratuity' => const GratuityScreen(),
  '/books/credit-notes' => const CreditNotesScreen(),
  '/books/payments-received' => const PaymentsListScreen(incoming: true),
  '/books/suppliers' => const SuppliersScreen(),
  '/books/payments-made' => const PaymentsListScreen(incoming: false),
  '/books/vendor-credits' => const VendorCreditsScreen(),
  '/books/chart' => const ChartScreen(),
  '/books/ledger' => const LedgerScreen(),
  '/more/reminders' => const RemindersSettingsScreen(),
  '/more/books-settings' => const BooksSettingsScreen(),
  '/more/security' => const SecurityScreen(),
  '/more/api-keys' => const ApiKeysScreen(),
  '/more/support' => const TicketsScreen(),
  '/more/help' => const HelpHomeScreen(),
  '/books/receipts' => const ReceiptsScreen(),
  '/more/company-settings' => const CompanySettingsScreen(),
  '/more/help-support' => const HelpSupportScreen(),
  '/more/billing' => const BillingScreen(),
  '/more/refer' => const ReferralScreen(),
  '/more/team' => const TeamScreen(),
  '/more/documents' => const DocumentsScreen(),
  '/more/inbox' => const InboxScreen(),
  '/more/notifications' => const NotificationsScreen(),
  '/more/profile' => const ProfileScreen(),
  '/more/alerts' => const NoticeSettingsScreen(),
  '/more/settings' => const SettingsScreen(),
  '/more/language' => const LanguageScreen(),
  '/more/about' => const AboutScreen(),
  _ => ComingSoon(page.label),
};

/// Screens of a part the company's firm keeps say so instead of opening, whatever led there.
Widget _gate(GoRouterState state, Widget screen) => FirmGate(state.matchedLocation, screen);

final routerProvider = Provider<GoRouter>((ref) {
  final repo = ref.watch(authRepositoryProvider);
  final changes = _Stream(repo.changes);
  final prefs = ref.watch(appPrefsProvider);
  final router = GoRouter(
    // Intro first on a new install, unless admin switched every slide off.
    initialLocation: prefs.intro && ref.read(onboardingProvider).content?.intro?.isEmpty != true ? '/intro' : '/welcome',
    redirect: (context, state) {
      final here = state.matchedLocation;
      if (repo.needsTwoStep) return here == '/two-step' ? null : '/two-step';
      final inAuth = here == '/intro' || here == '/welcome' || here == '/sign-in' || here == '/create-account' || here == '/two-step';
      if (!repo.signedIn) return inAuth && here != '/two-step' ? null : '/welcome';
      // The code was right: let "Verified" play before moving on.
      if (authHold.value && (here == '/sign-in' || here == '/create-account')) return null;
      if (prefs.setup) return here == '/setup' ? null : '/setup';
      if (inAuth || here == '/setup') return '/home';
      return null;
    },
    refreshListenable: Listenable.merge([changes, prefs]),
    routes: [
      GoRoute(path: '/intro', builder: (_, _) => const IntroScreen()),
      GoRoute(path: '/setup', builder: (_, _) => const SetupScreen()),
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      GoRoute(path: '/sign-in', builder: (_, state) => SignInScreen(email: state.extra as String?)),
      GoRoute(path: '/create-account', builder: (_, _) => const CreateAccountScreen()),
      GoRoute(path: '/two-step', builder: (_, _) => const TwoStepScreen()),
      GoRoute(path: '/agreements', builder: (_, _) => const AgreementsScreen()),
      GoRoute(path: '/legal', builder: (_, _) => const LegalScreen()),
      StatefulShellRoute.indexedStack(
        builder: (_, state, shell) => AppShell(shell: shell, location: state.uri.path),
        branches: [
          for (final area in navAreas)
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: area.path,
                  builder: (_, state) => _gate(state, _areaRoot(area)),
                  routes: [
                    for (final page in routedPages(area))
                      GoRoute(
                        path: page.path.substring(area.path.length + 1),
                        builder: (_, state) => _gate(state, _page(page)),
                        routes: [
                          if (page.path == '/company/requests')
                            GoRoute(path: ':id', builder: (_, state) => RequestScreen(state.pathParameters['id']!)),
                          if (page.path == '/books/invoices') ...[
                            GoRoute(path: 'new', builder: (_, state) => _gate(state, const NewInvoiceScreen())),
                            GoRoute(
                              path: ':id',
                              builder: (_, state) => _gate(state, InvoiceScreen(state.pathParameters['id']!)),
                              routes: [GoRoute(path: 'edit', builder: (_, state) => _gate(state, NewInvoiceScreen(editId: state.pathParameters['id'])))],
                            ),
                          ],
                          if (page.path == '/books/bills') ...[
                            GoRoute(path: 'new', builder: (_, state) => _gate(state, const NewSpendScreen('bill'))),
                            GoRoute(path: ':id', builder: (_, state) => _gate(state, NewSpendScreen('bill', editId: state.pathParameters['id']))),
                          ],
                          if (page.path == '/books/expenses') ...[
                            GoRoute(path: 'new', builder: (_, state) => _gate(state, NewSpendScreen('expense', scan: state.uri.queryParameters['scan'] == '1'))),
                            GoRoute(path: ':id', builder: (_, state) => _gate(state, NewSpendScreen('expense', editId: state.pathParameters['id']))),
                          ],
                          if (page.path == '/books/payroll') ...[
                            GoRoute(
                              path: 'employees',
                              builder: (_, state) => _gate(state, const EmployeesScreen()),
                              routes: [
                                GoRoute(path: 'new', builder: (_, state) => _gate(state, const EmployeeFormScreen())),
                                GoRoute(path: ':id', builder: (_, state) => _gate(state, EmployeeFormScreen(id: state.pathParameters['id']!))),
                              ],
                            ),
                            GoRoute(path: 'settings', builder: (_, state) => _gate(state, const PayrollSettingsScreen())),
                            GoRoute(path: 'reports', builder: (_, state) => _gate(state, const PayrollReportsScreen())),
                            GoRoute(path: 'payslips', builder: (_, state) => _gate(state, const RunsIndexScreen(payments: false))),
                            GoRoute(path: 'payments', builder: (_, state) => _gate(state, const RunsIndexScreen(payments: true))),
                            GoRoute(
                              path: 'runs/:id',
                              builder: (_, state) => _gate(state, RunScreen(state.pathParameters['id']!)),
                              routes: [
                                GoRoute(path: 'payments', builder: (_, state) => _gate(state, PaymentsScreen(state.pathParameters['id']!))),
                                GoRoute(path: 'payslips', builder: (_, state) => _gate(state, PayslipsScreen(state.pathParameters['id']!))),
                              ],
                            ),
                          ],
                          if (page.path == '/more/support') ...[
                            GoRoute(path: 'new', builder: (_, _) => const NewTicketScreen()),
                            GoRoute(path: ':id', builder: (_, state) => TicketScreen(state.pathParameters['id']!)),
                          ],
                          if (page.path == '/more/help')
                            GoRoute(path: ':id', builder: (_, state) => HelpArticleScreen(state.pathParameters['id']!)),
                          if (page.path == '/books/receipts') ...[
                            GoRoute(path: 'new', builder: (_, state) => _gate(state, const NewReceiptScreen())),
                            GoRoute(path: ':id', builder: (_, state) => _gate(state, ReceiptScreen(state.pathParameters['id']!))),
                          ],
                          if (page.path == '/books/bank')
                            GoRoute(
                              path: ':code',
                              builder: (_, state) => _gate(state, StatementScreen(state.pathParameters['code']!)),
                              routes: [GoRoute(path: 'reconcile', builder: (_, state) => _gate(state, ReconcileScreen(state.pathParameters['code']!)))],
                            ),
                          if (page.path == '/books/reports')
                            GoRoute(path: ':kind', builder: (_, state) => _gate(state, ReportDetailScreen(state.pathParameters['kind']!))),
                        ],
                      ),
                    if (area.path == '/company') GoRoute(path: 'add', builder: (_, _) => const AddCompanyScreen()),
                    if (area.path == '/company') GoRoute(path: 'edit', builder: (_, _) => const EditCompanyScreen()),
                  ],
                ),
              ],
            ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _Stream extends ChangeNotifier {
  _Stream(Stream<bool> s) {
    s.listen((_) => notifyListeners());
  }
}
