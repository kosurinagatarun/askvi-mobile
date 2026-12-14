import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../vi/vi_chat.dart' show newViId;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'books_screens.dart';
import 'forms.dart';
import 'money.dart';
import 'sales_actions.dart' show saveQuotePdf;

int _count(Object? quantity) => int.tryParse('$quantity') ?? 0;

/// What an estimate comes to, VAT included. Null when it carries a discount the
/// app does not work out.
int? estimateTotal(Json estimate) {
  if (estimate['discount'] != null) return null;
  var total = 0;
  for (final line in rowsOf(estimate['lines'])) {
    final price = cleanPrice('${line['unitPrice']}');
    final off = cleanPrice('${line['discount'] ?? '0'}');
    if (price == null || off == null || filsOf(off) != 0) return null;
    final net = _count(line['quantity']) * filsOf(price);
    total += net + vatOf(net, '${line['vatTreatment']}');
  }
  return total;
}

/// The next number, as the website counts them.
String nextEstimateNumber(Iterable<Json> estimates) {
  var highest = 1000;
  for (final e in estimates) {
    final n = int.tryParse(RegExp(r'^EST-(\d+)$').firstMatch('${e['number']}')?.group(1) ?? '');
    if (n != null && n > highest) highest = n;
  }
  return 'EST-${highest + 1}';
}

ApBadge _badge(AppLocalizations l, Object? status) => switch (status) {
  'issued' => ApBadge(l.estimateSent, kind: BadgeKind.info),
  'accepted' => ApBadge(l.estimateAccepted, kind: BadgeKind.pos),
  'declined' => ApBadge(l.estimateDeclined, kind: BadgeKind.neg),
  'expired' => ApBadge(l.estimateExpired, kind: BadgeKind.warn),
  'converted' => ApBadge(l.estimateInvoiced, kind: BadgeKind.pos),
  _ => ApBadge(l.statusSaved),
};

class EstimatesScreen extends ConsumerWidget {
  const EstimatesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return BooksPage(
      title: l.navEstimates,
      path: (id) => sharedBooks(id, 'estimates'),
      build_: (context, data, companyId) {
        final estimates = rowsOf(data['estimates']);
        final contacts = ref.watch(remoteProvider(sharedBooks(companyId, 'contacts?role=customer&limit=200'))).value;
        final names = {for (final c in rowsOf(contacts?['contacts'])) '${c['id']}': '${c['legalName']}'};
        return [
          ApButton(
            l.newEstimate,
            icon: TI.plus,
            onPressed: () async {
              final added = await showApSheet<bool>(
                context,
                title: l.newEstimate,
                builder: (_) => _NewEstimate(companyId: companyId, customers: names, number: nextEstimateNumber(estimates)),
              );
              if (added == true) ref.invalidate(remoteProvider);
            },
          ),
          const SizedBox(height: AP.s4),
          if (estimates.isEmpty)
            ApMessage(title: l.noEstimates, icon: TI.documents)
          else
            Column(children: [
              for (final e in estimates)
                ApRecord(
                  title: names['${e['customerId']}'] ?? '${e['number']}',
                  fields: [
                    (l.recNumber, Text('${e['number']}')),
                    (l.recDate, Text(dayText(context, e['issueDate']))),
                    (l.statusLabel, _badge(l, e['status'])),
                    if (estimateTotal(e) case final total?) (l.recTotal, Money(total, bold: true)),
                  ],
                  onTap: e['status'] == 'converted'
                      ? null
                      : () async {
                          final changed = await showApSheet<bool>(
                            context,
                            title: '${e['number']}',
                            builder: (_) => _Estimate(companyId: companyId, estimate: e, customer: names['${e['customerId']}']),
                          );
                          if (changed == true) ref.invalidate(remoteProvider);
                        },
                ),
            ]),
        ];
      },
    );
  }
}

class _NewEstimate extends ConsumerStatefulWidget {
  const _NewEstimate({required this.companyId, required this.customers, required this.number});
  final String companyId;
  final Map<String, String> customers;
  final String number;
  @override
  ConsumerState<_NewEstimate> createState() => _NewEstimateState();
}

