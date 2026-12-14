import 'package:flutter/material.dart';
import '../../design/icons.dart';
import '../books/forms.dart' show confirmFirst;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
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

/// The app screen for a website path, or null when the app has none.
String? appRouteFor(Uri uri) {
  final p = uri.path.replaceAll(RegExp(r'/+$'), '');
  final invoice = uri.queryParameters['invoice'];
  if (p == '/app/accounting/sales/invoices' && invoice != null && RegExp('^$_id\$').hasMatch(invoice)) return '/books/invoices/$invoice';
  const exact = <String, String>{
    '/app': '/home',
    '/app/inbox': '/home/inbox',
    '/app/notifications': '/home/notifications',
    '/app/accounting/invoices/new': '/books/invoices/new',
    '/app/accounting/invoices/native': '/books/invoices',
    '/app/accounting/invoices': '/books/invoices',
    '/app/accounting/sales/invoices': '/books/invoices',
    '/app/accounting/sales/credit-notes': '/books/invoices',
    '/app/accounting/sales/customers': '/books/customers',
    '/app/accounting/contacts': '/books/customers',
    '/app/accounting/purchases/vendors': '/books/customers',
    '/app/accounting/sales/estimates': '/books/estimates',
    '/app/accounting/expenses': '/books/expenses',
    '/app/accounting/purchases/bills': '/books/bills',
    '/app/accounting/bills': '/books/bills',
    '/app/accounting/products/native': '/books/products',
    '/app/accounting/products': '/books/products',
    '/app/accounting/vat': '/books/vat',
    '/app/accounting/journals': '/books/journals',
    '/app/accounting/banking': '/books/bank',
    '/app/payroll/employees': '/books/payroll/employees',
    '/app/payroll/payslips': '/books/payroll/payslips',
    '/app/payroll/gratuity': '/books/gratuity',
    '/app/requests': '/company/requests',
    '/app/reminders': '/company/compliance',
    '/app/documents': '/company/documents',
    '/app/tickets': '/more/support',
    '/app/billing': '/more/billing',
    '/app/team': '/more/team',
    '/app/settings': '/more/settings',
    '/app/referrals': '/more/refer',
  };
  final hit = exact[p];
  if (hit != null) return hit;
  if (p.startsWith('/app/accounting/reports')) return '/books/reports';
  if (p.startsWith('/app/accounting/settings')) return '/more/settings';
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

class ViWebLink extends ViLink {
  const ViWebLink(this.uri, {required this.ask});
  final Uri uri;
  final bool ask;
}

const _console = 'console.askvi.ae';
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
    // Any other page of ours opens on the app's own screen, never the website in the browser.
    final route = appRouteFor(uri);
    if (route != null) return ViAppLink(route);
  }
  return ViWebLink(uri, ask: !ours);
}

Future<void> openViLink(BuildContext context, WidgetRef ref, String? href) async {
  final l = context.l10n;
  switch (parseViLink(href)) {
    case null:
      toast(context, l.cannotOpen);
    case ViDocumentLink(:final path):
      await openFile(context, ref, path);
    case ViRequestLink(:final id):
      context.go('/company/requests/$id');
    case ViAppLink(:final route):
      context.go(route);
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
          return Text(said ?? describeError(l, error).$2, style: const TextStyle(color: AP.t2, height: 1.5));
        }
        final data = snap.data;
        if (data == null) return Text(l.loading, style: const TextStyle(color: AP.t2));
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
            Text(l.viConfirmNote, style: const TextStyle(fontSize: 13, color: AP.t2, height: 1.5)),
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
