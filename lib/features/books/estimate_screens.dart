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
import '../vi/vi_chat.dart' show newViId;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'books_screens.dart';
import 'forms.dart';
import 'invoice_details.dart';
import 'money.dart';
import 'sale_form.dart';
import '../company/companies.dart';
import 'sales_actions.dart' show PdfActions, showEmailSheet;

/// The website's invoice discount (invoice-discount.ts), spread over the lines in fils. Null when it is not valid.
Map<int, int>? _spreadDiscount(List<(int base, int milli)> lines, Map discount) {
  final total = lines.fold<int>(0, (sum, line) => sum + line.$1);
  final value = '${discount['value'] ?? ''}'.trim().isEmpty ? '0' : '${discount['value']}'.trim();
  int requested;
  if (discount['type'] == 'percent') {
    if (!RegExp(r'^(?:100(?:\.0{1,2})?|\d{1,2}(?:\.\d{1,2})?)$').hasMatch(value)) return null;
    final parts = value.split('.');
    final hundredths = int.parse(parts[0]) * 100 + (parts.length > 1 ? int.parse(parts[1].padRight(2, '0')) : 0);
    requested = (total * hundredths + 5000) ~/ 10000;
  } else if (discount['type'] == 'amount') {
    final price = cleanPrice(value);
    if (price == null) return null;
    requested = filsOf(price);
  } else {
    return null;
  }
  if (requested > total) return null;
  final shares = <int, int>{};
  if (requested > 0 && total > 0) {
    for (var i = 0; i < lines.length; i++) {
      final (base, milli) = lines[i];
      var share = requested * base ~/ total;
      if (milli % 1000 == 0) {
        final quantity = milli ~/ 1000;
        share = share ~/ quantity * quantity;
      }
      shares[i] = share > base ? base : share;
    }
  }
  return shares;
}

/// What an estimate comes to, VAT included, the discount taken off as the website does.
/// Null when it has no priced line or its discount is not valid.
int? estimateTotal(Json estimate) {
  final rate = (estimate['standardRateBasisPoints'] as num?)?.toInt() ?? 500;
  final priced = <(Json, int, int)>[];
  for (final line in rowsOf(estimate['lines'])) {
    final milli = quantityMilli(line['quantity']);
    final price = cleanPrice('${line['unitPrice']}');
    if ('${line['description'] ?? ''}'.trim().isEmpty || milli == null || price == null) continue;
    priced.add((line, milli, (milli * filsOf(price) + 500) ~/ 1000));
  }
  if (priced.isEmpty) return null;
  final discount = estimate['discount'];
  final spread = discount is Map ? _spreadDiscount([for (final p in priced) (p.$3, p.$2)], discount) : const <int, int>{};
  if (discount != null && spread == null) return null;
  var total = 0;
  for (var i = 0; i < priced.length; i++) {
    final (line, _, base) = priced[i];
    final own = cleanPrice('${line['discount'] ?? '0'}');
    final off = discount is Map ? (spread![i] ?? 0) : (own == null ? 0 : filsOf(own));
    if (off > base) return null;
    final net = base - off;
    total += net + (line['vatTreatment'] == 'standard' ? (net * rate + 5000) ~/ 10000 : 0);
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

/// The website's payment terms on an estimate, and the days each gives.
const _terms = {'Due on receipt': 0, 'Net 7 days': 7, 'Net 14 days': 14, 'Net 30 days': 30};

/// A new estimate from the + of Books: the list is read first, for the next number and the customers.
Future<void> showNewEstimate(BuildContext context, WidgetRef ref, String companyId) async {
  Json? data, contacts;
  final ready = await attempt(context, () async {
    data = await ref.read(workspaceProvider).get(sharedBooks(companyId, 'estimates'));
    contacts = await ref.read(workspaceProvider).get(sharedBooks(companyId, 'contacts?role=customer&limit=200'));
  });
  if (!ready || !context.mounted) return;
  final people = rowsOf(contacts?['contacts']);
  final names = {for (final c in people) '${c['id']}': '${c['legalName']}'};
  final saved = await showApForm<bool>(
    context,
    title: context.l10n.newEstimate,
    builder: (_) => EstimateEditor(
      companyId: companyId,
      customers: names,
      emails: {for (final c in people) '${c['id']}': '${c['email'] ?? ''}'},
      number: nextEstimateNumber(rowsOf(data?['estimates'])),
      estimate: null,
    ),
  );
  if (saved != true) return;
  ref.invalidate(remoteProvider);
  if (context.mounted) context.go('/books/estimates');
}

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
        final emails = {for (final c in rowsOf(contacts?['contacts'])) '${c['id']}': '${c['email'] ?? ''}'};
        // A customer on a quote who is not in the list (archived) is still named.
        for (final c in rowsOf(data['customers'])) {
          names.putIfAbsent('${c['id']}', () => '${c['name']}');
        }
        Future<void> edit(Json? estimate) async {
          final saved = await showApForm<bool>(
            context,
            title: estimate == null ? l.newEstimate : l.estEditTitle('${estimate['number']}'),
            builder: (_) => EstimateEditor(companyId: companyId, customers: names, emails: emails, number: nextEstimateNumber(estimates), estimate: estimate),
          );
          if (saved == true) ref.invalidate(remoteProvider);
        }

        return [
          ApButton(l.newEstimate, icon: TI.plus, onPressed: () => edit(null)),
          const SizedBox(height: AP.s4),
          if (estimates.isEmpty)
            ApMessage(title: l.noEstimates, icon: TI.documents)
          else
            SearchList(
              rows: estimates,
              text: (e) => '${names['${e['customerId']}'] ?? ''} ${e['number']} ${dayText(context, e['issueDate'])} ${amountWords(estimateTotal(e))}',
              filters: [
                (l.statusSaved, (e) => !const ['issued', 'accepted', 'declined', 'expired', 'converted'].contains(e['status'])),
                (l.estimateSent, (e) => e['status'] == 'issued'),
                (l.estimateAccepted, (e) => e['status'] == 'accepted'),
                (l.estimateInvoiced, (e) => e['status'] == 'converted'),
                (l.estimateDeclined, (e) => e['status'] == 'declined' || e['status'] == 'expired'),
              ],
              builder: (shown) => Column(children: [
              for (final e in shown)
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
                          final chosen = await showApSheet<Object>(
                            context,
                            title: '${e['number']}',
                            builder: (_) => _Estimate(companyId: companyId, estimate: e, customer: names['${e['customerId']}'], email: emails['${e['customerId']}']),
                          );
                          if (chosen == true) ref.invalidate(remoteProvider);
                          if (chosen == 'edit' && context.mounted) await edit(e);
                        },
                ),
            ]),
            ),
        ];
      },
    );
  }
}

