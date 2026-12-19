import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/date_sheet.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'forms.dart' show PickField, SheetForm, isoDay;
import 'ledger_screens.dart' show showProductForm;
import 'money.dart';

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
  const InvSetup({this.invoice = const [], this.line = const [], this.suggestedPack});
  final List<InvField> invoice;
  final List<InvField> line;
  final String? suggestedPack;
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
    return widget.card ? ApCard(child: body) : body;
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

/// The saved products and services (active only), to pick one for a line.
Future<Json?> showProductPicker(BuildContext context, String companyId) => showApSheet<Json>(context, title: context.l10n.invProduct, builder: (_) => _ProductList(companyId));

class _ProductList extends ConsumerStatefulWidget {
  const _ProductList(this.companyId);
  final String companyId;
  @override
  ConsumerState<_ProductList> createState() => _ProductListState();
}

class _ProductListState extends ConsumerState<_ProductList> {
  final _query = TextEditingController();
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = ref.watch(remoteProvider(sharedBooks(widget.companyId, 'items?limit=200')));
    final typed = _query.text.trim().toLowerCase();
    final items = rowsOf(data.value?['items']).where((i) => i['status'] != 'archived').where((i) => typed.isEmpty || '${i['name']} ${i['sku']} ${i['description']}'.toLowerCase().contains(typed)).take(50).toList();
    return SheetForm(
      children: [
        ApTextField(controller: _query, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: l.invProductSearch, prefixIcon: const Icon(TI.search, size: 20))),
        if (data.isLoading && !data.hasValue)
          const Center(child: Padding(padding: EdgeInsets.all(AP.s4), child: CircularProgressIndicator()))
        else if (items.isEmpty)
          Text(l.invProductNone, style: const TextStyle(color: AP.t2))
        else
          ApCard(
            child: Column(
              children: [
                for (final item in items)
                  ApRow(
                    title: '${item['name']}',
                    subtitle: [if ('${item['sku'] ?? ''}'.isNotEmpty) '${item['sku']}', if (item['sellingPrice'] != null) 'AED ${item['sellingPrice']}'].join(' · '),
                    onTap: () => Navigator.of(context).pop(item),
                  ),
              ],
            ),
          ),
        ApButton(
          l.invProductAdd,
          icon: TI.plus,
          kind: BtnKind.ghost,
          onPressed: () async {
            String? code;
            final added = await showProductForm(context, widget.companyId, onSaved: (sku) => code = sku);
            if (added != true || !mounted) return;
            final list = remoteProvider(sharedBooks(widget.companyId, 'items?limit=200'));
            ref.invalidate(list);
            // Put the new one straight on the line, without hunting for it in the list.
            try {
              final fresh = await ref.read(list.future);
              final item = rowsOf(fresh['items']).where((i) => i['sku'] == code).firstOrNull;
              if (item != null && context.mounted) Navigator.of(context).pop(item);
            } catch (_) {
              // The list shows its own error.
            }
          },
        ),
      ],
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

/// A saved customer picked from the list.
Future<Json?> showCustomerPicker(BuildContext context, String companyId) => showApSheet<Json>(context, title: context.l10n.invCustomerPick, builder: (_) => _CustomerList(companyId));

class _CustomerList extends ConsumerStatefulWidget {
  const _CustomerList(this.companyId);
  final String companyId;
  @override
  ConsumerState<_CustomerList> createState() => _CustomerListState();
}

class _CustomerListState extends ConsumerState<_CustomerList> {
  final _query = TextEditingController();
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = ref.watch(remoteProvider(customersPath(widget.companyId)));
    final typed = _query.text.trim().toLowerCase();
    final rows = rowsOf(data.value?['contacts']).where((c) => c['status'] != 'archived' && c['roles'] != 'supplier').where((c) => typed.isEmpty || '${c['legalName']} ${c['email']} ${c['phone']} ${c['trn']}'.toLowerCase().contains(typed)).take(50).toList();
    return SheetForm(
      children: [
        ApTextField(controller: _query, onChanged: (_) => setState(() {}), decoration: InputDecoration(labelText: l.invCustomerSearch, prefixIcon: const Icon(TI.search, size: 20))),
        if (data.isLoading && !data.hasValue)
          const Center(child: Padding(padding: EdgeInsets.all(AP.s4), child: CircularProgressIndicator()))
        else if (rows.isEmpty)
          Text(l.invCustomerNone, style: const TextStyle(color: AP.t2))
        else
          ApCard(
            child: Column(
              children: [
                for (final c in rows)
                  ApRow(title: '${c['legalName']}', subtitle: [if ('${c['email'] ?? ''}'.isNotEmpty) '${c['email']}', if ('${c['trn'] ?? ''}'.isNotEmpty) 'TRN ${c['trn']}'].join(' · '), onTap: () => Navigator.of(context).pop(c)),
              ],
            ),
          ),
      ],
    );
  }
}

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
              child: Text.rich(TextSpan(children: [TextSpan(text: '$label  ', style: const TextStyle(color: AP.t3)), TextSpan(text: value)]), style: const TextStyle(fontSize: 13, color: AP.t2)),
            ),
        ],
      ),
    );
  }
}
