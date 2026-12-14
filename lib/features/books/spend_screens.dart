import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import '../company/intake.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'books_screens.dart';
import 'forms.dart';
import 'money.dart';
import 'sales_actions.dart';

/// As the website names them.
const expenseCategories = [
  'Office supplies',
  'Software and hosting',
  'Printing',
  'Travel and transport',
  'Meals and entertainment',
  'Professional services',
  'Utilities',
  'Marketing',
  'Shipping and delivery',
  'Bank charges',
  'Training',
  'Other',
];

/// Net and VAT, rounded the way the server rounds them. [fils] is the amount typed,
/// which either already includes VAT or has it added on top.
(int net, int tax) spendAmounts(int fils, String vat, bool includesVat) {
  final net = includesVat && vat == 'standard' ? (fils * 10000) ~/ 10500 : fils;
  return (net, vatOf(net, vat));
}

class SpendScreen extends ConsumerWidget {
  const SpendScreen(this.kind, {super.key});

  /// `bill` or `expense`.
  final String kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final bills = kind == 'bill';
    return BooksPage(
      title: bills ? l.navBills : l.navExpenses,
      path: (id) => '/books/$id/spend',
      build_: (context, data, companyId) {
        final rows = rowsOf(data['documents']).where((d) => d['kind'] == kind).toList();
        return [
          if (data['canDraft'] == true) ...[
            ApButton(
              bills ? l.addBill : l.addExpense,
              icon: TI.plus,
              onPressed: () => context.go('/books/${bills ? 'bills' : 'expenses'}/new'),
            ),
            const SizedBox(height: AP.s4),
          ],
          if (rows.isEmpty)
            ApMessage(title: bills ? l.noBills : l.noExpenses, icon: bills ? TI.bills : TI.expenses)
          else
            Column(children: [
              for (final d in rows)
                ApRecord(
                  title: '${d['supplier']}',
                  fields: [
                    if ('${d['category'] ?? ''}'.isNotEmpty) (l.recCategory, Text('${d['category']}')),
                    (l.recDate, Text(dayText(context, d['issueDate']))),
                    (
                      l.statusLabel,
                      switch (d['status']) {
                        'paid' => ApBadge(l.statusPaid, kind: BadgeKind.pos),
                        'unpaid' => ApBadge(l.statusUnpaid, kind: BadgeKind.warn),
                        _ => ApBadge(l.statusSaved),
                      },
                    ),
                    (l.recTotal, Money(d['total'], bold: true)),
                  ],
                  // Only what can still be acted on opens.
                  onTap: switch (d['status']) {
                    'paid' => null,
                    'unpaid' => data['canPost'] == true ? () => _pay(context, ref, companyId, d) : null,
                    _ => data['canPost'] == true || data['canDraft'] == true
                        ? () => _saved(context, ref, companyId, d, post: data['canPost'] == true, draft: data['canDraft'] == true)
                        : null,
                  },
                ),
            ]),
        ];
      },
    );
  }

  Future<void> _pay(BuildContext context, WidgetRef ref, String companyId, Json d) => showPaymentSheet(
    context,
    ref,
    companyId: companyId,
    documentId: '${d['id']}',
    received: false,
    owed: (d['remaining'] as num).toInt(),
  );

  /// What can be done with one that is not yet in the books.
  Future<void> _saved(BuildContext context, WidgetRef ref, String companyId, Json d, {required bool post, required bool draft}) async {
    final l = context.l10n;
    final chosen = await showApSheet<String>(
      context,
      title: '${d['supplier']} · ${money(d['total'])}',
      builder: (c) => SheetMenu(
        [
          if (post) ApRow(title: l.recordInBooks, icon: TI.check, onTap: () => Navigator.pop(c, 'record')),
          if (draft) ApRow(title: l.editLabel, icon: TI.pencil, onTap: () => Navigator.pop(c, 'edit')),
          if (draft) ApRow(title: l.removeLabel, icon: TI.trash, danger: true, onTap: () => Navigator.pop(c, 'remove')),
        ],
      ),
    );
    if (chosen == null || !context.mounted) return;
    if (chosen == 'edit') return context.go('/books/${kind == 'bill' ? 'bills' : 'expenses'}/${d['id']}');
    if (chosen == 'remove') {
      final gone = await removeRecord(
        context,
        name: '${d['supplier']}',
        remove: () => ref.read(workspaceProvider).post(sharedBooks(companyId, 'spend/${d['id']}/archive'), const {}),
      );
      if (gone) ref.invalidate(remoteProvider);
      return;
    }
    await _record(context, ref, companyId, d);
  }

  Future<void> _record(BuildContext context, WidgetRef ref, String companyId, Json d) async {
    final l = context.l10n;
    final yes = await confirmFirst(
      context,
      title: l.recordInBooksTitle,
      body: l.recordInBooksBody('${d['supplier']}', money(d['total'])),
      action: l.recordInBooks,
      icon: TI.check,
    );
    if (!yes || !context.mounted) return;
    await attempt(context, () async {
      final workspace = ref.read(workspaceProvider);
      final period = await openPeriodId(workspace, companyId, l.noOpenPeriod);
      await workspace.post(sharedBooks(companyId, 'journals'), {
        'op': 'post_document',
        'confirmed': true,
        'documentId': d['id'],
        'periodId': period,
        'idempotencyKey': 'app-issue-${d['id']}',
      });
    });
    ref.invalidate(remoteProvider);
  }
}