/// New estimate, or changes to one, with every line and a discount, as the website's estimate editor.
class EstimateEditor extends ConsumerStatefulWidget {
  const EstimateEditor({super.key, required this.companyId, required this.customers, required this.number, this.estimate, this.emails = const {}});
  final String companyId;
  final Map<String, String> customers;

  /// The customers' addresses on file, by customer id, for Save and send.
  final Map<String, String> emails;
  final String number;

  /// The saved estimate being changed, or null for a new one.
  final Json? estimate;
  @override
  ConsumerState<EstimateEditor> createState() => _EstimateEditorState();
}

class _EstimateEditorState extends ConsumerState<EstimateEditor> {
  late final Json? _old = widget.estimate;
  late final String _id = '${_old?['id'] ?? newViId()}';
  late String? _customer = _old?['customerId'] as String?;
  late DateTime _issue = DateTime.tryParse('${_old?['issueDate']}') ?? DateTime.now();
  late DateTime _expiry = DateTime.tryParse('${_old?['expiryDate']}') ?? DateTime.now().add(const Duration(days: 30));
  late String _paymentTerms = _terms.containsKey(_old?['paymentTerms']) ? '${_old!['paymentTerms']}' : 'Net 14 days';
  late final _notes = TextEditingController(text: '${_old?['notes'] ?? ''}');
  late String? _discountType = (_old?['discount'] as Map?)?['type'] as String?;
  late final _discountValue = TextEditingController(text: '${(_old?['discount'] as Map?)?['value'] ?? ''}');
  late String _customerName = _customer == null ? '' : widget.customers[_customer] ?? '';
  late String _customerEmail = widget.emails[_customer] ?? '';
  late final List<SaleLine> _lines = [
    for (final line in rowsOf(_old?['lines']))
      SaleLine(id: line['id'] as String?, fractions: true)
        ..productId = line['productId'] as String?
        ..description.text = '${line['description'] ?? ''}'
        ..quantity.text = '${line['quantity'] ?? '1'}'
        ..price.text = '${line['unitPrice'] ?? ''}'
        ..vat = const ['standard', 'zero_rated', 'exempt'].contains(line['vatTreatment']) ? '${line['vatTreatment']}' : 'standard',
  ];
  late bool _showNotes = _notes.text.isNotEmpty;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _notes.dispose();
    _discountValue.dispose();
    _fields.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  // Delivery terms, when the company uses them (or this estimate already has them): the only field of its own a quote shows, as on the website.
  InvSetup get _setup => invSetupOf(ref.read(remoteProvider(sharedBooks(widget.companyId, 'invoice-fields'))).value);
  late final List<Map> _savedFields = [for (final f in (_old?['fields'] as List? ?? const [])) if (f is Map) f];
  late final FieldValues _fields = FieldValues()..load(_savedFields);
  List<InvField> _fieldDefs(InvSetup setup) => [
    for (final f in withStray(setup.invoice, _savedFields, 'invoice'))
      if (f.key == 'incoterm' || f.key == 'incoterm_place') f,
  ];

