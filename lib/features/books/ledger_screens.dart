import '../../core/api_client.dart' show ApiException;
import 'open_period.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/states.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/search_list.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'books_screens.dart';
import 'forms.dart';
import 'money.dart';

class ProductsScreen extends ConsumerWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return BooksPage(
      title: l.navProducts,
      path: (id) => sharedBooks(id, 'items?limit=200'),
      build_: (context, data, companyId) {
        final items = rowsOf(data['items']).where((i) => i['status'] != 'archived').toList();
        return [
          ApButton(
            l.addProduct,
            icon: TI.plus,
            onPressed: () async {
              final added = await showApForm<bool>(context, title: l.addProduct, builder: (_) => _NewProduct(companyId));
              if (added == true) ref.invalidate(remoteProvider);
            },
          ),
          const SizedBox(height: AP.s4),
          if (items.isEmpty)
            ApMessage(title: l.noProducts, icon: TI.overview)
          else
            SearchList(
              rows: items,
              capped: rowsOf(data['items']).length >= 200,
              text: (i) => '${i['name']} ${i['sku'] ?? ''} ${i['description'] ?? ''} ${i['sellingPrice']}',
              filters: [(l.productService, (i) => i['type'] == 'Service'), (l.productGoods, (i) => i['type'] != 'Service')],
              builder: (shown) => Column(children: [
              for (final item in shown)
                ApRecord(
                  title: '${item['name']}',
                  fields: [
                    (l.recPrice, Money(filsOf(cleanPrice('${item['sellingPrice']}') ?? '0'), bold: true)),
                    (l.recType, Text(item['type'] == 'Service' ? l.productService : l.productGoods)),
                    if ('${item['sku'] ?? ''}'.isNotEmpty) (l.productCode, Text('${item['sku']}')),
                  ],
                  onTap: () async {
                    final changed = await showApForm<bool>(context, title: l.editProduct, builder: (_) => _NewProduct(companyId, existing: item));
                    if (changed == true) ref.invalidate(remoteProvider);
                  },
                ),
            ]),
            ),
        ];
      },
    );
  }
}

/// The add / edit product form as a pop-up, for the screens that pick a product (invoice, estimate, sales receipt lines).
Future<bool?> showProductForm(BuildContext context, String companyId, {Json? existing, ValueChanged<Json>? onSaved}) =>
    showApForm<bool>(context, title: existing == null ? context.l10n.addProduct : context.l10n.editProduct, builder: (_) => _NewProduct(companyId, existing: existing, onSaved: onSaved));

class _NewProduct extends ConsumerStatefulWidget {
  const _NewProduct(this.companyId, {this.existing, this.onSaved});

  /// The product as saved, with the id the server gave it.
  final ValueChanged<Json>? onSaved;
  final String companyId;
  final Json? existing;
  @override
  ConsumerState<_NewProduct> createState() => _NewProductState();
}

