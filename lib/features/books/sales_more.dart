import 'open_period.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/search_list.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/firm_access.dart';
import '../company/companies.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'books_screens.dart' show BooksPage;
import 'forms.dart';
import 'invoice_screens.dart' show TotalsCard;
import 'money.dart';
import 'sales_actions.dart' show savePdf, showEmailSheet;
import 'spend_screens.dart' show expenseCategories;

/// Sales → Credit notes, as on the website: issued ones and saved ones, each with the invoice it reduces.
class CreditNotesScreen extends ConsumerWidget {
  const CreditNotesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return BooksPage(
      title: l.navCreditNotes,
      path: (id) => '/books/$id/credit-notes',
      build_: (context, data, companyId) {
        final notes = rowsOf(data['creditNotes']);
        if (notes.isEmpty) return [ApMessage(title: l.salesNoCreditNotes, body: l.salesNoCreditNotesBody, icon: TI.invoices)];
        return [
          SearchList(
            rows: notes,
            text: (n) => '${n['customer']} ${n['number'] ?? ''} ${n['invoice'] ?? ''} ${n['reason'] ?? ''} ${amountWords(n['total'])}',
            filters: [(l.salesIssued, (n) => n['status'] == 'issued'), (l.statusSaved, (n) => n['status'] != 'issued')],
            builder: (shown) => Column(children: [
          for (final n in shown)
            ApRecord(
              title: '${n['customer']}',
              fields: [
                (l.recNumber, Text('${n['number'] ?? l.notIssued}')),
                if (n['date'] != null) (l.recDate, Text(dayText(context, n['date']))),
                if (n['invoice'] != null) (l.salesAppliedTo, Text('${n['invoice']}')),
                (l.statusLabel, n['status'] == 'issued' ? ApBadge(l.salesIssued, kind: BadgeKind.pos) : ApBadge(l.statusSaved)),
                (l.recTotal, Money(n['total'], bold: true)),
              ],
              onTap: () => _open(context, ref, companyId, n),
            ),
            ]),
          ),
        ];
      },
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref, String companyId, Json n) async {
    final l = context.l10n;
    final issued = n['status'] == 'issued';
    final chosen = await showApSheet<String>(
      context,
      title: '${n['number'] ?? l.creditNote} · ${money(n['total'])}',
      builder: (c) => SheetForm(
        children: [
          if (n['reason'] != null) Text('${n['reason']}', style: TextStyle(color: AP.t2)),
          if (n['invoice'] != null) Text(l.salesAgainstInvoice('${n['invoice']}'), style: TextStyle(color: AP.t2)),
          if (!issued) Text(l.savedNotIssued, style: TextStyle(color: AP.t2, fontSize: 13)),
          SheetMenu([
            if (issued) ApRow(title: l.savePdfLabel, icon: TI.documents, onTap: () => Navigator.pop(c, 'pdf')),
            if (issued) ApRow(title: l.emailDocument, icon: TI.mail, onTap: () => Navigator.pop(c, 'email')),
            if (n['invoiceId'] != null) ApRow(title: l.salesOpenInvoice, icon: TI.invoices, onTap: () => Navigator.pop(c, 'invoice')),
          ]),
        ],
      ),
    );
    if (chosen == null || !context.mounted) return;
    switch (chosen) {
      case 'pdf':
        await savePdf(context, ref, companyId, '${n['id']}');
      case 'email':
        await showEmailSheet(
          context,
          companyId: companyId,
          documentId: '${n['id']}',
          number: n['number'] as String?,
          company: ref.read(currentCompanyProvider)?.name,
        );
      case 'invoice':
        context.go('/books/invoices/${n['invoiceId']}');
    }
  }
}