class _NewEstimateState extends ConsumerState<_NewEstimate> {
  final _description = TextEditingController();
  final _quantity = TextEditingController(text: '1');
  final _price = TextEditingController();
  final _id = newViId();
  String? _customer;
  String _vat = 'standard';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _description.dispose();
    _quantity.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final price = cleanPrice(_price.text);
    final quantity = _count(_quantity.text.trim());
    if (_customer == null || _description.text.trim().isEmpty || price == null || quantity < 1) {
      return setState(() => _error = context.l10n.invoiceIncomplete);
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final today = DateTime.now();
    final done = await attempt(
      context,
      () => ref.read(workspaceProvider).put(sharedBooks(widget.companyId, 'estimates'), {
        'id': _id,
        'customerId': _customer,
        'number': widget.number,
        'issueDate': isoDay(today),
        'expiryDate': isoDay(today.add(const Duration(days: 30))),
        'paymentTerms': 'Net 14 days',
        'notes': '',
        'status': 'draft',
        'convertedInvoiceId': null,
        'convertedInvoiceNumber': null,
        'standardRateBasisPoints': 500,
        'lines': [
          {
            'id': 'line-1',
            'productId': null,
            'description': _description.text.trim(),
            'quantity': '$quantity',
            'unitPrice': price,
            'discount': '0.00',
            'vatTreatment': _vat,
          },
        ],
      }),
    );
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (widget.customers.isEmpty) return Text(l.addCustomerFirst);
    return SheetForm(
      children: [
        PickField<String>(label: l.customerName, value: _customer, options: widget.customers, onChanged: (c) => setState(() => _customer = c)),
        ApTextField(controller: _description, decoration: InputDecoration(labelText: l.lineDescription)),
        ApTextField(controller: _quantity, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l.lineQuantity)),
        ApTextField(
          controller: _price,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: '${l.linePrice} (AED)'),
        ),
        PickField<String>(
          label: l.vatLabel,
          value: _vat,
          options: {'standard': l.vatStandard, 'zero_rated': l.vatZero, 'exempt': l.vatExempt},
          onChanged: (v) => setState(() => _vat = v),
        ),
        if (_error != null) FormError(_error!),
        ApButton(l.save, loading: _busy, onPressed: _save),
      ],
    );
  }
}

/// Move an estimate along, or turn it into an invoice.
class _Estimate extends ConsumerStatefulWidget {
  const _Estimate({required this.companyId, required this.estimate, this.customer});
  final String companyId;
  final Json estimate;
  final String? customer;
  @override
  ConsumerState<_Estimate> createState() => _EstimateState();
}

class _EstimateState extends ConsumerState<_Estimate> {
  bool _busy = false;

  Future<void> _status(String status) async {
    if (_busy) return;
    setState(() => _busy = true);
    final done = await attempt(
      context,
      () => ref.read(workspaceProvider).put(sharedBooks(widget.companyId, 'estimates'), {...widget.estimate, 'status': status}),
    );
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  /// Saves an invoice with the same lines (not issued), then marks the estimate used.
  Future<void> _convert() async {
    if (_busy) return;
    final e = widget.estimate;
    setState(() => _busy = true);
    String? invoice;
    final done = await attempt(context, () async {
      final workspace = ref.read(workspaceProvider);
      final saved = await workspace.post('/books/${widget.companyId}/invoices', {
        // One estimate makes one invoice, however often this is tried.
        'key': 'app-est-${e['id']}',
        'customer': widget.customer,
        'issueDate': isoDay(DateTime.now()),
        'termsDays': 14,
        'notes': e['notes'] ?? '',
        'lines': [
          for (final line in rowsOf(e['lines']))
            {
              'description': line['description'],
              'quantity': _count(line['quantity']),
              'price': cleanPrice('${line['unitPrice']}'),
              'vat': line['vatTreatment'],
            },
        ],
      });
      invoice = saved['id'] as String?;
      await workspace.put(sharedBooks(widget.companyId, 'estimates'), {...e, 'status': 'converted', 'convertedInvoiceId': invoice});
    });
    if (!mounted) return;
    if (!done) return setState(() => _busy = false);
    final router = GoRouter.of(context);
    Navigator.of(context).pop(true);
    router.go('/books/invoices/$invoice');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final status = widget.estimate['status'];
    final convertible = widget.customer != null && estimateTotal(widget.estimate) != null && (status == 'issued' || status == 'accepted');
    return SheetForm(
      children: [
        for (final line in rowsOf(widget.estimate['lines'])) Text('${line['quantity']} × ${line['description']}'),
        if (_busy) const LinearProgressIndicator(minHeight: 2),
        SheetMenu([
          ApRow(title: l.savePdfLabel, icon: TI.documents, onTap: _busy ? null : () => saveQuotePdf(context, ref, widget.companyId, '${widget.estimate['id']}')),
          if (status == 'draft') ApRow(title: l.markSent, icon: TI.send, onTap: _busy ? null : () => _status('issued')),
          if (convertible) ApRow(title: l.makeInvoice, icon: TI.invoices, onTap: _busy ? null : _convert),
          if (status == 'issued') ApRow(title: l.markAccepted, icon: TI.check, onTap: _busy ? null : () => _status('accepted')),
          if (status == 'issued') ApRow(title: l.markDeclined, icon: TI.close, danger: true, onTap: _busy ? null : () => _status('declined')),
        ]),
        if (estimateTotal(widget.estimate) == null) Text(l.openEstimateOnWebsite, style: const TextStyle(color: AP.t2, fontSize: 13)),
      ],
    );
  }
}