class _NewProductState extends ConsumerState<_NewProduct> {
  final _name = TextEditingController();
  final _sku = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  String _type = 'Service';
  String _vat = 'standard';
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final old = widget.existing;
    if (old == null) return;
    _name.text = '${old['name']}';
    _sku.text = '${old['sku']}';
    _description.text = '${old['description']}';
    _price.text = '${old['sellingPrice']}';
    _type = '${old['type']}';
    _vat = '${old['vatCategory']}';
  }

  Future<void> _remove() async {
    final id = widget.existing!['id'];
    final gone = await removeRecord(
      context,
      name: '${widget.existing!['name']}',
      remove: () => ref.read(workspaceProvider).post(sharedBooks(widget.companyId, 'items/$id/archive'), const {}),
    );
    if (gone && mounted) Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    for (final field in [_name, _sku, _description, _price]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final price = cleanPrice(_price.text);
    var sku = cleanCode(_sku.text);
    // Only a name and a price are needed, as on the website: the code and description fill themselves in.
    if (_name.text.trim().length < 2 || price == null) {
      return setState(() => _error = context.l10n.productIncomplete);
    }
    if (sku.length < 2) sku = _suggestCode(_type, _name.text);
    final description = _description.text.trim().isEmpty ? _name.text.trim() : _description.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    // What this form does not show is sent back as it was.
    final old = widget.existing;
    final body = {
      'apiVersion': 'v1',
      'item': {
        'name': _name.text.trim(),
        'sku': sku,
        'description': description,
        'type': _type,
        'sellingPrice': price,
        'purchaseCost': '${old?['purchaseCost'] ?? '0'}',
        'revenueAccount': '${old?['revenueAccount'] ?? '4000 Revenue'}',
        'expenseAccount': '${old?['expenseAccount'] ?? '5000 Direct costs'}',
        'vatCategory': _vat,
        'unit': '${old?['unit'] ?? 'Each'}',
      },
    };
    Json saved;
    try {
      final workspace = ref.read(workspaceProvider);
      saved = await (old == null
          ? workspace.post(sharedBooks(widget.companyId, 'items'), body)
          : workspace.patch(sharedBooks(widget.companyId, 'items/${old['id']}'), body));
    } catch (e) {
      if (!mounted) return;
      final said = e is ApiException && (e.code?.contains(' ') ?? false) ? e.code! : describeError(context.l10n, e).$1;
      return setState(() {
        _busy = false;
        _error = said;
      });
    }
    if (!mounted) return;
    final record = saved['item'];
    widget.onSaved?.call({...body['item']! as Json, 'id': record is Map ? record['id'] : null});
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SheetForm(
      children: [
        ApTextField(controller: _name, decoration: InputDecoration(labelText: l.productName)),
        ApTextField(
          controller: _price,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: '${l.linePrice} (AED)'),
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => _save(),
        ),
        ApTextField(controller: _sku, textCapitalization: TextCapitalization.characters, decoration: InputDecoration(labelText: '${l.productCode} (${l.optionalLabel})')),
        ApTextField(controller: _description, decoration: InputDecoration(labelText: '${l.lineDescription} (${l.optionalLabel})')),
        PickField<String>(
          label: l.productType,
          value: _type,
          options: {'Service': l.productService, 'Product': l.productGoods},
          onChanged: (v) => setState(() => _type = v),
        ),
        PickField<String>(
          label: l.vatLabel,
          value: _vat,
          options: {'standard': l.vatStandard, 'zero_rated': l.vatZero, 'exempt': l.vatExempt, 'out_of_scope': l.vatOutOfScope},
          onChanged: (v) => setState(() => _vat = v),
        ),
      ],
      foot: FormFoot(main: ApButton(widget.existing == null ? l.save : l.saveChanges, loading: _busy, onPressed: _save),
        second: widget.existing == null ? null : ApButton(l.removeLabel, kind: BtnKind.secondary, onPressed: _busy ? null : _remove), error: _error),
    );
  }
}

/// A typed code as the books keep it (capitals, numbers, hyphens), so "est new" is saved as EST-NEW, not refused.
String cleanCode(String typed) {
  final code = typed.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  return (code.length <= 24 ? code : code.substring(0, 24)).replaceAll(RegExp(r'-+$'), '');
}

/// A code for a new product when none is typed, like the website's "Suggest a code", e.g. SRV-LOGO-DE-482.
String _suggestCode(String type, String name) {
  final slug = name.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
  final short = slug.isEmpty ? 'ITEM' : slug.substring(0, slug.length < 8 ? slug.length : 8).replaceAll(RegExp(r'-+$'), '');
  final tail = (DateTime.now().millisecondsSinceEpoch % 1000).toString().padLeft(3, '0');
  return '${type == 'Service' ? 'SRV' : 'PRD'}-${short.isEmpty ? 'ITEM' : short}-$tail';
}

/// Journal money arrives as text, so that large amounts stay exact.
int _fils(Object? value) => int.tryParse('$value') ?? 0;

class JournalsScreen extends ConsumerWidget {
  const JournalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return BooksPage(
      title: l.navJournals,
      path: (id) => sharedBooks(id, 'journals'),
      build_: (context, data, companyId) {
        final journals = rowsOf(data['journals']).reversed.take(100).toList();
        return [
          ApButton(
            l.newJournal,
            icon: TI.plus,
            onPressed: () async {
              final added = await showApForm<bool>(context, title: l.newJournal, builder: (_) => _NewJournal(companyId));
              if (added == true) ref.invalidate(remoteProvider);
            },
          ),
          const SizedBox(height: AP.s4),
          if (journals.isEmpty)
            ApMessage(title: l.noEntries, icon: TI.history)
          else
            SearchList(
              rows: journals,
              capped: rowsOf(data['journals']).length > 100,
              text: (j) => '${j['partyName']} ${j['documentRef']} ${j['memo'] ?? ''} ${dayText(context, j['entryDate'])} ${amountWords(rowsOf(j['lines']).fold<int>(0, (sum, line) => sum + _fils(line['debitMinor'])))}',
              builder: (shown) => Column(children: [
              for (final j in shown)
                ApRecord(
                  title: '${j['partyName']}'.isEmpty ? '${j['documentRef']}' : '${j['partyName']}',
                  fields: [
                    (l.recDate, Text(dayText(context, j['entryDate']))),
                    // A document's id says nothing to a person.
                    if ('${j['documentRef']}'.length < 30) (l.recNumber, Text('${j['documentRef']}')),
                    (l.recSource, Text(switch (j['sourceKind']) {
                      'invoice' => l.navInvoices,
                      'credit_note' => l.creditNote,
                      'bill' => l.navBills,
                      'expense' => l.navExpenses,
                      'payment' => l.paymentLabel,
                      'reversal' => l.reversalLabel,
                      _ => l.navJournals,
                    })),
                    (l.amountLabel, Money(rowsOf(j['lines']).fold<int>(0, (sum, line) => sum + _fils(line['debitMinor'])), bold: true)),
                  ],
                ),
            ]),
            ),
        ];
      },
    );
  }
}

