import 'package:flutter/material.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/workspace.dart';
import 'forms.dart' show PickField, SheetForm;
import 'invoice_details.dart';
import 'money.dart';

// Invoices, estimates and sales receipts are filled in the same way, one step at a time (owner, 2026-12-22):
// choose the customer, choose each product from a full page, set its quantity and price, then save.

/// A quantity in thousandths, as the website reads it (up to three decimals), or null.
int? quantityMilli(Object? quantity) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  final text = '${quantity ?? ''}'.trim().split('').map((c) => arabic.contains(c) ? '${arabic.indexOf(c)}' : (c == '٫' ? '.' : c)).join();
  if (!RegExp(r'^(?:0|[1-9]\d{0,6})(?:\.\d{1,3})?$').hasMatch(text)) return null;
  final parts = text.split('.');
  final milli = int.parse(parts[0]) * 1000 + (parts.length > 1 ? int.parse(parts[1].padRight(3, '0')) : 0);
  return milli == 0 || milli > 1000000000 ? null : milli;
}

/// One product or service on an invoice, estimate or sales receipt.
class SaleLine {
  SaleLine({this.id, this.fractions = false});

  /// The line's own id, on an estimate being changed.
  final String? id;

  /// Estimates take 1.5; invoices and receipts only whole quantities, as on the website.
  final bool fractions;
  final description = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final price = TextEditingController();
  String vat = 'standard';

  /// The saved product or service this line is linked to (its name is shown), and this line's industry field values.
  String? productId;
  String? productName;
  bool hadProduct = false;
  final fields = FieldValues();
  List<Map> savedFields = const [];

  /// The quantity as typed ("1.5" and Arabic digits are read), or null.
  num? get typedQuantity {
    final text = cleanPrice(quantity.text);
    return text == null ? null : num.parse(text);
  }

  /// A whole quantity, which is all the books keep on an invoice (the website refuses 1.5 too).
  int? get count {
    final typed = typedQuantity;
    return typed != null && typed == typed.roundToDouble() ? typed.toInt() : null;
  }

  /// Typed with a fraction where only whole numbers are kept: said plainly rather than "incomplete".
  bool get fractional => !fractions && typedQuantity != null && count == null;
  String? get amount => cleanPrice(price.text);
  bool get ready => description.text.trim().isNotEmpty && amount != null && (fractions ? quantityMilli(quantity.text) != null : (count ?? 0) > 0);
  int get net => !ready
      ? 0
      : fractions
      ? (quantityMilli(quantity.text)! * filsOf(amount!) + 500) ~/ 1000
      : count! * filsOf(amount!);

  /// What picking a saved item (or a one-time one) puts on the line.
  void fill(Json item, [Iterable<InvField> defs = const []]) {
    final fill = productFill(item, defs);
    productId = fill.productId;
    productName = fill.productId == null ? null : fill.name;
    description.text = fill.description;
    if (fill.price.isNotEmpty) price.text = fill.price;
    vat = fill.vat;
    fill.fields.forEach(fields.set);
  }

  SaleLine copy() => SaleLine(id: id, fractions: fractions)
    ..description.text = description.text
    ..quantity.text = quantity.text
    ..price.text = price.text
    ..vat = vat
    ..productId = productId
    ..productName = productName
    ..hadProduct = hadProduct
    ..savedFields = savedFields
    ..fields.copyFrom(fields);

  void dispose() {
    description.dispose();
    quantity.dispose();
    price.dispose();
    fields.dispose();
  }
}

/// An amount in the document's own currency.
Widget saleAmount(int minor, String currency, {bool foot = false}) => currency == 'AED'
    ? (foot ? Money(minor, size: 20, weight: FontWeight.w600) : Money(minor, bold: true))
    : Text(money(minor, currency), textDirection: TextDirection.ltr, style: foot ? null : const TextStyle(fontWeight: FontWeight.w700));

String vatName(AppLocalizations l, String vat) => switch (vat) { 'zero_rated' => l.vatZero, 'exempt' => l.vatExempt, _ => l.vatStandard };

