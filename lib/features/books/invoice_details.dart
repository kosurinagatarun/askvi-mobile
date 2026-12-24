import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/date_sheet.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'books_screens.dart' show showCustomerForm;
import 'forms.dart' show PickField, isoDay;
import 'ledger_screens.dart' show showProductForm;
import 'money.dart';
import 'sales_more.dart' show showSupplierForm;

// What the website's invoice editor has beyond amounts, for the app: the saved product of a line, the customer's
// details, and the company's industry / custom invoice fields (invoice level and per line).

/// One invoice field of the company's setup (pack or custom), as the website stores it.
class InvField {
  const InvField({required this.key, required this.label, required this.scope, this.type = 'text', this.options = const [], this.hint});
  final String key;
  final String label;
  final String scope;

  /// text, number, date or list.
  final String type;
  final List<String> options;
  final String? hint;
}

/// The company's invoice fields: the ones turned on, and the pack its business looks like when none is set.
class InvSetup {
  const InvSetup({this.invoice = const [], this.line = const [], this.suggestedPack, this.hasTrn});
  final List<InvField> invoice;
  final List<InvField> line;
  final String? suggestedPack;

  /// Whether the company's own VAT TRN is saved; null when the server did not say.
  final bool? hasTrn;
  bool get hasFields => invoice.isNotEmpty || line.isNotEmpty;
}

InvSetup invSetupOf(Json? data) {
  final setup = data?['setup'];
  final fields = <InvField>[];
  if (setup is Map) {
    for (final raw in (setup['fields'] as List? ?? const [])) {
      if (raw is! Map || raw['enabled'] == false) continue;
      final scope = '${raw['scope']}';
      if (scope != 'invoice' && scope != 'line') continue;
      fields.add(InvField(
        key: '${raw['key']}',
        label: '${raw['label']}',
        scope: scope,
        type: '${raw['type'] ?? 'text'}',
        options: [for (final o in (raw['options'] as List? ?? const [])) '$o'],
        hint: raw['hint'] as String?,
      ));
    }
  }
  final suggested = data?['suggestedPack'];
  return InvSetup(
    invoice: fields.where((f) => f.scope == 'invoice').toList(),
    line: fields.where((f) => f.scope == 'line').toList(),
    hasTrn: data?['hasVatTrn'] as bool?,
    suggestedPack: fields.isEmpty && suggested is Map ? '${suggested['name']}' : null,
  );
}

/// The fields of the setup, plus any value already on the saved invoice whose field was since turned off (shown as plain text, so nothing is lost).
List<InvField> withStray(List<InvField> defs, Iterable<Map> saved, String scope) {
  final keys = defs.map((f) => f.key).toSet();
  return [
    ...defs,
    for (final row in saved)
      if (!keys.contains('${row['k']}') && '${row['v']}'.trim().isNotEmpty) InvField(key: '${row['k']}', label: '${row['l']}', scope: scope),
  ];
}

/// Typed values of a set of fields, by key.
class FieldValues {
  final _controllers = <String, TextEditingController>{};
  TextEditingController of(String key) => _controllers.putIfAbsent(key, TextEditingController.new);
  String value(String key) => _controllers[key]?.text.trim() ?? '';
  void set(String key, String value) => of(key).text = value;
  void load(Iterable<Map> saved) {
    for (final row in saved) {
      set('${row['k']}', '${row['v']}');
    }
  }

  void copyFrom(FieldValues other) => other._controllers.forEach((key, c) => set(key, c.text));

  int filled(Iterable<InvField> defs) => defs.where((f) => value(f.key).isNotEmpty).length;

  /// [{k, l, v}] in the order of the setup; blanks left out.
  List<Json> toJson(Iterable<InvField> defs) => [
    for (final f in defs)
      if (value(f.key).isNotEmpty) {'k': f.key, 'l': f.label, 'v': value(f.key)},
  ];

