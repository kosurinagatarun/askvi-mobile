import 'package:flutter/material.dart';
import '../../design/icons.dart';
import '../books/forms.dart' show confirmFirst;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import '../../core/web_link.dart';
import '../company/companies.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../support/in_app_page.dart' show openAskViPage;
import '../workspace/workspace.dart';

/// Where a link in an answer leads. Answers are written by a model, so anything
/// that is not clearly ours is shown to the person before it opens.
sealed class ViLink {
  const ViLink();
}

class ViDocumentLink extends ViLink {
  const ViDocumentLink(this.path);
  final String path;
}

class ViRequestLink extends ViLink {
  const ViRequestLink(this.id);
  final String id;
}

class ViConfirmLink extends ViLink {
  const ViConfirmLink(this.token);
  final String token;
}

/// A website page that has its own screen in the app (Customers, an invoice, Payroll...).
class ViAppLink extends ViLink {
  const ViAppLink(this.route);
  final String route;
}

/// A console page the light phone app does not have (full reports, ledger, bank, VAT...).
/// It opens on the website through a signed, single-use link, so the person is already signed in.
class ViWebPageLink extends ViLink {
  const ViWebPageLink(this.path);

  /// Path and query on the console, always under /app/.
  final String path;
}

/// One of AskVi's own reading pages (privacy, terms, a feature page): shown inside the app
/// in the phone's in-app page view, never by leaving for the browser.
class ViReadingLink extends ViLink {
  const ViReadingLink(this.uri);
  final Uri uri;
}