/// Gives lines read from the books the name of their saved product, once the products are known.
void nameLines(Iterable<SaleLine> lines, Iterable<Json> items) {
  for (final line in lines) {
    if (line.productId == null || line.productName != null) continue;
    line.productName = items.where((i) => i['id'] == line.productId).map((i) => '${i['name']}').firstOrNull;
  }
}

/// Step one: choose a product from the full page. Step two: its quantity, price and VAT. Then it is on [lines].
/// Returns whether anything was added.
Future<bool> addSaleLine(BuildContext context, List<SaleLine> lines, {required String companyId, String currency = 'AED', List<InvField> defs = const [], bool fractions = false}) async {
  final item = await showProductPicker(context, companyId, oneTime: true);
  if (item == null || !context.mounted) return false;
  final done = await _openItem(context, SaleLine(fractions: fractions)..fill(item, defs), isNew: true, companyId: companyId, currency: currency, defs: defs);
  if (done is! SaleLine) return false;
  lines.add(done);
  return true;
}

/// Opens an item that is already on the document. Nothing changes until Save (or Remove).
Future<bool> editSaleLine(BuildContext context, List<SaleLine> lines, SaleLine line, {required String companyId, String currency = 'AED', List<InvField> defs = const []}) async {
  final done = await _openItem(context, line.copy(), isNew: false, companyId: companyId, currency: currency, defs: defs);
  final at = lines.indexOf(line);
  if (done == null || at < 0) return false;
  done is SaleLine ? lines[at] = done : lines.removeAt(at);
  line.dispose();
  return true;
}

/// The changed line, false when it was removed, null when left as it was.
Future<Object?> _openItem(BuildContext context, SaleLine draft, {required bool isNew, required String companyId, required String currency, required List<InvField> defs}) => showApForm<Object>(
  context,
  title: context.l10n.invProduct,
  builder: (_) => _ItemPage(draft: draft, isNew: isNew, companyId: companyId, currency: currency, defs: defs),
);

class _ItemPage extends StatefulWidget {
  const _ItemPage({required this.draft, required this.isNew, required this.companyId, required this.currency, required this.defs});
  final SaleLine draft;
  final bool isNew;
  final String companyId;
  final String currency;
  final List<InvField> defs;
  @override
  State<_ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<_ItemPage> {
  late final SaleLine _line = widget.draft;
  bool _kept = false;
  String? _error;

  @override
  void dispose() {
    if (!_kept) _line.dispose();
    super.dispose();
  }

  void _done() {
    final l = context.l10n;
    if (_line.fractional) return setState(() => _error = l.salesWholeQuantity);
    if (!_line.ready) return setState(() => _error = l.saleItemNeeds);
    final bad = _line.fields.firstBad(withStray(widget.defs, _line.savedFields, 'line'));
    if (bad != null) return setState(() => _error = l.invFieldBad(bad.label));
    _kept = true;
    Navigator.of(context).pop(_line);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    void changed(String _) => setState(() => _error = null);
    final defs = withStray(widget.defs, _line.savedFields, 'line');
    final filled = _line.fields.filled(defs);
    const number = TextInputType.numberWithOptions(decimal: true);
    final quantity = ApTextField(controller: _line.quantity, onChanged: changed, keyboardType: number, decoration: InputDecoration(labelText: l.lineQuantity));
    final price = ApTextField(controller: _line.price, onChanged: changed, keyboardType: number, decoration: InputDecoration(labelText: '${l.linePrice} (${widget.currency})'));
    return SheetForm(
      card: false,
      foot: FormFoot(
        error: _error,
        total: FootTotal(l.totalWithVat, saleAmount(_line.net + vatOf(_line.net, _line.vat), widget.currency, foot: true)),
        second: widget.isNew ? null : ApButton(l.removeLabel, kind: BtnKind.secondary, onPressed: () => Navigator.of(context).pop(false)),
        main: ApButton(widget.isNew ? l.saleAdd : l.lightSave, icon: widget.isNew ? TI.plus : null, onPressed: _done),
      ),
      children: [
        OutlineCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_line.productId != null) ...[
                ProductPickField(
                  companyId: widget.companyId,
                  name: _line.productName ?? l.invProduct,
                  onPicked: (item) => setState(() {
                    _line.fill(item, widget.defs);
                    _error = null;
                  }),
                  onClear: () => setState(() {
                    _line.productId = null;
                    _line.productName = null;
                  }),
                ),
                const SizedBox(height: AP.s3),
              ],
              ApTextField(controller: _line.description, onChanged: changed, minLines: 1, maxLines: 4, maxLength: 500, decoration: InputDecoration(labelText: l.lineDescription, counterText: '')),
            ],
          ),
        ),
        OutlineCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(flex: 2, child: quantity),
                  const SizedBox(width: AP.s3),
                  Expanded(flex: 3, child: price),
                ],
              ),
              const SizedBox(height: AP.s3),
              PickField<String>(
                label: l.vatLabel,
                value: _line.vat,
                options: {for (final v in const ['standard', 'zero_rated', 'exempt']) v: vatName(l, v)},
                onChanged: (v) => setState(() => _line.vat = v),
              ),
            ],
          ),
        ),
        // The company's own fields for a line (chassis no., unit, charge type...), folded away until wanted.
        if (defs.isNotEmpty)
          OutlineCard(
            child: InvFold(
              card: false,
              title: l.invLineDetails,
              summary: filled == 0 ? null : l.invFilled(filled),
              initiallyOpen: filled > 0,
              children: [for (final f in defs) InvFieldInput(field: f, controller: _line.fields.of(f.key), onChanged: () => setState(() => _error = null))],
            ),
          ),
      ],
    );
  }
}