/// Payments received from customers ([incoming]) or made to suppliers, from the posted books.
class PaymentsListScreen extends ConsumerWidget {
  const PaymentsListScreen({super.key, required this.incoming});
  final bool incoming;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return BooksPage(
      title: incoming ? l.navPaymentsIn : l.navPaymentsOut,
      path: (id) => '/books/$id/payments?direction=${incoming ? 'in' : 'out'}',
      build_: (context, data, companyId) {
        final payments = rowsOf(data['payments']);
        final open = (data['open'] as Map?) ?? const {};
        return [
          TotalsCard([(incoming ? l.salesCustomersOwe : l.salesYouStillOwe, open['total'] ?? 0)]),
          const SizedBox(height: AP.s4),
          if (payments.isEmpty)
            ApMessage(
              title: incoming ? l.salesNoPaymentsIn : l.salesNoPaymentsOut,
              body: incoming ? l.salesNoPaymentsInBody : l.salesNoPaymentsOutBody,
              icon: TI.bank,
            )
          else
            SearchList(
              rows: payments,
              text: (p) => '${p['who'] ?? ''} ${p['method'] ?? ''} ${p['detail'] ?? ''} ${p['appliedTo'] ?? ''} ${dayText(context, p['date'])} ${amountWords(p['amount'])}',
              builder: (shown) => Column(children: [
            for (final p in shown)
              ApRecord(
                title: '${p['who'] ?? l.paymentLabel}',
                fields: [
                  (l.recDate, Text(dayText(context, p['date']))),
                  if (p['method'] != null || p['detail'] != null)
                    (l.salesMethod, Text(joined([p['method'], p['detail']]))),
                  if (p['appliedTo'] != null) (l.salesAppliedTo, Text('${p['appliedTo']}')),
                  (l.amountLabel, Money(p['amount'], bold: true)),
                ],
                // A customer payment opens the invoice it paid.
                onTap: incoming && p['appliedId'] != null ? () => context.go('/books/invoices/${p['appliedId']}') : null,
              ),
              ]),
            ),
        ];
      },
    );
  }
}

Future<bool?> showSupplierForm(BuildContext context, String companyId, {ValueChanged<Json>? onSaved}) =>
    showApForm<bool>(context, title: context.l10n.salesAddSupplier, builder: (_) => _SupplierForm(companyId, onSaved: onSaved));

/// Purchases → Suppliers: the company's supplier contacts, as Customers does for customers.
class SuppliersScreen extends ConsumerWidget {
  const SuppliersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return BooksPage(
      title: l.navSuppliers,
      path: (id) => sharedBooks(id, 'contacts?role=supplier&limit=200'),
      build_: (context, data, companyId) {
        final rows = rowsOf(data['contacts']).where((c) => c['status'] != 'archived').toList();
        return [
          ApButton(
            l.salesAddSupplier,
            icon: TI.plus,
            onPressed: () async {
              final added = await showSupplierForm(context, companyId);
              if (added == true) ref.invalidate(remoteProvider);
            },
          ),
          const SizedBox(height: AP.s4),
          if (rows.isEmpty)
            ApMessage(title: l.salesNoSuppliers, icon: TI.company)
          else
            Consumer(
              builder: (context, ref, _) {
                // What is still owed on bills in the books, by supplier name.
                final spend = rowsOf(ref.watch(remoteProvider('/books/$companyId/spend')).value?['documents']);
                final owed = <String, int>{};
                for (final d in spend) {
                  if (d['status'] != 'unpaid') continue;
                  final name = '${d['supplier']}'.trim().toLowerCase();
                  owed[name] = (owed[name] ?? 0) + ((d['remaining'] as num?) ?? 0).toInt();
                }
                return SearchList(
                  rows: rows,
                  capped: rowsOf(data['contacts']).length >= 200,
                  text: (c) => '${c['legalName']} ${c['email'] ?? ''} ${c['phone'] ?? ''} ${c['trn'] ?? ''}',
                  filters: [(l.youOwe, (c) => (owed['${c['legalName']}'.trim().toLowerCase()] ?? 0) > 0)],
                builder: (shown) => CardList([
                  for (final c in shown)
                    ApRow(
                      title: '${c['legalName']}',
                      subtitle: ['${c['email'] ?? ''}', '${c['phone'] ?? ''}'].where((v) => v.isNotEmpty).firstOrNull,
                      icon: TI.company,
                      trailing: switch (owed['${c['legalName']}'.trim().toLowerCase()]) {
                        final amount? when amount > 0 => Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [Money(amount, bold: true), const SizedBox(height: 4), ApBadge(l.youOwe, kind: BadgeKind.warn)],
                          ),
                        _ => null,
                      },
                      onTap: () async {
                        final changed = await showApForm<bool>(context, title: l.salesEditSupplier, builder: (_) => _SupplierForm(companyId, existing: c));
                        if (changed == true) ref.invalidate(remoteProvider);
                      },
                    ),
                ]),
                );
              },
            ),
        ];
      },
    );
  }
}

class _SupplierForm extends ConsumerStatefulWidget {
  const _SupplierForm(this.companyId, {this.existing, this.onSaved});

  /// The supplier as saved, with the id the server gave it.
  final ValueChanged<Json>? onSaved;
  final String companyId;
  final Json? existing;
  @override
  ConsumerState<_SupplierForm> createState() => _SupplierFormState();
}