/// The app screen for a website path, or null when the app has none.
/// Every console page under /app has one (checked against src/app/app/** on 2026-12-15);
/// the partner pages, which the app does not have, fall back to Home.
String? appRouteFor(Uri uri) {
  final p = uri.path.replaceAll(RegExp(r'/+$'), '');
  final site = _site[p.isEmpty ? '/' : p];
  if (site != null) return site;
  final help = RegExp(r'^/app/help/([\w.-]{1,120})$').firstMatch(p)?.group(1);
  if (help != null) return '/more/help/$help';
  if (p == '/app/help') return '/more/help';
  if (p == '/app/accounting/sales/receipts') return '/books/receipts';
  final invoice = uri.queryParameters['invoice'];
  if (p == '/app/accounting/sales/invoices' && invoice != null && RegExp('^$_id\$').hasMatch(invoice)) return '/books/invoices/$invoice';
  final account = uri.queryParameters['account'];
  if (p == '/app/accounting/banking/reconcile') {
    return account != null && RegExp(r'^[\w.-]{1,64}$').hasMatch(account) ? '/books/bank/${Uri.encodeComponent(account)}/reconcile' : '/books/bank';
  }
  final report = RegExp(r'^/app/accounting/reports/([a-z-]+)$').firstMatch(p)?.group(1);
  if (report != null && _reports.contains(report)) return '/books/reports/$report';
  const exact = <String, String>{
    '/app': '/home',
    '/app/inbox': '/home/inbox',
    '/app/notifications': '/home/notifications',
    '/app/accounting/invoices/new': '/books/invoices/new',
    '/app/accounting/invoices/native': '/books/invoices',
    '/app/accounting/invoices': '/books/invoices',
    '/app/accounting/sales/invoices': '/books/invoices',
    '/app/accounting/sales/credit-notes': '/books/credit-notes',
    '/app/accounting/sales/payments': '/books/payments-received',
    '/app/accounting/sales/customers': '/books/customers',
    '/app/accounting/contacts': '/books/customers',
    '/app/accounting/purchases/vendors': '/books/suppliers',
    '/app/accounting/purchases/payments': '/books/payments-made',
    '/app/accounting/purchases/vendor-credits': '/books/vendor-credits',
    '/app/accounting/chart-of-accounts': '/books/chart',
    '/app/accounting/ledger': '/books/ledger',
    '/app/accounting/sales/estimates': '/books/estimates',
    '/app/accounting/expenses': '/books/expenses',
    '/app/accounting/purchases/bills': '/books/bills',
    '/app/accounting/bills': '/books/bills',
    '/app/accounting/products/native': '/books/products',
    '/app/accounting/products': '/books/products',
    '/app/accounting/vat': '/books/vat',
    '/app/accounting/reports/vat': '/books/vat',
    '/app/accounting/journals': '/books/journals',
    '/app/accounting/banking': '/books/bank',
    '/app/payroll/employees': '/books/payroll/employees',
    '/app/payroll/payslips': '/books/payroll/payslips',
    '/app/payroll/gratuity': '/books/gratuity',
    '/app/requests': '/company/requests',
    '/app/providers': '/company/requests',
    '/app/reminders': '/more/reminders',
    '/app/payroll/reports': '/books/payroll/reports',
    '/app/payroll/settings': '/books/payroll/settings',
    '/app/settings/api-keys': '/more/api-keys',
    '/app/documents': '/company/documents',
    '/app/tickets': '/more/support',
    '/app/billing': '/more/billing',
    '/app/team': '/more/team',
    '/app/settings': '/more/settings',
    '/app/referrals': '/more/refer',
    '/app/chat': '/vi',
    '/app/upgrade': '/more/billing',
    '/app/compliance': '/company/compliance',
    '/app/people': '/company/people',
    '/app/coming-next': '/home',
    '/app/team-invitations': '/home',
    '/app/team-invitations/accept': '/home',
    '/app/tickets/new': '/more/support/new',
    '/app/payroll/employees/new': '/books/payroll/employees/new',
    '/app/payroll/run': '/books/payroll/payments',
    '/app/payroll/wps': '/books/payroll/payments',
    '/app/payroll/history': '/books/payroll',
    '/app/accounting/expenses/new': '/books/expenses/new',
    '/app/accounting/expenses/native': '/books/expenses',
    '/app/accounting/expenses/choose': '/books/expenses',
    '/app/accounting/expenses/bulk': '/books/expenses',
    '/app/accounting/purchases/expenses': '/books/expenses',
    '/app/accounting/chart/native': '/books/chart',
    '/app/accounting/contacts/native': '/books/customers',
    '/app/accounting/payments/native': '/books/payments-received',
    '/app/accounting/vat/native': '/books/vat',
    '/app/accounting/banking/native': '/books/bank',
    '/app/accounting/banking/transactions': '/books/bank',
    '/app/accounting/invoices/edit': '/books/invoices',
    '/app/accounting/reports/native': '/books/reports',
  };
  final hit = exact[p];
  if (hit != null) return hit;
  final employee = RegExp('^/app/payroll/employees/($_id)\$').firstMatch(p)?.group(1);
  if (employee != null) return '/books/payroll/employees/$employee';
  final run = RegExp('^/app/payroll/(run|payslips)/($_id)\$').firstMatch(p);
  if (run != null) return run[1] == 'payslips' ? '/books/payroll/runs/${run[2]}/payslips' : '/books/payroll/runs/${run[2]}';
  final ticket = RegExp('^/app/tickets/($_id)\$').firstMatch(p)?.group(1);
  if (ticket != null) return '/more/support/$ticket';
  if (RegExp('^/app/companies/$_id/ask').hasMatch(p) || p.startsWith('/app/vi/')) return '/vi';
  if (p.startsWith('/app/companies/new')) return '/company/add';
  if (p.startsWith('/app/billing')) return '/more/billing';
  if (p.startsWith('/app/accounting/reports')) return '/books/reports';
  if (p.startsWith('/app/accounting/settings')) return '/more/books-settings';
  if (p.startsWith('/app/accounting/banking')) return '/books/bank';
  if (p.startsWith('/app/accounting')) return '/books';
  if (p.startsWith('/app/payroll/run') || p.startsWith('/app/payroll/wps') || p.startsWith('/app/payroll/payments')) return '/books/payroll/payments';
  if (p.startsWith('/app/payroll')) return '/books/payroll';
  if (RegExp('^/app/companies/$_id/documents').hasMatch(p)) return '/company/documents';
  if (RegExp('^/app/companies/$_id/people').hasMatch(p)) return '/company/people';
  if (p.startsWith('/app/companies')) return '/company';
  if (p.startsWith('/app/tickets')) return '/more/support';
  if (p.startsWith('/app/settings')) return '/more/settings';
  if (p.startsWith('/app/')) return '/home';
  return null;
}

