import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/web_link.dart';
import '../../design/adaptive/page.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/providers.dart' show startRequest;
import 'companies.dart';

/// What a company's accountant or service firm leaves open for its client. The server sends it with the
/// companies, so a change by the firm reaches the menus without a new app version. The server still refuses by itself.
class FirmAccess {
  const FirmAccess({required this.name, this.books, this.payroll = true});
  final String name;

  /// Null: all of Books. Empty: none. Otherwise only these parts (estimates, invoices, expenses, bills, payments, reports).
  final List<String>? books;
  final bool payroll;

  static FirmAccess? read(Object? j) => j is Map
      ? FirmAccess(name: '${j['name'] ?? ''}', books: (j['books'] as List?)?.map((b) => '$b').toList(), payroll: j['payroll'] != false)
      : null;
}

/// The firm of the chosen company, or null: no firm, everything is open.
FirmAccess? firmOf(WidgetRef ref) => ref.watch(currentCompanyProvider)?.firm;

bool _payroll(String path) => path.startsWith('/books/payroll') || path.startsWith('/books/gratuity');

/// The parts that open a Books page. A payment is recorded on its invoice or bill, so payments open those lists too.
const _parts = <String, List<String>>{
  'invoices': ['invoices', 'payments'],
  'estimates': ['estimates'],
  'expenses': ['expenses'],
  'bills': ['bills', 'payments'],
  'customers': ['invoices', 'estimates'],
  'products': ['invoices', 'estimates'],
  'suppliers': ['expenses', 'bills'],
  'payments-received': ['payments'],
  'payments-made': ['payments'],
};

/// Can this page be opened, and so be shown in a menu?
bool pathOpen(FirmAccess? firm, String path) {
  if (firm == null) return true;
  final clean = path.split('?').first;
  if (_payroll(clean)) return firm.payroll;
  final books = firm.books;
  if (books == null) return true;
  if (clean == '/more/books-settings') return false;
  if (clean != '/books' && !clean.startsWith('/books/')) return true;
  if (books.isEmpty) return false;
  if (RegExp(r'^/books/(invoices|receipts|bills|expenses)/new$|/edit$').hasMatch(clean)) return canMake(firm, clean.split('/')[2]);
  // The overview shows the open places; the totals on it are left out without "reports".
  if (clean == '/books' || books.contains('reports')) return true;
  final page = clean.split('/')[2];
  if (page == 'receipts') return books.contains('invoices') && books.contains('payments');
  return _parts[page]?.any(books.contains) ?? false;
}

/// May the client add or change this? Seeing the books and reports is reading only.
bool canMake(FirmAccess? firm, String what) {
  final books = firm?.books;
  if (books == null) return true;
  return switch (what) {
    'receipts' => books.contains('invoices') && books.contains('payments'),
    'customers' || 'products' => books.contains('invoices') || books.contains('estimates'),
    'suppliers' => books.contains('expenses') || books.contains('bills'),
    'convert' => books.contains('estimates') && books.contains('invoices'),
    _ => books.contains(what),
  };
}

/// Totals (profit, bank, owed) are only right when all of the books may be seen.
bool seesTotals(FirmAccess? firm) => firm?.books == null || firm!.books!.contains('reports');

/// Stands in front of every Books and payroll screen, however it was opened: a menu, a link, a notification or Vi.
class FirmGate extends ConsumerWidget {
  const FirmGate(this.path, this.child, {super.key});
  final String path;
  final Widget child;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final company = ref.watch(currentCompanyProvider);
    return company == null || pathOpen(company.firm, path) ? child : FirmClosedScreen(company, payroll: _payroll(path));
  }
}

class FirmClosedScreen extends ConsumerWidget {
  const FirmClosedScreen(this.company, {super.key, this.payroll = false});
  final Company company;
  final bool payroll;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final firm = company.firm?.name ?? '';
    return ApPage(
      title: payroll ? l.navPayroll : l.navBooks,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AP.s6),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Icon(TI.lock, size: 32, color: AP.link),
                const SizedBox(height: AP.s4),
                Text(l.firmClosedTitle(firm), textAlign: TextAlign.center, style: const TextStyle(fontSize: 19, height: 1.3, fontWeight: FontWeight.w600)),
                const SizedBox(height: AP.s2),
                Text(l.firmClosedBody(company.name), textAlign: TextAlign.center, style: TextStyle(color: AP.t2, height: 1.5)),
                const SizedBox(height: AP.s5),
                ApButton(l.firmContact, onPressed: () => openWebPage(context, ref, '/app/settings/firm?company=${company.id}')),
                const SizedBox(height: AP.s2),
                ApButton(l.firmRequest, kind: BtnKind.secondary, onPressed: () => startRequest(context, ref, company)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
