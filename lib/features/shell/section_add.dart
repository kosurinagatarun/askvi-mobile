import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../l10n/l10n.dart';
import '../books/books_screens.dart' show showCustomerForm;
import '../books/estimate_screens.dart' show showNewEstimate;
import '../books/ledger_screens.dart' show showProductForm;
import '../books/payroll_screens.dart' show startPayroll;
import '../books/sales_more.dart' show showSupplierForm;
import '../company/companies.dart';
import '../company/firm_access.dart';
import '../workspace/providers.dart';
import '../workspace/workspace.dart';

typedef _Act = (String label, void Function() run);

/// The + of a section: what can be added there, in one small sheet. Each choice opens the screen or
/// form that already does the job, so permissions and checks stay exactly as they are there.
class SectionAdd extends ConsumerWidget {
  const SectionAdd(this.location, {super.key});
  final String location;

  static bool on(String location) => location == '/books' || location == '/books/payroll' || location == '/company/compliance';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final company = ref.watch(currentCompanyProvider);
    if (company == null || !pathOpen(company.firm, location)) return const SizedBox.shrink();
    final title = switch (location) {
      '/books' => l.addToBooks,
      '/books/payroll' => l.addToPayroll,
      _ => l.addToCompliance,
    };
    // Someone who may only read the books is not offered what they cannot save.
    // With a firm that opened some parts, those parts decide.
    final limited = company.firm?.books != null;
    if (location == '/books' && limited && !const ['invoices', 'estimates', 'expenses', 'bills', 'payments'].any((w) => canMake(company.firm, w))) return const SizedBox.shrink();
    final books = location == '/books' && !limited ? ref.watch(remoteProvider('/books/${company.id}/invoices')).value : null;
    if (location == '/books' && !limited && books?['canDraft'] != true) return const SizedBox.shrink();
    final payroll = location == '/books/payroll' ? ref.watch(remoteProvider('/payroll/${company.id}')).value : null;
    if (location == '/books/payroll' && payroll == null) return const SizedBox.shrink();
    return Semantics(
      button: true,
      label: title,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          _open(context, ref, title, company, payroll);
        },
        child: Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: AP.mid,
            borderRadius: BorderRadius.circular(17),
            boxShadow: const [BoxShadow(color: Color(0x402563EB), blurRadius: 16, offset: Offset(0, 6))],
          ),
          child: const Icon(TI.plus, size: 24, color: Colors.white),
        ),
      ),
    );
  }

  void _open(BuildContext context, WidgetRef ref, String title, Company company, Json? payroll) {
    final l = context.l10n;
    final id = company.id;
    bool may(String what) => canMake(company.firm, what);
    void Function() go(String path) => () => context.go(path);
    Future<void> form(Future<bool?> Function() show) async {
      if (await show() == true) ref.invalidate(remoteProvider);
    }

    final periods = [for (final p in payroll?['periods'] as List? ?? const []) '$p'];
    final groups = <(String?, List<_Act>)>[
      if (location == '/books') ...[
        (l.groupSales, [
          if (may('invoices')) (l.actInvoice, go('/books/invoices/new')),
          if (may('estimates')) (l.actEstimate, () => showNewEstimate(context, ref, id)),
          if (may('receipts')) (l.actReceipt, go('/books/receipts/new')),
          // A payment is recorded on its invoice or bill.
          if (may('payments')) (l.actReceivePayment, go('/books/invoices')),
        ]),
        (l.groupPurchases, [
          if (may('expenses')) (l.actExpense, go('/books/expenses/new')),
          if (may('bills')) (l.actBill, go('/books/bills/new')),
          if (may('payments')) (l.actPaySupplier, go('/books/bills')),
        ]),
        (l.groupContacts, [
          if (may('customers')) (l.addCustomer, () => form(() => showCustomerForm(context, id))),
          if (may('suppliers')) (l.salesAddSupplier, () => form(() => showSupplierForm(context, id))),
          if (may('products')) (l.addProduct, () => form(() => showProductForm(context, id))),
        ]),
      ] else if (location == '/books/payroll') ...[
        (l.groupPay, [
          if (payroll?['canPrepare'] == true && periods.isNotEmpty) (l.startPayroll, () => startPayroll(context, ref, id, periods)),
          (l.actPayslip, go('/books/payroll/payslips')),
          (l.actSalaryPayment, go('/books/payroll/payments')),
        ]),
        (l.navPeople, [
          (l.addEmployee, go('/books/payroll/employees/new')),
          (l.actGratuity, go('/books/gratuity')),
        ]),
      ] else
        (null, [
          (l.actLicence, go('/company/edit')),
          (l.actVisa, go('/company/people')),
          (l.uploadDocument, go('/company/documents')),
          (l.provAdd, () => form(() => showProviderForm(context, id))),
          (l.navRequests, () => startRequest(context, ref, company)),
        ]),
    ];
    groups.removeWhere((g) => g.$2.isEmpty);
    // These make something new, so they carry a plus; the others open a list to choose from.
    final creating = {l.actInvoice, l.actEstimate, l.actReceipt, l.actExpense, l.actBill, l.addCustomer, l.salesAddSupplier, l.addProduct, l.startPayroll, l.addEmployee, l.actVisa, l.uploadDocument, l.provAdd};
    showApSheet<void>(
      context,
      title: title,
      compact: true,
      builder: (sheet) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, (name, acts)) in groups.indexed) ...[
            if (i > 0) const SizedBox(height: 18),
            if (name != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AP.t3)),
              ),
            Wrap(spacing: 10, runSpacing: 10, children: [
              for (final (label, run) in acts)
                ActionButton(label, creates: creating.contains(label), onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(sheet).pop();
                  run();
                }),
            ]),
          ],
          const SizedBox(height: AP.s2),
        ],
      ),
    );
  }
}

/// One choice: just its words in a fine outline, as wide as it needs to be.
class ActionButton extends StatelessWidget {
  const ActionButton(this.label, {super.key, required this.onTap, this.creates = false});
  final String label;

  /// Makes something new: a plus follows the words.
  final bool creates;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: AP.surf2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: AP.t1)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(label, style: TextStyle(fontSize: 14.5, height: 1.25, fontWeight: FontWeight.w500, color: AP.t1))),
                if (creates) ...[const SizedBox(width: 10), Icon(TI.plus, size: 18, color: AP.t1)],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key});
  final IconData icon;
  @override
  Widget build(BuildContext context) => Container(
    width: 34,
    height: 34,
    decoration: BoxDecoration(color: AP.tint, borderRadius: BorderRadius.circular(10)),
    child: Icon(icon, size: 19, color: AP.link),
  );
}

/// A section's places as a grid of small icon tiles with a word under each.
class PlaceGrid extends StatelessWidget {
  const PlaceGrid(this.places, {super.key, this.columns = 4});
  final List<(IconData, String, String)> places;
  final int columns;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final n = MediaQuery.textScalerOf(context).scale(10) >= 13 ? 2 : columns;
      return Wrap(
        runSpacing: 4,
        children: [
          for (final (icon, label, path) in places)
            SizedBox(
              width: box.maxWidth / n,
              child: Semantics(
                button: true,
                label: label,
                excludeSemantics: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => context.go(path),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                    child: Column(
                      children: [
                        IconTile(icon),
                        const SizedBox(height: 7),
                        Text(label, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, height: 1.2, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