/// True for console pages that exist only on the website in the light app (owner decision 2026-12-16):
/// reports other than profit and loss, ledger, chart of accounts, bank, VAT, journals, books settings and imports,
/// credit-note, payment and supplier-credit lists, payroll reports, history and settings, API keys, upgrade and paying.
bool isWebOnlyPage(Uri uri) {
  final p = uri.path.replaceAll(RegExp(r'/+$'), '');
  if (!p.startsWith('/app/')) return false;
  final report = RegExp(r'^/app/accounting/reports/([a-z-]+)$').firstMatch(p)?.group(1);
  if (report != null) return report != 'profit-and-loss' && report != 'native';
  const prefixes = [
    '/app/accounting/ledger',
    '/app/accounting/chart',
    '/app/accounting/chart-of-accounts',
    '/app/accounting/banking',
    '/app/accounting/vat',
    '/app/accounting/journals',
    '/app/accounting/settings',
    '/app/accounting/sales/credit-notes',
    '/app/accounting/sales/payments',
    '/app/accounting/payments',
    '/app/accounting/purchases/payments',
    '/app/accounting/purchases/vendor-credits',
    '/app/payroll/reports',
    '/app/payroll/history',
    '/app/payroll/settings',
    '/app/settings/api-keys',
    '/app/upgrade',
    '/app/providers',
  ];
  return prefixes.any((x) => p == x || p.startsWith('$x/'));
}

class ViWebLink extends ViLink {
  const ViWebLink(this.uri, {required this.ask});
  final Uri uri;
  final bool ask;
}

const _console = 'console.askvi.ae';

/// Pages of the public website that match an app screen.
const _site = <String, String>{
  '/': '/home',
  '/sign-in': '/home',
  '/pricing': '/more/billing',
  '/contact': '/more/support',
  '/referral': '/more/refer',
  '/stop-reminders': '/more/reminders',
  '/account-deletion': '/more/settings',
  '/gratuity-calculator': '/books/gratuity',
  '/ask': '/vi',
  '/ask-gpt': '/vi',
  '/chat-carry': '/vi',
};
const _reports = {'profit-and-loss', 'balance-sheet', 'trial-balance', 'cash-flow', 'receivables', 'payables'};
const _id = r'[0-9a-fA-F-]{36}';

bool _ours(String host) => host == 'askvi.ae' || host.endsWith('.askvi.ae');

ViLink? parseViLink(String? href) {
  if (href == null || href.contains('\\')) return null;
  final document = RegExp('^askvi-document://company/($_id)/document/($_id)\$').firstMatch(href);
  if (document != null) return ViDocumentLink('/companies/${document[1]}/documents/${document[2]}');

  var uri = Uri.tryParse(href);
  if (uri == null) return null;
  // A website path.
  if (!uri.hasScheme) {
    if (!href.startsWith('/') || href.startsWith('//')) return null;
    uri = Uri.https(_console).resolveUri(uri);
  }
  if (uri.isScheme('mailto') || uri.isScheme('tel')) return ViWebLink(uri, ask: false);
  if (!uri.isScheme('https') && !uri.isScheme('http')) return null;
  final ours = uri.isScheme('https') && _ours(uri.host) && uri.userInfo.isEmpty;
  if (ours) {
    final request = RegExp('^/app/requests/($_id)\$').firstMatch(uri.path);
    if (request != null) return ViRequestLink(request[1]!);
    final token = uri.path == '/app/vi-confirm' ? uri.queryParameters['t'] : null;
    if (token != null && token.isNotEmpty) return ViConfirmLink(token);
    // Pages only the website has: the signed link, never a dead end or a sign-in page.
    if (isWebOnlyPage(uri)) return ViWebPageLink('${uri.path}${uri.hasQuery ? '?${uri.query}' : ''}');
    // Any other page of ours opens on the app's own screen, never the website in the browser.
    final route = appRouteFor(uri);
    if (route != null) return ViAppLink(route);
    // Any other page of ours is read inside the app.
    if (!uri.path.startsWith('/api/') && !uri.path.startsWith('/admin')) return ViReadingLink(uri);
  }
  return ViWebLink(uri, ask: !ours);
}

