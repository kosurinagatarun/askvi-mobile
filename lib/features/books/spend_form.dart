import 'package:flutter/material.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import 'forms.dart' show PickField, SheetForm;
import 'money.dart';
import 'sale_form.dart';
import 'spend_screens.dart' show expenseCategories, spendLineAmounts;

// Bills and expenses are filled in like an invoice, one step at a time (owner, 2026-12-23):
// choose the supplier, choose what each item was for, set its amount and VAT, then save.

/// One line of a bill or expense, as the website's editor has them.
class SpendLine {
  SpendLine();
  final description = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final price = TextEditingController();
  String category = 'Other';
  String vat = 'standard';
  bool inclusive = true;

  /// Whole quantities only: the books refuse 1.5 on a bill, as the website does.
  int? get count {
    final typed = cleanPrice(quantity.text);
    final n = typed == null ? null : num.parse(typed);
    return n != null && n == n.roundToDouble() && n >= 1 && n <= 1000000 ? n.toInt() : null;
  }

  String? get amount => cleanPrice(price.text);

  /// Priced, but with a quantity the books do not take.
  bool get badQuantity => amount != null && count == null;
  bool get ready => description.text.trim().isNotEmpty && count != null && amount != null && filsOf(amount!) > 0;
  (int, int) amounts(int rate) => ready ? spendLineAmounts(count!, filsOf(amount!), vat, inclusive, rate) : (0, 0);

  SpendLine copy() => SpendLine()
    ..description.text = description.text
    ..quantity.text = quantity.text
    ..price.text = price.text
    ..category = category
    ..vat = vat
    ..inclusive = inclusive;

  void dispose() {
    description.dispose();
    quantity.dispose();
    price.dispose();
  }
}

String spendVatName(AppLocalizations l, String vat) => vat == 'out_of_scope' ? l.vatOutOfScope : vatName(l, vat);

/// The description an item starts with: what it was for, unless that says nothing.
String _startWords(String category) => category == 'Other' ? '' : category;

/// Step one: what it was for. Step two: the amount and VAT. Then it is on [lines].
Future<bool> addSpendLine(BuildContext context, List<SpendLine> lines, {required int rate}) async {
  final category = await showApForm<String>(context, title: context.l10n.spendFor, builder: (_) => const _CategoryPage());
  if (category == null || !context.mounted) return false;
  final draft = SpendLine()
    ..category = category
    ..description.text = _startWords(category);
  final done = await _openItem(context, draft, isNew: true, rate: rate);
  if (done is! SpendLine) return false;
  lines.add(done);
  return true;
}

/// Opens an item that is already there. Nothing changes until Save (or Remove).
Future<bool> editSpendLine(BuildContext context, List<SpendLine> lines, SpendLine line, {required int rate}) async {
  final done = await _openItem(context, line.copy(), isNew: false, rate: rate);
  final at = lines.indexOf(line);
  if (done == null || at < 0) return false;
  done is SpendLine ? lines[at] = done : lines.removeAt(at);
  line.dispose();
  return true;
}

/// The changed line, false when it was removed, null when left as it was.
Future<Object?> _openItem(BuildContext context, SpendLine draft, {required bool isNew, required int rate}) =>
    showApForm<Object>(context, title: context.l10n.spendItem, builder: (_) => _SpendItemPage(draft: draft, isNew: isNew, rate: rate));

class _CategoryPage extends StatelessWidget {
  const _CategoryPage();
  @override
  Widget build(BuildContext context) => SheetForm(
    card: false,
    children: [
      OutlineCard(
        child: Column(
          children: [
            for (final (i, c) in expenseCategories.indexed) ...[
              if (i > 0) Divider(height: 1, thickness: 1, color: AP.line),
              ApRow(title: c, trailing: Icon(TI.chevronForward, size: 18, color: AP.t3), onTap: () => Navigator.of(context).pop(c)),
            ],
          ],
        ),
      ),
    ],
  );
}