  /// The estimate as it would be saved (also worked out live for the total).
  Json _estimate() {
    final old = _old ?? const <String, dynamic>{};
    final typed = cleanPrice(_discountValue.text);
    final status = old['status'];
    return {
      // What the app does not show (matter, deposit, the rate) stays as it was.
      ...old,
      'id': _id,
      'customerId': _customer,
      'number': '${old['number'] ?? widget.number}',
      'issueDate': isoDay(_issue),
      'expiryDate': isoDay(_expiry),
      'paymentTerms': _paymentTerms,
      'notes': _notes.text.trim(),
      // As the website: a changed estimate goes back to draft, unless it was sent.
      'status': status == 'issued' ? 'issued' : 'draft',
      'convertedInvoiceId': old['convertedInvoiceId'],
      'convertedInvoiceNumber': old['convertedInvoiceNumber'],
      'standardRateBasisPoints': old['standardRateBasisPoints'] ?? 500,
      'fields': _fields.toJson(_fieldDefs(_setup)),
      'lines': [
        for (var i = 0; i < _lines.length; i++)
          if (_lines[i].ready)
            {
              'id': _lines[i].id ?? 'line-${newViId()}',
              'productId': _lines[i].productId,
              'description': _lines[i].description.text.trim(),
              'quantity': _lines[i].quantity.text.trim(),
              'unitPrice': cleanPrice(_lines[i].price.text),
              'discount': '0.00',
              'vatTreatment': _lines[i].vat,
            },
      ],
    }..remove('discount')..addAll({
        if (_discountType != null && typed != null && num.parse(typed) > 0) 'discount': {'type': _discountType, 'value': typed},
      });
  }

  Future<void> _save({bool send = false}) async {
    if (_busy) return;
    final l = context.l10n;
    if (_customer == null) return setState(() => _error = l.saleNeedCustomer);
    if (_lines.isEmpty) return setState(() => _error = l.saleNeedItem);
    if (_lines.any((line) => !line.ready)) return setState(() => _error = l.invoiceIncomplete);
    if (_expiry.isBefore(_issue)) return setState(() => _error = l.estExpiryRule);
    final estimate = _estimate();
    if (_discountType != null && _discountValue.text.trim().isNotEmpty && cleanPrice(_discountValue.text) == null) return setState(() => _error = l.numbersOnly);
    if (estimate['discount'] != null && estimateTotal(estimate) == null) return setState(() => _error = l.estDiscountTooBig);
    setState(() {
      _busy = true;
      _error = null;
    });
    final done = await attempt(context, () => ref.read(workspaceProvider).put(sharedBooks(widget.companyId, 'estimates'), estimate));
    if (!mounted) return;
    if (!done) return setState(() => _busy = false);
    if (send) {
      final email = _customerEmail;
      await showEmailSheet(
        context,
        companyId: widget.companyId,
        documentId: '${estimate['id']}',
        to: email.isEmpty ? null : email,
        number: '${estimate['number']}',
        company: ref.read(currentCompanyProvider)?.name,
        quote: true,
      );
      if (!mounted) return;
    }
    Navigator.of(context).pop(true);
  }

  /// An item was added, changed or removed: the amounts follow.
  Future<void> _changed(Future<bool> work) async {
    if (await work && mounted) setState(() => _error = null);
  }