  /// The first field whose value the books would refuse (a number or a date that is not one), or null.
  InvField? firstBad(Iterable<InvField> defs) {
    for (final f in defs) {
      final v = value(f.key);
      if (v.isEmpty) continue;
      if (f.type == 'number' && !RegExp(r'^-?\d{1,12}(?:[.,]\d{1,4})?$').hasMatch(v)) return f;
      if (f.type == 'date' && !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v)) return f;
      if (v.length > 120) return f;
    }
    return null;
  }

  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
  }
}

/// "Tax Invoice" or "Invoice" at the top of the invoice, with a warning when a tax invoice has no TRN to show.
class InvoiceTitleChoice extends StatelessWidget {
  const InvoiceTitleChoice({super.key, required this.title, required this.hasTrn, required this.onChanged});
  static const tax = 'Tax Invoice', plain = 'Invoice';

  /// What a new invoice starts with: a company known to have no TRN starts with a plain invoice.
  static String usual(bool? hasTrn) => hasTrn == false ? plain : tax;
  final String title;
  final bool? hasTrn;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.invTitleLabel, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AP.t2)),
        Wrap(
          spacing: AP.s2,
          children: [
            for (final (value, name) in [(tax, l.invTitleTax), (plain, l.invTitlePlain)])
              PickChip(name, selected: value == title, onTap: () => onChanged(value)),
          ],
        ),
        if (title == tax && hasTrn == false)
          Semantics(
            liveRegion: true,
            child: Container(
              margin: const EdgeInsets.only(top: AP.s1),
              padding: const EdgeInsets.all(AP.s3),
              decoration: BoxDecoration(color: AP.warnBg, borderRadius: BorderRadius.circular(10)),
              child: Text(l.invTitleNoTrn, style: TextStyle(fontSize: 13, height: 1.45, color: AP.warn)),
            ),
          ),
      ],
    );
  }
}

/// One field as its type says: text, number, date picker or list of choices.
class InvFieldInput extends StatelessWidget {
  const InvFieldInput({super.key, required this.field, required this.controller, this.onChanged});
  final InvField field;
  final TextEditingController controller;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    switch (field.type) {
      case 'list':
        return PickField<String>(
          label: field.label,
          value: controller.text,
          options: {'': l.invFieldNone, for (final o in field.options) o: o},
          onChanged: (v) {
            controller.text = v;
            onChanged?.call();
          },
        );
      case 'date':
        final day = DateTime.tryParse(controller.text);
        return InkWell(
          onTap: () async {
            final now = DateTime.now();
            final picked = await showApDatePicker(context: context, initialDate: day ?? now, firstDate: DateTime(now.year - 5), lastDate: DateTime(now.year + 5));
            if (picked != null) {
              controller.text = isoDay(picked);
              onChanged?.call();
            }
          },
          child: labelAbove(
            InputDecoration(labelText: field.label, suffixIcon: const Icon(TI.calendar, size: 20)),
            (d) => InputDecorator(decoration: d, child: Text(day == null ? l.invFieldDate : dayText(context, controller.text), style: TextStyle(color: day == null ? AP.t3 : null))),
          ),
        );
      default:
        return ApTextField(
          controller: controller,
          maxLength: 120,
          onChanged: (_) => onChanged?.call(),
          keyboardType: field.type == 'number' ? const TextInputType.numberWithOptions(decimal: true, signed: true) : null,
          decoration: InputDecoration(labelText: field.label, hintText: field.hint, counterText: ''),
        );
    }
  }
}

/// A short row that opens and closes what is under it: keeps the form light.
class InvFold extends StatefulWidget {
  const InvFold({super.key, required this.title, this.summary, this.initiallyOpen = false, this.card = true, required this.children});
  final String title;
  final String? summary;
  final bool initiallyOpen;

  /// In its own card (invoice level) or plain, inside a line's card.
  final bool card;
  final List<Widget> children;
  @override
  State<InvFold> createState() => _InvFoldState();
}