/// "Add customer +": a whole card to tap, for the next thing the document needs.
class AddCard extends StatelessWidget {
  const AddCard(this.label, {super.key, required this.onTap});
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => OutlineCard(child: _AddRow(label, onTap: onTap));
}

/// The plus of "Add customer" and "Add product": a small orange square (owner, 2026-12-23).
class PlusSquare extends StatelessWidget {
  const PlusSquare({super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: 30,
    height: 30,
    decoration: BoxDecoration(color: AP.amber, borderRadius: BorderRadius.circular(9)),
    child: const Icon(TI.plus, size: 18, color: AP.onAmber),
  );
}

class _AddRow extends StatelessWidget {
  const _AddRow(this.label, {required this.onTap});
  final String label;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: AP.s2),
          child: Row(
            children: [
              Expanded(child: Text(label, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AP.t1))),
              const SizedBox(width: AP.s2),
              const PlusSquare(),
            ],
          ),
        ),
      ),
    ),
  );
}

/// A part of the document that is filled in: its name, what was chosen, and a tap to change it.
class SaleCard extends StatelessWidget {
  const SaleCard({super.key, required this.title, required this.value, this.under = const [], this.more, this.icon = TI.calendar, required this.onTap});
  final IconData icon;
  final String title;
  final String value;
  final List<String> under;
  final Widget? more;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => OutlineCard(
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHead(title, icon: icon, trailing: Icon(TI.chevronForward, size: 18, color: AP.t3)),
          Padding(
            padding: const EdgeInsets.fromLTRB(AP.s4, 12, AP.s4, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                for (final line in under) Padding(padding: const EdgeInsets.only(top: 3), child: Text(line, style: TextStyle(fontSize: 13, color: AP.t2))),
                ?more,
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class _CardHead extends StatelessWidget {
  const _CardHead(this.title, {required this.icon, this.trailing});
  final IconData icon;
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: 11),
    decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AP.line))),
    child: Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(color: AP.tint, borderRadius: BorderRadius.circular(9)),
          child: Icon(icon, size: 17, color: AP.link),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: AP.t3))),
        ?trailing,
      ],
    ),
  );
}

/// The customer of the document: "Add customer +" until one is chosen, then the name and details.
class CustomerCard extends StatelessWidget {
  const CustomerCard({super.key, required this.name, this.record, this.supplier = false, required this.onTap});