  /// The dates and terms, on a page of their own.
  Future<void> _details() async {
    final l = context.l10n;
    var issue = _issue, expiry = _expiry, terms = _paymentTerms;
    final defs = _fieldDefs(_setup), typed = FieldValues()..copyFrom(_fields);
    final save = await showSaleDetails(
      context,
      title: l.saleEstimateDetails,
      fields: (context, set) => [
        DateField(label: l.dateLabel, value: issue, onChanged: (d) => set(() => issue = d)),
        DateField(label: l.estValidUntil, value: expiry, onChanged: (d) => set(() => expiry = d)),
        PickField<String>(label: l.estPaymentTerms, value: terms, options: {for (final t in _terms.keys) t: _termsName(l, t)}, onChanged: (t) => set(() => terms = t)),
        for (final f in defs)
          if (f.key == 'incoterm' || defs.length == 1 || typed.value('incoterm').isNotEmpty) InvFieldInput(field: f, controller: typed.of(f.key), onChanged: () => set(() {})),
      ],
    );
    if (!save || !mounted) return;
    setState(() {
      _issue = issue;
      _expiry = expiry;
      _paymentTerms = terms;
      _fields.copyFrom(typed);
      if (_fields.value('incoterm').isEmpty) _fields.set('incoterm_place', '');
      _error = null;
    });
  }

  String _termsName(AppLocalizations l, String terms) => _terms[terms] == 0 ? l.dueOnReceipt : l.inDays(_terms[terms]!);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    nameLines(_lines, rowsOf(ref.watch(remoteProvider(sharedBooks(widget.companyId, 'items?limit=200'))).value?['items']));
    ref.watch(remoteProvider(sharedBooks(widget.companyId, 'invoice-fields')));
    void changed(String _) => setState(() => _error = null);
    final total = estimateTotal(_estimate());
    final net = _lines.fold(0, (sum, line) => sum + line.net);
    final vat = _lines.fold(0, (sum, line) => sum + vatOf(line.net, line.vat));
    // One step at a time: the customer first, then the products and the rest.
    final started = _customer != null || _lines.isNotEmpty;
    return SheetForm(
      card: false,
      foot: FormFoot(
        error: _error,
        total: total == null ? null : FootTotal(l.totalWithVat, Money(total, size: 20, weight: FontWeight.w600)),
        second: ApButton(l.lightSave, kind: BtnKind.secondary, onPressed: _busy ? null : _save),
        main: ApButton(l.lightSaveSendEstimate, loading: _busy, onPressed: () => _save(send: true)),
      ),
      children: [
        CustomerCard(
          name: _customer == null ? '' : (_customerName.isEmpty ? l.saleCustomer : _customerName),
          onTap: () async {
            final picked = await showCustomerPicker(context, widget.companyId);
            if (picked == null || !mounted) return;
            setState(() {
              _customer = picked['id'] as String?;
              _customerName = '${picked['legalName']}';
              _customerEmail = '${picked['email'] ?? ''}';
              _error = null;
            });
          },
        ),
        if (started) ...[
          ItemsCard(
            lines: _lines,
            currency: 'AED',
            onAdd: _lines.length >= 200 ? null : () => _changed(addSaleLine(context, _lines, companyId: widget.companyId, fractions: true)),
            onOpen: (line) => _changed(editSaleLine(context, _lines, line, companyId: widget.companyId)),
            totals: [
              if (_discountType == null) ...[(l.netAmount, saleAmount(net, 'AED')), (l.vatLabel, saleAmount(vat, 'AED'))],
            ],
          ),
          SaleCard(
            title: l.saleEstimateDetails,
            value: l.saleValid(dayText(context, isoDay(_expiry))),
            under: [l.saleDated(dayText(context, isoDay(_issue))), '${l.estPaymentTerms}: ${_termsName(l, _paymentTerms)}', if (_fields.value('incoterm').isNotEmpty) '${_fields.value('incoterm')} ${_fields.value('incoterm_place')}'.trim()],
            onTap: _details,
          ),
        ],
        if (_discountType != null) ...[
          PickField<String>(
            label: l.discountLabel,
            value: _discountType,
            options: {'percent': l.discountPercent, 'amount': l.discountAmount},
            onChanged: (v) => setState(() => _discountType = v),
          ),
          ApTextField(
            controller: _discountValue,
            onChanged: changed,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: _discountType == 'percent' ? '${l.discountLabel} (%)' : '${l.discountLabel} (AED)'),
          ),
        ],
        if (_showNotes) ApTextField(controller: _notes, minLines: 2, maxLines: 4, maxLength: 1000, decoration: InputDecoration(labelText: l.invoiceNotes, counterText: '')),
        if (started && (!_showNotes || _discountType == null)) ...[
          ApSectionTitle(l.addIfNeeded),
          Wrap(
            spacing: AP.s2,
            children: [
              if (!_showNotes) AddChip(l.notesShort, onTap: () => setState(() => _showNotes = true)),
              if (_discountType == null) AddChip(l.discountLabel, onTap: () => setState(() => _discountType = 'percent')),
            ],
          ),
        ],
      ],
    );
  }
}