class _Entry {
  String? account;
  bool debit = true;
  final amount = TextEditingController();
  int get fils => filsOf(cleanPrice(amount.text) ?? '0');
}

class _NewJournal extends ConsumerStatefulWidget {
  const _NewJournal(this.companyId);
  final String companyId;
  @override
  ConsumerState<_NewJournal> createState() => _NewJournalState();
}

class _NewJournalState extends ConsumerState<_NewJournal> {
  final _memo = TextEditingController();
  final _entries = [_Entry(), _Entry()..debit = false];
  final _once = OnceKey();
  DateTime _date = DateTime.now();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _memo.dispose();
    for (final e in _entries) {
      e.amount.dispose();
    }
    super.dispose();
  }

  int _total(bool debit) => _entries.where((e) => e.debit == debit).fold(0, (sum, e) => sum + e.fils);

  Future<void> _post() async {
    if (_busy) return;
    final l = context.l10n;
    if (_memo.text.trim().isEmpty || _entries.any((e) => e.account == null || e.fils <= 0)) {
      return setState(() => _error = l.journalIncomplete);
    }
    if (_total(true) != _total(false)) return setState(() => _error = l.journalUnbalanced);
    if (!await confirmFirst(context, title: l.postJournalTitle, body: l.postJournalBody(money(_total(true))), action: l.postJournal, icon: TI.books)) {
      return;
    }
    if (!mounted) return;
    final body = <String, dynamic>{
      'op': 'post_manual',
      'confirmed': true,
      'entryDate': isoDay(_date),
      'memo': _memo.text.trim(),
      'lines': [
        for (final e in _entries)
          {'accountCode': e.account, 'debitMinor': '${e.debit ? e.fils : 0}', 'creditMinor': '${e.debit ? 0 : e.fils}'},
      ],
    };
    setState(() {
      _busy = true;
      _error = null;
    });
    final done = await attempt(context, () async {
      final workspace = ref.read(workspaceProvider);
      final period = await openPeriodOrAsk(context, workspace, widget.companyId);
      await workspace.post(sharedBooks(widget.companyId, 'journals'), {...body, 'periodId': period, 'idempotencyKey': _once.of(body)});
    });
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final chart = ref.watch(remoteProvider(sharedBooks(widget.companyId, 'accounts'))).value;
    final accounts = {
      for (final a in rowsOf(chart?['accounts']))
        if (a['active'] != false) '${a['code']}': '${a['code']} ${a['name']}',
    };
    return SheetForm(
      children: [
        ApTextField(controller: _memo, maxLength: 120, decoration: InputDecoration(labelText: l.journalMemo)),
        DateField(label: l.dateLabel, value: _date, onChanged: (d) => setState(() => _date = d)),
        for (final e in _entries) ...[
          PickField<String>(label: l.accountLabel, value: e.account, options: accounts, onChanged: (c) => setState(() => e.account = c)),
          Row(
            children: [
              Expanded(
                child: ApTextField(
                  controller: e.amount,
                  onChanged: (_) => setState(() => _error = null),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: '${l.amountLabel} (AED)'),
                ),
              ),
              const SizedBox(width: AP.s2),
              SizedBox(
                width: 130,
                child: PickField<bool>(
                  label: l.sideLabel,
                  value: e.debit,
                  options: {true: l.debitLabel, false: l.creditLabel},
                  onChanged: (debit) => setState(() => e.debit = debit),
                ),
              ),
            ],
          ),
          const Divider(height: 1),
        ],
        ApButton(l.addLine, kind: BtnKind.ghost, icon: TI.plus, onPressed: () => setState(() => _entries.add(_Entry()))),
        Text('${l.debitLabel} ${money(_total(true))} · ${l.creditLabel} ${money(_total(false))}'),
      ],
      foot: FormFoot(main: ApButton(l.postJournal, loading: _busy, onPressed: _post), error: _error),
    );
  }
}