/// [companyId] is the company the answer or card belongs to: its pages open under it,
/// otherwise a record saved there is looked for in another company and not found.
Future<void> openViLink(BuildContext context, WidgetRef ref, String? href, {String? companyId}) async {
  final l = context.l10n;
  switch (parseViLink(href)) {
    case null:
      toast(context, l.cannotOpen);
    case ViDocumentLink(:final path):
      await openFile(context, ref, path);
    case ViRequestLink(:final id):
      context.go('/company/requests/$id');
    case ViAppLink(:final route):
      final companies = ref.read(companiesProvider).value ?? const [];
      if (companies.any((c) => c.id == companyId)) ref.read(selectedCompanyIdProvider.notifier).select(companyId!);
      context.go(route);
    case ViWebPageLink(:final path):
      await openWebPage(context, ref, path);
    case ViReadingLink(:final uri):
      await openAskViPage(context, ref, '$uri');
    case ViConfirmLink(:final token):
      await showApSheet<void>(context, title: l.viConfirmTitle, builder: (_) => ConfirmChange(token));
    case ViWebLink(:final uri, :final ask):
      final open = ref.read(linkOpenerProvider);
      if (ask) {
        final yes = await confirmFirst(context, title: l.viOpenLinkTitle, body: '$uri', action: l.viOpenLink, icon: TI.externalLink);
        if (!yes) return;
      }
      if (!await open(uri) && context.mounted) toast(context, l.cannotOpen);
  }
}

/// The change Vi prepared. Nothing is saved until the person confirms it.
class ConfirmChange extends ConsumerStatefulWidget {
  const ConfirmChange(this.token, {super.key});
  final String token;

  @override
  ConsumerState<ConfirmChange> createState() => _ConfirmChangeState();
}

class _ConfirmChangeState extends ConsumerState<ConfirmChange> {
  late final Future<Json> _preview = ref.read(workspaceProvider).get('/chats/confirm?t=${Uri.encodeQueryComponent(widget.token)}');
  bool _saving = false;

  Future<void> _confirm() async {
    setState(() => _saving = true);
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    String? said;
    final done = await attempt(context, () async {
      said = (await ref.read(workspaceProvider).post('/chats/confirm', {'token': widget.token}))['message'] as String?;
    });
    if (!mounted) return;
    if (!done) return setState(() => _saving = false);
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(said ?? l.viConfirmDone)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FutureBuilder<Json>(
      future: _preview,
      builder: (context, snap) {
        if (snap.hasError) {
          // The server's own sentence says what to do ("This request expired").
          final error = snap.error!;
          final said = error is ApiException && error.error == ApiError.rejected ? error.code : null;
          return Text(said ?? describeError(l, error).$2, style: TextStyle(color: AP.t2, height: 1.5));
        }
        final data = snap.data;
        if (data == null) return Text(l.loading, style: TextStyle(color: AP.t2));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.viConfirmLead(data['companyName'] as String? ?? ''), style: const TextStyle(height: 1.5)),
            const SizedBox(height: AP.s3),
            ApCard(
              padding: const EdgeInsets.all(AP.s4),
              child: Text(l.viConfirmPayroll(data['period'] as String? ?? ''), style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
            const SizedBox(height: AP.s3),
            Text(l.viConfirmNote, style: TextStyle(fontSize: 13, color: AP.t2, height: 1.5)),
            const SizedBox(height: AP.s4),
            ApButton(l.viConfirmButton, loading: _saving, onPressed: _saving ? null : _confirm),
            const SizedBox(height: AP.s2),
            ApButton(l.cancel, kind: BtnKind.secondary, onPressed: () => Navigator.of(context).pop()),
          ],
        );
      },
    );
  }
}