class NewSpendScreen extends ConsumerStatefulWidget {
  const NewSpendScreen(this.kind, {super.key, this.editId});
  final String kind;

  /// The saved bill or expense being changed, or null for a new one.
  final String? editId;
  @override
  ConsumerState<NewSpendScreen> createState() => _NewSpendScreenState();
}

class _NewSpendScreenState extends ConsumerState<NewSpendScreen> {
  final _supplier = TextEditingController();
  final _reference = TextEditingController();
  final _description = TextEditingController();
  final _amount = TextEditingController();
  final _once = OnceKey();
  DateTime _date = DateTime.now();
  int _dueDays = 30;
  String _category = 'Other';
  String _vat = 'standard';
  bool _includesVat = true;
  String? _account;
  PickedDocument? _receipt;
  bool _reading = false;
  bool _busy = false;
  String? _error;

  /// What is being changed: its revision, and what the form does not show.
  int? _revision;
  String? _attachmentName;

  bool get _bill => widget.kind == 'bill';

  /// Fills the form from a saved one. False when it holds more than this form can keep.
  bool _fill(Json saved) {
    if (_revision != null) return true;
    final payload = (saved['payload'] as Map?) ?? const {};
    final lines = rowsOf(payload['lines']);
    final revision = (saved['headRevision'] as num?)?.toInt();
    if (revision == null || lines.length != 1 || lines.first['quantity'] != 1 || payload['opening'] != null || payload['standardRateBasisPoints'] != 500) {
      return false;
    }
    final line = lines.first;
    _revision = revision;
    _supplier.text = '${payload['supplierName']}';
    _reference.text = '${payload['supplierInvoiceNumber']}';
    _description.text = '${line['description']}';
    _amount.text = plainAmount(line['unitMinor'] as num);
    _category = '${line['category']}';
    _vat = '${line['vatTreatment']}';
    _includesVat = line['amountMode'] == 'inclusive';
    _date = DateTime.tryParse('${payload['issueDate']}') ?? _date;
    final due = DateTime.tryParse('${payload['dueDate']}');
    if (due != null) _dueDays = DateTime.utc(due.year, due.month, due.day).difference(DateTime.utc(_date.year, _date.month, _date.day)).inDays;
    _account = payload['paymentAccount'] as String?;
    _attachmentName = payload['attachmentName'] as String?;
    return true;
  }

  @override
  void dispose() {
    for (final field in [_supplier, _reference, _description, _amount]) {
      field.dispose();
    }
    super.dispose();
  }

  /// Reads a photo or PDF and fills what it can. The person checks it before saving.
  Future<void> _scan(Company company, Future<PickedDocument?> Function() pick) async {
    if (_reading) return;
    final l = context.l10n;
    final file = await pick();
    if (file == null || !mounted) return;
    if (file.bytes.length > scanMaxBytes) return setState(() => _error = l.scanTooLarge);
    setState(() {
      _reading = true;
      _error = null;
      _receipt = file;
    });
    await attempt(context, () async {
      final answer = await ref.read(workspaceProvider).file(sharedBooks(company.id, 'spend/extract'), file);
      final found = (answer['extraction'] as Map?) ?? const {};
      Object? value(String field) => (found[field] as Map?)?['value'];
      if (!mounted) return;
      setState(() {
        if (value('supplierName') case final String name) _supplier.text = name;
        if (value('invoiceNumber') case final String number) _reference.text = number;
        if (value('lineDescription') case final String text) _description.text = text;
        if (value('grossMinor') case final num gross when gross > 0) {
          _amount.text = '${gross ~/ 100}.${(gross.toInt() % 100).toString().padLeft(2, '0')}';
          _includesVat = true;
        }
        if (value('issueDate') case final String day) _date = DateTime.tryParse(day) ?? _date;
        if (found['category'] case final String category when expenseCategories.contains(category)) _category = category;
      });
    });
    if (mounted) setState(() => _reading = false);
  }