  /// The same card for the supplier of a bill or expense.
  final bool supplier;
  final String name;
  final Json? record;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (name.trim().isEmpty) return AddCard(supplier ? l.salesAddSupplier : l.addCustomer, onTap: onTap);
    return SaleCard(icon: TI.customers, title: supplier ? l.supplierName : l.saleCustomer, value: name, more: record == null ? null : CustomerSummary(customer: record!), onTap: onTap);
  }
}

/// What is on the document: one tidy row for each item, "Add another", and the amounts under them.
class ItemsCard extends StatelessWidget {
  const ItemsCard({super.key, required this.lines, required this.currency, required this.onAdd, required this.onOpen, this.totals = const []});
  final List<SaleLine> lines;
  final String currency;
  final VoidCallback? onAdd;
  final ValueChanged<SaleLine> onOpen;
  final List<(String, Widget)> totals;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return RowsCard(
      title: l.saleItemsCount(lines.length),
      addFirst: l.addProduct,
      addMore: l.saleAnother,
      onAdd: onAdd,
      totals: totals,
      rows: [for (final line in lines) _row(l, line)],
    );
  }

  Widget _row(AppLocalizations l, SaleLine line) {
    final description = line.description.text.trim();
    final title = line.productName ?? description;
    return itemRow(
      key: ObjectKey(line),
      title: title.isEmpty ? l.invProduct : title,
      under: [
        if (description.isNotEmpty && description != title) description,
        line.ready ? '${line.quantity.text.trim()} × ${money(filsOf(line.amount!), currency)}, ${vatName(l, line.vat)}' : l.saleItemNeeds,
      ],
      amount: line.ready ? saleAmount(line.net, currency) : null,
      onTap: () => onOpen(line),
    );
  }
}

/// One item: its name, the working under it, its amount, and a tap to change it.
Widget itemRow({Key? key, required String title, required List<String> under, Widget? amount, required VoidCallback onTap}) => ApRow(
  key: key,
  title: title,
  subtitle: under.join('\n'),
  trailing: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (amount != null) Flexible(child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: amount)),
      const SizedBox(width: 6),
      Icon(TI.chevronForward, size: 18, color: AP.t3),
    ],
  ),
  onTap: onTap,
);

/// The items of any document: "Add ... +" until there is one, then the rows, "Add another", and the amounts under them.
class RowsCard extends StatelessWidget {
  const RowsCard({super.key, required this.title, required this.addFirst, required this.addMore, required this.rows, required this.onAdd, this.totals = const []});
  final String title;
  final String addFirst;
  final String addMore;
  final List<Widget> rows;
  final VoidCallback? onAdd;
  final List<(String, Widget)> totals;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return AddCard(addFirst, onTap: onAdd);
    final divider = Divider(height: 1, thickness: 1, color: AP.line);
    return OutlineCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CardHead(title, icon: TI.invoices),
          for (final row in rows) ...[row, divider],
          _AddRow(addMore, onTap: onAdd),
          if (totals.isNotEmpty) ...[
            divider,
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: 10),
              child: Column(
                children: [
                  for (final (label, value) in totals)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      // The amount drops to its own line when both cannot fit.
                      child: SizedBox(
                        width: double.infinity,
                        child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: AP.s2, children: [Text(label, style: TextStyle(color: AP.t2)), value]),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A small page for the dates and terms of a document. [fields] change values the caller holds;
/// they count only when this returns true (Save).
Future<bool> showSaleDetails(BuildContext context, {required String title, required List<Widget> Function(BuildContext context, StateSetter set) fields}) async =>
    await showApForm<bool>(
      context,
      title: title,
      builder: (_) => StatefulBuilder(
        builder: (context, set) => SheetForm(
          foot: FormFoot(main: ApButton(context.l10n.lightSave, onPressed: () => Navigator.of(context).pop(true))),
          children: fields(context, set),
        ),
      ),
    ) ==
    true;