class _SpendItemPage extends StatefulWidget {
  const _SpendItemPage({required this.draft, required this.isNew, required this.rate});
  final SpendLine draft;
  final bool isNew;
  final int rate;
  @override
  State<_SpendItemPage> createState() => _SpendItemPageState();
}

class _SpendItemPageState extends State<_SpendItemPage> {
  late final SpendLine _line = widget.draft;
  bool _kept = false;
  String? _error;

  @override
  void dispose() {
    if (!_kept) _line.dispose();
    super.dispose();
  }

  void _done() {
    final l = context.l10n;
    if (_line.badQuantity) return setState(() => _error = l.spendWholeQuantity);
    if (!_line.ready) return setState(() => _error = l.saleItemNeeds);
    _kept = true;
    Navigator.of(context).pop(_line);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    void changed(String _) => setState(() => _error = null);
    final (net, tax) = _line.amounts(widget.rate);
    return SheetForm(
      card: false,
      foot: FormFoot(
        error: _error,
        total: FootTotal(l.totalWithVat, saleAmount(net + tax, 'AED', foot: true)),
        second: widget.isNew ? null : ApButton(l.removeLabel, kind: BtnKind.secondary, onPressed: () => Navigator.of(context).pop(false)),
        main: ApButton(widget.isNew ? l.saleAdd : l.lightSave, icon: widget.isNew ? TI.plus : null, onPressed: _done),
      ),
      children: [
        OutlineCard(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PickField<String>(
                label: l.categoryLabel,
                value: _line.category,
                options: {for (final c in expenseCategories) c: c},
                onChanged: (c) => setState(() {
                  // Words nobody changed follow the category.
                  if (_line.description.text.trim() == _startWords(_line.category)) _line.description.text = _startWords(c);
                  _line.category = c;
                }),
              ),
              const SizedBox(height: AP.s3),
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
                  Expanded(
                    flex: 2,
                    child: ApTextField(controller: _line.quantity, onChanged: changed, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l.lineQuantity)),
                  ),
                  const SizedBox(width: AP.s3),
                  Expanded(
                    flex: 3,
                    child: ApTextField(
                      controller: _line.price,
                      onChanged: changed,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(labelText: '${l.linePrice} (AED)'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AP.s3),
              PickField<String>(
                label: l.vatLabel,
                value: _line.vat,
                options: {for (final v in const ['standard', 'zero_rated', 'exempt', 'out_of_scope']) v: spendVatName(l, v)},
                onChanged: (v) => setState(() => _line.vat = v),
              ),
              if (_line.vat == 'standard')
                SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.amountIncludesVat), value: _line.inclusive, onChanged: (v) => setState(() => _line.inclusive = v)),
            ],
          ),
        ),
      ],
    );
  }
}

/// The items of a bill or expense, one tidy row each. A row shows what was paid, VAT included.
class SpendItemsCard extends StatelessWidget {
  const SpendItemsCard({super.key, required this.lines, required this.rate, required this.onAdd, required this.onOpen, required this.totals});
  final List<SpendLine> lines;
  final int rate;
  final VoidCallback? onAdd;
  final ValueChanged<SpendLine> onOpen;
  final List<(String, Widget)> totals;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return RowsCard(
      title: l.spendItemsCount(lines.length),
      addFirst: l.spendAddItem,
      addMore: l.spendAnother,
      onAdd: onAdd,
      totals: totals,
      rows: [
        for (final line in lines)
          () {
            final words = line.description.text.trim();
            final (net, tax) = line.amounts(rate);
            final vat = line.vat != 'standard' ? spendVatName(l, line.vat) : (line.inclusive ? l.spendVatIn : l.spendVatAdded);
            return itemRow(
              key: ObjectKey(line),
              title: words.isEmpty ? line.category : words,
              under: [if (words.isNotEmpty && words != line.category) line.category, line.ready ? '${line.count} × ${money(filsOf(line.amount!))}, $vat' : l.saleItemNeeds],
              amount: line.ready ? saleAmount(net + tax, 'AED') : null,
              onTap: () => onOpen(line),
            );
          }(),
      ],
    );
  }
}