  /// The supplier on file with this name, or a new one.
  Future<String> _supplierId(Workspace workspace, String companyId, String name, String category) async {
    final saved = await workspace.get(sharedBooks(companyId, 'contacts?role=supplier&limit=200'));
    for (final contact in rowsOf(saved['contacts'])) {
      if ('${contact['legalName']}'.trim().toLowerCase() == name.toLowerCase()) return '${contact['id']}';
    }
    final made = await workspace.post(sharedBooks(companyId, 'contacts'), {
      'apiVersion': 'v1',
      'contact': {
        'legalName': name,
        'contactPerson': '',
        'email': '',
        'phone': '',
        'addressLine': 'United Arab Emirates',
        'country': 'AE',
        'trn': '',
        'paymentTerms': 'Net 30 days',
        'roles': 'supplier',
        // The server will not take a supplier without one.
        'defaultExpenseCategory': category,
        'openingBalance': '0.00',
        'currency': 'AED',
      },
    });
    return '${(made['contact'] as Map)['id']}';
  }

  Future<void> _save(Company company, String? account) async {
    if (_busy) return;
    final l = context.l10n;
    final supplier = _supplier.text.trim();
    final reference = _reference.text.trim();
    final amount = cleanPrice(_amount.text);
    if (supplier.length < 2 || _description.text.trim().isEmpty || amount == null || filsOf(amount) <= 0) {
      return setState(() => _error = l.spendIncomplete);
    }
    if (!RegExp(r'^[A-Za-z0-9-]{2,30}$').hasMatch(reference)) return setState(() => _error = l.referenceRule);
    if (!_bill && account == null) return setState(() => _error = l.chooseAccount);
    final fils = filsOf(amount);
    final (net, tax) = spendAmounts(fils, _vat, _includesVat);
    final payload = <String, dynamic>{
      'schemaVersion': 1,
      'spendKind': widget.kind,
      'issueDate': isoDay(_date),
      'dueDate': isoDay(_bill ? _date.add(Duration(days: _dueDays)) : _date),
      'currency': 'AED',
      'supplierName': supplier,
      'supplierInvoiceNumber': reference,
      'standardRateBasisPoints': 500,
      'paymentAccount': _bill ? null : account,
      'attachmentName': _receipt?.name ?? _attachmentName,
      'reviewed': true,
      'lines': [
        {
          'description': _description.text.trim(),
          'quantity': 1,
          'unitMinor': fils,
          'taxMinor': tax,
          'category': _category,
          'vatTreatment': _vat,
          'amountMode': _includesVat ? 'inclusive' : 'exclusive',
        },
      ],
      'netMinor': net,
      'taxMinor': tax,
      'grossMinor': net + tax,
    };
    setState(() {
      _busy = true;
      _error = null;
    });
    final workspace = ref.read(workspaceProvider);
    String? id;
    await attempt(context, () async {
      final partyId = await _supplierId(workspace, company.id, supplier, _category);
      if (widget.editId case final editing?) {
        await workspace.patch(sharedBooks(company.id, 'spend/$editing/draft'), {
          'apiVersion': 'v1',
          'expectedRevision': _revision,
          'partyId': partyId,
          'payload': payload,
        });
        id = editing;
        return;
      }
      final saved = await workspace.post(sharedBooks(company.id, 'spend/drafts'), {
        'apiVersion': 'v1',
        'spendKind': widget.kind,
        'idempotencyKey': _once.of(payload),
        'partyId': partyId,
        'payload': payload,
      });
      id = saved['documentId'] as String? ?? (saved['document'] as Map?)?['id'] as String?;
    });
    if (!mounted) return;
    if (id == null) return setState(() => _busy = false);
    // The bill is saved even if keeping the photo with it fails.
    if (_receipt case final file?) {
      try {
        await workspace.file(sharedBooks(company.id, 'documents/$id/attachments'), file);
      } catch (_) {
        if (mounted) toast(context, l.receiptNotKept);
      }
    }
    if (!mounted) return;
    ref.invalidate(remoteProvider);
    toast(context, l.savedRecordNext);
    context.go('/books/${_bill ? 'bills' : 'expenses'}');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final picker = ref.watch(licencePickerProvider);
    final fils = filsOf(cleanPrice(_amount.text) ?? '0');
    final (net, tax) = spendAmounts(fils, _vat, _includesVat);
    void changed(String _) => setState(() => _error = null);
    Widget form(Company company) {
        final books = ref.watch(remoteProvider('/books/${company.id}')).value;
        final accounts = {for (final a in rowsOf(books?['bank'])) '${a['code']}': '${a['name']}'};
        final account = _account ?? accounts.keys.firstOrNull;
        // An account named on the website is kept as a choice.
        if (_account case final kept? when !accounts.containsKey(kept)) accounts[kept] = kept;
        return ApScroll(
          maxWidth: 640,
          children: [
            Row(
              children: [
                if (picker.hasCamera) ...[
                  Expanded(child: ApButton(l.photographReceipt, icon: TI.camera, kind: BtnKind.secondary, onPressed: () => _scan(company, picker.camera))),
                  const SizedBox(width: AP.s2),
                ],
                Expanded(child: ApButton(l.chooseReceipt, icon: TI.upload, kind: BtnKind.secondary, onPressed: () => _scan(company, picker.file))),
              ],
            ),
            if (_reading) ...[const SizedBox(height: AP.s3), const LinearProgressIndicator(), Text(l.readingReceipt)],
            if (_receipt != null && !_reading) ...[
              const SizedBox(height: AP.s2),
              Text(l.checkWhatWasRead(_receipt!.name), style: const TextStyle(color: AP.t2, fontSize: 13)),
            ],
            const SizedBox(height: AP.s4),
            ApCard(
              padding: const EdgeInsets.all(AP.s4),
              child: SheetForm(
              children: [
                ApTextField(controller: _supplier, onChanged: changed, decoration: InputDecoration(labelText: l.supplierName)),
                ApTextField(controller: _reference, onChanged: changed, decoration: InputDecoration(labelText: l.supplierReference)),
                DateField(label: l.dateLabel, value: _date, onChanged: (d) => setState(() => _date = d)),
                if (_bill)
                  PickField<int>(
                    label: l.paymentDue,
                    value: _dueDays,
                    options: {0: l.dueOnReceipt, 7: l.inDays(7), 14: l.inDays(14), 30: l.inDays(30), if (![0, 7, 14, 30].contains(_dueDays)) _dueDays: l.inDays(_dueDays)},
                    onChanged: (d) => setState(() => _dueDays = d),
                  )
                else
                  PickField<String>(label: l.paidFrom, value: account, options: accounts, onChanged: (c) => setState(() => _account = c)),
                ApTextField(controller: _description, onChanged: changed, decoration: InputDecoration(labelText: l.lineDescription)),
                PickField<String>(
                  label: l.categoryLabel,
                  value: _category,
                  options: {for (final c in expenseCategories) c: c},
                  onChanged: (c) => setState(() => _category = c),
                ),
                ApTextField(
                  controller: _amount,
                  onChanged: changed,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: '${l.amountLabel} (AED)'),
                ),
                PickField<String>(
                  label: l.vatLabel,
                  value: _vat,
                  options: {'standard': l.vatStandard, 'zero_rated': l.vatZero, 'exempt': l.vatExempt, 'out_of_scope': l.vatOutOfScope},
                  onChanged: (v) => setState(() => _vat = v),
                ),
                if (_vat == 'standard')
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.amountIncludesVat),
                    value: _includesVat,
                    onChanged: (v) => setState(() => _includesVat = v),
                  ),
                Text('${l.netAmount} ${money(net)} · ${l.vatLabel} ${money(tax)} · ${l.totalAmount} ${money(net + tax)}'),
                if (_error != null) FormError(_error!),
                ApButton(widget.editId == null ? l.save : l.saveChanges, loading: _busy, onPressed: _reading ? null : () => _save(company, account)),
              ],
            )),
          ],
        );
    }
    final editing = widget.editId;
    return CompanyPage(
      title: editing == null ? (_bill ? l.addBill : l.addExpense) : (_bill ? l.editBill : l.editExpense),
      body: (company) {
        // The same tree before and after filling, so typing keeps its place.
        if (editing == null) return form(company);
        final path = sharedBooks(company.id, 'spend/$editing');
        return ApAsync<Json>(
          value: ref.watch(remoteProvider(path)),
          onRetry: () => ref.invalidate(remoteProvider(path)),
          data: (saved) => _fill(saved) ? form(company) : ApMessage(title: l.editOnWebsite, icon: TI.help),
        );
      },
    );
  }
}