/// Move an estimate along, change it, or turn it into an invoice.
class _Estimate extends ConsumerStatefulWidget {
  const _Estimate({required this.companyId, required this.estimate, this.customer, this.email});
  final String companyId;
  final Json estimate;
  final String? customer;

  /// The customer's address on file, to send the quote to.
  final String? email;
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

  /// Emails the quote with its PDF, as Send on the website. A draft one is then marked sent.
  Future<void> _email() async {
    final company = ref.read(currentCompanyProvider);
    final sent = await showEmailSheet(
      context,
      companyId: widget.companyId,
      documentId: '${widget.estimate['id']}',
      to: (widget.email ?? '').isEmpty ? null : widget.email,
      number: '${widget.estimate['number']}',
      company: company?.name,
      quote: true,
    );
    if (sent && mounted) Navigator.of(context).pop(true);
  }

  /// As Delete on the website. A converted estimate cannot be deleted (the server checks too).
  Future<void> _delete() async {
    final l = context.l10n;
    final e = widget.estimate;
    final sure = await confirmFirst(context, title: l.deleteTitle, body: l.deleteBody('${e['number']}'), action: l.delete, danger: true);
    if (!sure || !mounted) return;
    setState(() => _busy = true);
    final done = await attempt(context, () => ref.read(workspaceProvider).delete(sharedBooks(widget.companyId, 'estimates?id=${e['id']}')));
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  /// As Convert on the website: an invoice (not issued) with the same lines, dates, terms and discount,
  /// then the estimate is marked used.
  Future<void> _convert() async {
    if (_busy) return;
    final e = widget.estimate;
    setState(() => _busy = true);
    String? invoice;
    final done = await attempt(context, () async {
      final workspace = ref.read(workspaceProvider);
      final notes = '${e['notes'] ?? ''}'.trim();
      final from = 'Converted from estimate ${e['number']}.';
      final saved = await workspace.post('/books/${widget.companyId}/invoices', {
        // One estimate makes one invoice, however often this is tried.
        'key': 'app-est-${e['id']}',
        'customer': widget.customer,
        'issueDate': e['issueDate'],
        'termsDays': null,
        'dueDate': e['expiryDate'],
        'notes': notes.isEmpty ? from : '$notes\n\n$from',
        if (e['fields'] case final List fields when fields.isNotEmpty) 'fields': fields,
        'lines': [
          for (final line in rowsOf(e['lines']))
            {
              'description': line['description'],
              'quantity': num.tryParse('${line['quantity']}') ?? 1,
              'price': cleanPrice('${line['unitPrice']}'),
              'vat': line['vatTreatment'],
            },
        ],
        if (e['discount'] case final Map discount) 'discount': {'type': discount['type'], 'value': '${discount['value']}'},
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
    final total = estimateTotal(widget.estimate);
    final convertible = widget.customer != null && total != null && (status == 'issued' || status == 'accepted');
    final discount = widget.estimate['discount'];
    return SheetForm(
      children: [
        for (final line in rowsOf(widget.estimate['lines'])) Text('${line['quantity']} × ${line['description']}'),
        if (discount is Map) Text('${l.discountLabel}: ${discount['type'] == 'percent' ? '${discount['value']}%' : 'AED ${discount['value']}'}', style: TextStyle(color: AP.t2)),
        if (total != null) Text('${l.totalAmount} ${money(total)}', style: const TextStyle(fontWeight: FontWeight.w600)),
        PdfActions(companyId: widget.companyId, documentId: '${widget.estimate['id']}', quote: true),
        if (_busy) const LinearProgressIndicator(minHeight: 2),
        SheetMenu([
          ApRow(title: l.editLabel, icon: TI.pencil, onTap: _busy ? null : () => Navigator.of(context).pop('edit')),
          if (status == 'draft' || status == 'issued' || status == 'accepted') ApRow(title: l.emailDocument, icon: TI.mail, onTap: _busy ? null : _email),
          if (status == 'draft') ApRow(title: l.markSent, icon: TI.send, onTap: _busy ? null : () => _status('issued')),
          if (convertible) ApRow(title: l.makeInvoice, icon: TI.invoices, onTap: _busy ? null : _convert),
          if (status == 'issued') ApRow(title: l.markAccepted, icon: TI.check, onTap: _busy ? null : () => _status('accepted')),
          if (status == 'issued') ApRow(title: l.markDeclined, icon: TI.close, danger: true, onTap: _busy ? null : () => _status('declined')),
          ApRow(title: l.delete, icon: TI.trash, danger: true, onTap: _busy ? null : _delete),
        ]),
      ],
    );
  }
}