class _SupplierFormState extends ConsumerState<_SupplierForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _trn = TextEditingController();
  final _address = TextEditingController();
  String _category = 'Other';
  bool _busy = false;
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    String saved(String key) => '${widget.existing?[key] ?? ''}';
    _name.text = saved('legalName');
    _email.text = saved('email');
    _phone.text = saved('phone');
    _trn.text = saved('trn');
    _address.text = saved('addressLine');
    if (expenseCategories.contains(widget.existing?['defaultExpenseCategory'])) _category = '${widget.existing!['defaultExpenseCategory']}';
  }

  @override
  void dispose() {
    for (final field in [_name, _email, _phone, _trn, _address]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _remove() async {
    final id = widget.existing!['id'];
    final gone = await removeRecord(
      context,
      name: '${widget.existing!['legalName']}',
      remove: () => ref.read(workspaceProvider).post(sharedBooks(widget.companyId, 'contacts/$id/archive'), const {}),
    );
    if (gone && mounted) Navigator.of(context).pop(true);
  }

  Future<void> _save() async {
    if (_busy) return;
    if (_name.text.trim().length < 2 || _address.text.trim().length < 2) return setState(() => _missing = true);
    setState(() => _busy = true);
    // What this form does not show is sent back as it was.
    final old = widget.existing;
    final contact = <String, dynamic>{
      for (final (key, fallback) in const [
        ('contactPerson', ''),
        ('country', 'AE'),
        ('paymentTerms', 'Net 30 days'),
        ('roles', 'supplier'),
        ('openingBalance', '0.00'),
        ('currency', 'AED'),
      ])
        key: old?[key] ?? fallback,
      // The server will not take a supplier without one.
      'defaultExpenseCategory': _category,
      'legalName': _name.text.trim(),
      'email': _email.text.trim(),
      'phone': _phone.text.trim(),
      'addressLine': _address.text.trim(),
      'trn': _trn.text.trim(),
    };
    final body = {'apiVersion': 'v1', 'contact': contact};
    Json? saved;
    final done = await attempt(context, () async {
      final workspace = ref.read(workspaceProvider);
      saved = await (old == null
          ? workspace.post(sharedBooks(widget.companyId, 'contacts'), body)
          : workspace.patch(sharedBooks(widget.companyId, 'contacts/${old['id']}'), body));
    });
    if (!mounted) return;
    if (done) {
      final record = saved?['contact'];
      widget.onSaved?.call({...contact, 'id': record is Map ? record['id'] : null});
    }
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SheetForm(
      children: [
        ApField(label: l.supplierName, controller: _name, autofocus: widget.existing == null),
        ApField(label: l.addressLabel, controller: _address, error: _missing ? l.nameAndAddress : null),
        ApField(label: l.emailOptional, controller: _email, keyboard: TextInputType.emailAddress),
        ApField(label: l.phoneOptional, controller: _phone, keyboard: TextInputType.phone),
        ApField(label: l.trnOptional, controller: _trn, keyboard: TextInputType.number),
        PickField<String>(
          label: l.salesUsualCategory,
          value: _category,
          options: {for (final c in expenseCategories) c: c},
          onChanged: (c) => setState(() => _category = c),
        ),
      ],
      foot: FormFoot(main: ApButton(widget.existing == null ? l.save : l.saveChanges, loading: _busy, onPressed: _save),
        second: widget.existing == null ? null : ApButton(l.removeLabel, kind: BtnKind.secondary, onPressed: _busy ? null : _remove)),
    );
  }
}

/// Purchases → Supplier credits: credits suppliers gave, each against a posted bill.
class VendorCreditsScreen extends ConsumerWidget {
  const VendorCreditsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return BooksPage(
      title: l.navVendorCredits,
      path: (id) => '/books/$id/vendor-credits',
      build_: (context, data, companyId) {
        final credits = rowsOf(data['credits']);
        final bills = rowsOf(data['bills']);
        return [
          Text(l.salesSupplierCreditIntro, style: TextStyle(color: AP.t2, fontSize: 13.5, height: 1.45)),
          const SizedBox(height: AP.s3),
          if (data['canPost'] == true && firmOf(ref)?.books == null) ...[
            ApButton(
              l.salesNewSupplierCredit,
              icon: TI.plus,
              onPressed: bills.isEmpty
                  ? () => toast(context, l.salesNoOpenBills)
                  : () async {
                      final done = await showApForm<bool>(context, title: l.salesNewSupplierCredit, builder: (_) => _NewVendorCredit(companyId, data));
                      if (done == true && context.mounted) {
                        ref.invalidate(remoteProvider);
                        toast(context, l.salesSupplierCreditDone);
                      }
                    },
            ),
            const SizedBox(height: AP.s4),
          ],
          if (credits.isEmpty)
            ApMessage(title: l.salesNoSupplierCredits, body: l.salesNoSupplierCreditsBody, icon: TI.bills)
          else ...[
            TotalsCard([(l.totalAmount, data['total'] ?? 0)]),
            const SizedBox(height: AP.s3),
            SearchList(
              rows: credits,
              text: (c) => '${c['supplier']} ${c['reference']} ${c['bill'] ?? ''} ${dayText(context, c['date'])} ${amountWords(c['amount'])}',
              builder: (shown) => Column(children: [
            for (final c in shown)
              ApRecord(
                title: '${c['supplier']}',
                fields: [
                  (l.recNumber, Text('${c['reference']}')),
                  (l.recDate, Text(dayText(context, c['date']))),
                  if (c['bill'] != null) (l.salesAppliedTo, Text('${c['bill']}')),
                  (l.amountLabel, Money(c['amount'], bold: true)),
                ],
              ),
              ]),
            ),
          ],
        ];
      },
    );
  }
}