class _InvFoldState extends State<InvFold> {
  late bool _open = widget.initiallyOpen;
  @override
  Widget build(BuildContext context) {
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApRow(title: widget.title, subtitle: widget.summary, trailing: Icon(_open ? TI.chevronDown : TI.chevronForward, size: 18, color: AP.t3), onTap: () => setState(() => _open = !_open)),
        if (_open)
          Padding(
            padding: const EdgeInsets.fromLTRB(AP.s4, 0, AP.s4, AP.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, child) in widget.children.indexed) ...[if (i > 0) const SizedBox(height: AP.s3), child],
              ],
            ),
          ),
      ],
    );
    return widget.card ? OutlineCard(child: body) : body;
  }
}

/// "Product or service" on a line: shows the saved item it is linked to, and opens the picker.
class ProductPickField extends ConsumerWidget {
  const ProductPickField({super.key, required this.companyId, required this.name, required this.onPicked, this.onClear});
  final String companyId;

  /// The saved item the line is linked to, or null.
  final String? name;
  final ValueChanged<Json> onPicked;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return InkWell(
      onTap: () async {
        final item = await showProductPicker(context, companyId);
        if (item != null) onPicked(item);
      },
      child: labelAbove(
        InputDecoration(
          labelText: l.invProduct,
          suffixIcon: name != null && onClear != null
              ? IconButton(tooltip: l.invProductClear, icon: const Icon(TI.close, size: 18), onPressed: onClear)
              : const Icon(TI.search, size: 20),
        ),
        (d) => InputDecorator(decoration: d, child: Text(name ?? l.invProductHint, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: name == null ? AP.t3 : null))),
      ),
    );
  }
}

/// The saved products and services (active only) on a full page: search, add a new one, or tap one.
/// With [oneTime] a line can also be written by hand: it comes back without an id.
Future<Json?> showProductPicker(BuildContext context, String companyId, {bool oneTime = false}) => showApForm<Json>(
  context,
  title: context.l10n.invProduct,
  builder: (context) {
    final l = context.l10n;
    return _PickPage(
      path: sharedBooks(companyId, 'items?limit=200'),
      rows: 'items',
      where: (i) => i['status'] != 'archived',
      text: (i) => '${i['name']} ${i['sku']} ${i['description']}',
      hint: l.invProductSearch,
      heading: l.productsAndServices,
      none: l.invProductNone,
      addLabel: l.saleNewProduct,
      onAdd: (context) async {
        Json? added;
        await showProductForm(context, companyId, onSaved: (item) => added = item);
        return added;
      },
      byHand: oneTime ? (typed) => (typed.isEmpty ? l.saleOneTime : l.saleUse(typed), l.saleOneTimeBody, {'name': typed}) : null,
      row: (i, onTap) {
        final name = '${i['name']}', about = '${i['description'] ?? ''}'.trim();
        final price = cleanPrice('${i['sellingPrice'] ?? ''}');
        return ApRow(
          title: name,
          subtitle: about.isEmpty || about == name ? null : about,
          trailing: price == null ? const SizedBox.shrink() : Padding(padding: const EdgeInsetsDirectional.only(start: AP.s2), child: Money(filsOf(price))),
          onTap: onTap,
        );
      },
    );
  },
);

/// A full page to choose one saved record from: the search stays on top, then "Add new", then the list.
class _PickPage extends ConsumerStatefulWidget {
  const _PickPage({required this.path, required this.rows, required this.where, required this.text, required this.hint, required this.heading, required this.none, required this.addLabel, required this.onAdd, required this.row, this.byHand});
  final String path;

  /// The name of the list in the server's answer.
  final String rows;
  final bool Function(Json row) where;
  final String Function(Json row) text;
  final String hint;
  final String heading;
  final String none;
  final String addLabel;

  /// Opens the form for a new record and gives back what was saved, which is then the choice.
  final Future<Json?> Function(BuildContext context) onAdd;
  final Widget Function(Json row, VoidCallback onTap) row;

  /// The choice that is not a saved record: its title, what it means, and what comes back. Null when there is none for this text.
  final (String, String?, Json)? Function(String typed)? byHand;
  @override
  ConsumerState<_PickPage> createState() => _PickPageState();
}

class _PickPageState extends ConsumerState<_PickPage> {
  final _query = TextEditingController();
  Timer? _wait;

  /// What the server is asked to look for, when there are more records than one answer holds.
  String _asked = '';

  @override
  void dispose() {
    _wait?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _typed(String _) {
    setState(() {});
    _wait?.cancel();
    _wait = Timer(const Duration(milliseconds: 350), () {
      if (mounted) setState(() => _asked = _query.text.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = ref.watch(remoteProvider(widget.path));
    final loaded = rowsOf(data.value?[widget.rows]);
    final typed = _query.text.trim();
    final words = typed.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final found = loaded.where(widget.where).where((r) => words.every(widget.text(r).toLowerCase().contains)).toList();
    if (loaded.length >= 200 && _asked.length >= 2 && _asked == typed) {
      final more = rowsOf(ref.watch(remoteProvider('${widget.path}&q=${Uri.encodeQueryComponent(_asked)}')).value?[widget.rows]);
      final have = {for (final r in found) r['id']};
      found.addAll(more.where(widget.where).where((r) => !have.contains(r['id'])));
    }
    void choose(Json row) => Navigator.of(context).pop(row);
    final byHand = widget.byHand?.call(typed);
    return ColoredBox(
      color: AP.formGround,
      child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(pageGutter(context), AP.s3, pageGutter(context), AP.s3),
          child: ApTextField(
            controller: _query,
            onChanged: _typed,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: widget.hint,
              prefixIcon: const Icon(TI.search, size: 20),
              suffixIcon: typed.isEmpty ? null : IconButton(tooltip: l.clear, icon: const Icon(TI.close, size: 18), onPressed: () => setState(_query.clear)),
            ),
          ),
        ),
        Expanded(
          child: ApScroll(
            maxWidth: 640,
            children: [
              ApButton(
                widget.addLabel,
                icon: TI.plus,
                onPressed: () async {
                  final added = await widget.onAdd(context);
                  if (added == null) return;
                  ref.invalidate(remoteProvider(widget.path));
                  if (context.mounted) choose(added);
                },
              ),
              if (byHand case (final title, final about, final row)?) ...[
                const SizedBox(height: AP.s3),
                OutlineCard(child: ApRow(title: title, subtitle: about, trailing: Icon(TI.chevronForward, size: 18, color: AP.t3), onTap: () => choose(row))),
              ],
              ApSectionTitle(widget.heading),
              if (data.isLoading && !data.hasValue)
                const Center(child: Padding(padding: EdgeInsets.all(AP.s4), child: CircularProgressIndicator()))
              else if (data.hasError && !data.hasValue)
                ApMessage(title: describeError(l, data.error!).$1, icon: TI.help, action: l.retry, onAction: () => ref.invalidate(remoteProvider(widget.path)))
              else if (found.isEmpty)
                Text(widget.none, style: TextStyle(color: AP.t2))
              else
                OutlineCard(
                  child: Column(
                    children: [
                      for (final (i, r) in found.indexed) ...[if (i > 0) Divider(height: 1, thickness: 1, color: AP.line), widget.row(r, () => choose(r))],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
      ),
    );
  }
}

/// What picking a saved item puts on a line, as the website's editor does: description, price, VAT (and the item code / unit when the company has those line fields).
class ProductFill {
  const ProductFill(this.productId, this.name, this.description, this.price, this.vat, this.fields);
  final String? productId;
  final String name;
  final String description;
  final String price;
  final String vat;
  final Map<String, String> fields;
}

ProductFill productFill(Json item, [Iterable<InvField> lineFields = const []]) {
  final description = '${item['description'] ?? ''}'.trim();
  final vat = switch ('${item['vatCategory']}') {
    'zero_rated' => 'zero_rated',
    'exempt' || 'out_of_scope' => 'exempt',
    _ => 'standard',
  };
  final fields = <String, String>{};
  for (final f in lineFields) {
    if (f.key == 'item_code' && '${item['sku'] ?? ''}'.isNotEmpty) fields[f.key] = '${item['sku']}';
    if (f.key == 'unit' && f.type == 'list') {
      final unit = '${item['unit'] ?? ''}'.toLowerCase();
      final hit = f.options.where((o) => o.toLowerCase() == unit);
      if (hit.isNotEmpty) fields[f.key] = hit.first;
    }
  }
  return ProductFill(item['id'] as String?, '${item['name']}', description.isEmpty ? '${item['name']}' : description, '${item['sellingPrice'] ?? ''}', vat, fields);
}

/// The saved customers on a full page: search, add a new one, or tap one.
/// With [typed] a name can also be used as written: it comes back without an id.
Future<Json?> showCustomerPicker(BuildContext context, String companyId, {bool typed = false}) => showApForm<Json>(
  context,
  title: context.l10n.addCustomer,
  builder: (context) {
    final l = context.l10n;
    return _PickPage(
      path: customersPath(companyId),
      rows: 'contacts',
      where: (c) => c['status'] != 'archived' && c['roles'] != 'supplier',
      text: (c) => '${c['legalName']} ${c['email']} ${c['phone']} ${c['trn']}',
      hint: typed ? l.saleTypeName : l.invCustomerSearch,
      heading: l.navCustomers,
      none: l.invCustomerNone,
      addLabel: l.saleNewCustomer,
      onAdd: (context) async {
        Json? added;
        await showCustomerForm(context, companyId, onSaved: (contact) => added = contact);
        return added;
      },
      byHand: typed ? (text) => text.isEmpty ? null : (l.saleUse(text), null, {'legalName': text}) : null,
      row: (c, onTap) => ApRow(title: '${c['legalName']}', subtitle: '${c['email'] ?? ''}'.isEmpty ? null : '${c['email']}', trailing: const SizedBox.shrink(), onTap: onTap),
    );
  },
);

/// The saved suppliers on a full page. A name can also be used as written: it comes back without an id.
Future<Json?> showSupplierPicker(BuildContext context, String companyId) => showApForm<Json>(
  context,
  title: context.l10n.salesAddSupplier,
  builder: (context) {
    final l = context.l10n;
    return _PickPage(
      path: sharedBooks(companyId, 'contacts?role=supplier&limit=200'),
      rows: 'contacts',
      where: (c) => c['status'] != 'archived' && c['roles'] != 'customer',
      text: (c) => '${c['legalName']} ${c['email']} ${c['phone']} ${c['trn']}',
      hint: l.saleTypeName,
      heading: l.navSuppliers,
      none: l.salesNoSuppliers,
      addLabel: l.spendNewSupplier,
      onAdd: (context) async {
        Json? added;
        await showSupplierForm(context, companyId, onSaved: (contact) => added = contact);
        return added;
      },
      byHand: (text) => text.length < 2 ? null : (l.saleUse(text), null, {'legalName': text}),
      row: (c, onTap) => ApRow(title: '${c['legalName']}', subtitle: '${c['email'] ?? ''}'.isEmpty ? null : '${c['email']}', trailing: const SizedBox.shrink(), onTap: onTap),
    );
  },
);

/// The saved customers, as the invoice form lists them.
String customersPath(String companyId) => sharedBooks(companyId, 'contacts?role=customer&limit=200');

/// The saved customer's details, read-only under the name: email, TRN, phone, address.
class CustomerSummary extends StatelessWidget {
  const CustomerSummary({super.key, required this.customer});
  final Json customer;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rows = [
      (l.invEmail, '${customer['email'] ?? ''}'),
      ('TRN', '${customer['trn'] ?? ''}'),
      (l.invPhone, '${customer['phone'] ?? ''}'),
      (l.invAddress, '${customer['addressLine'] ?? customer['address'] ?? ''}'),
    ].where((r) => r.$2.trim().isNotEmpty && r.$2 != 'null').toList();
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AP.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 2),
              child: Text.rich(TextSpan(children: [TextSpan(text: '$label  ', style: TextStyle(color: AP.t3)), TextSpan(text: value)]), style: TextStyle(fontSize: 13, color: AP.t2)),
            ),
        ],
      ),
    );
  }
}