class _NewVendorCredit extends ConsumerStatefulWidget {
  const _NewVendorCredit(this.companyId, this.data);
  final String companyId;
  final Json data;
  @override
  ConsumerState<_NewVendorCredit> createState() => _NewVendorCreditState();
}

class _NewVendorCreditState extends ConsumerState<_NewVendorCredit> {
  final _amount = TextEditingController();
  final _reason = TextEditingController();
  final _once = OnceKey();
  DateTime _date = DateTime.now();
  String? _bill;
  String? _account;
  bool _includesVat = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  Future<void> _post(Json? bill, String? account) async {
    if (_busy) return;
    final l = context.l10n;
    final typed = cleanPrice(_amount.text);
    final fils = typed == null ? 0 : filsOf(typed);
    final owed = ((bill?['remaining'] as num?) ?? 0).toInt();
    if (bill == null || account == null) return setState(() => _error = l.spendIncomplete);
    if (fils <= 0 || fils > owed) return setState(() => _error = l.paymentTooMuch(money(owed)));
    if (!await confirmFirst(context, title: l.salesSupplierCreditConfirm, body: l.salesSupplierCreditConfirmBody(money(fils)), action: l.salesNewSupplierCredit, icon: TI.check)) return;
    if (!mounted) return;
    final body = <String, dynamic>{
      'op': 'post_vendor_credit',
      'confirmed': true,
      'entryDate': isoDay(_date),
      'billDocumentId': bill['id'],
      'totalMinor': '$fils',
      'includesVat': _includesVat,
      'expenseAccountCode': account,
      'reason': _reason.text.trim(),
    };
    setState(() {
      _busy = true;
      _error = null;
    });
    final done = await attempt(context, () async {
      final workspace = ref.read(workspaceProvider);
      final period = widget.data['periodId'] as String? ?? await openPeriodOrAsk(context, workspace, widget.companyId);
      await workspace.post(sharedBooks(widget.companyId, 'journals'), {...body, 'periodId': period, 'idempotencyKey': _once.of(body)});
    });
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final bills = {for (final b in rowsOf(widget.data['bills'])) '${b['id']}': b};
    final accounts = {for (final a in rowsOf(widget.data['expenseAccounts'])) '${a['code']}': '${a['code']} · ${a['name']}'};
    final account = _account ?? (accounts.containsKey('5000') ? '5000' : accounts.keys.firstOrNull);
    final bill = bills[_bill];
    return SheetForm(
      children: [
        PickField<String>(
          label: l.salesBillLabel,
          value: _bill,
          options: {
            for (final MapEntry(:key, value: b) in bills.entries) key: joined([b['supplier'], b['reference'], money(b['remaining'])]),
          },
          onChanged: (id) => setState(() {
            _bill = id;
            _error = null;
          }),
        ),
        ApTextField(
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() => _error = null),
          decoration: InputDecoration(labelText: '${l.amountLabel} (AED)'),
        ),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.amountIncludesVat), value: _includesVat, onChanged: (v) => setState(() => _includesVat = v)),
        PickField<String>(label: l.salesExpenseAccount, value: account, options: accounts, onChanged: (c) => setState(() => _account = c)),
        DateField(label: l.dateLabel, value: _date, onChanged: (d) => setState(() => _date = d)),
        ApTextField(controller: _reason, maxLength: 200, decoration: InputDecoration(labelText: l.creditReason, counterText: '')),
      ],
      foot: FormFoot(main: ApButton(l.save, loading: _busy, onPressed: () => _post(bill, account)), error: _error),
    );
  }
}
