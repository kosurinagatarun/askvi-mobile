import 'dart:convert';
import 'package:flutter/material.dart';
import '../../design/adaptive/date_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/adaptive/table.dart';
import '../../design/chrome.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/search_list.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import '../vi/vi_chat.dart' show newViId;
import '../../core/api_client.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'forms.dart' show DateField, PickField, confirmFirst, isoDay, plainAmount;
import 'invoice_details.dart';
import 'money.dart';
import 'sales_actions.dart';

ApBadge invoiceBadge(AppLocalizations l, Object? status) => switch (status) {
  'paid' => ApBadge(l.statusPaid, kind: BadgeKind.pos),
  'overdue' => ApBadge(l.statusOverdue, kind: BadgeKind.neg),
  'part_paid' => ApBadge(l.statusPartPaid, kind: BadgeKind.warn),
  'unpaid' => ApBadge(l.statusUnpaid, kind: BadgeKind.info),
  _ => ApBadge(l.statusSaved),
};

class InvoicesScreen extends ConsumerWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return CompanyPage(
      title: l.navInvoices,
      body: (company) => Remote(
        '/books/${company.id}/invoices',
        builder: (data, refresh) {
          final invoices = rowsOf(data['invoices']);
          final home = ref.watch(remoteProvider('/home?companyId=${company.id}')).value;
          final owed = home?['money'] is Map ? (home!['money'] as Map)['owedToYou'] : null;
          return Column(
            children: [
              Expanded(
                child: MediaQuery.removePadding(context: context, removeBottom: data['canDraft'] == true, child: ApScroll(
                  maxWidth: 1000,
                  onRefresh: refresh,
                  children: [
                    if (owed is num && invoices.isNotEmpty) ...[ApBlueTotal(l.homeOwedToYou, money(owed)), const SizedBox(height: AP.s3)],
                    if (invoices.isEmpty)
                      ApMessage(title: l.noInvoices, body: l.noInvoicesBody, icon: TI.invoices)
                    else
                      SearchList(
                        rows: invoices,
                        capped: invoices.length >= 200,
                        text: (i) => '${i['customer']} ${i['number'] ?? ''} ${dayText(context, i['issueDate'])} ${amountWords(i['total'])}',
                        filters: [
                          // Unpaid is everything still owed: late and part-paid ones too.
                          (l.statusUnpaid, (i) => const ['unpaid', 'part_paid', 'overdue'].contains(i['status'])),
                          (l.statusOverdue, (i) => i['status'] == 'overdue'),
                          (l.statusPaid, (i) => i['status'] == 'paid'),
                          (l.statusSaved, (i) => !const ['unpaid', 'part_paid', 'overdue', 'paid'].contains(i['status'])),
                        ],
                        builder: (shown) => CardList([
                        for (final i in shown)
                          ApRow(
                            title: '${i['customer']}',
                            subtitle: joined(['${i['number'] ?? l.notIssued}', dayText(context, i['issueDate'])]),
                            trailing: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [Money(i['total'], bold: true), const SizedBox(height: 4), invoiceBadge(l, i['status'])],
                            ),
                            onTap: () => context.go('/books/invoices/${i['id']}'),
                          ),
                      ]),
                      ),
                  ],
                )),
              ),
              if (data['canDraft'] == true)
                Padding(
                  // Above the phone's floating menu, never behind it.
                  padding: EdgeInsets.fromLTRB(16, 8, 16, 8 + MediaQuery.paddingOf(context).bottom),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1000),
                    child: ApButton(l.newInvoice, icon: TI.plus, onPressed: () => context.go('/books/invoices/new')),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class InvoiceScreen extends ConsumerStatefulWidget {
  const InvoiceScreen(this.id, {super.key});
  final String id;
  @override
  ConsumerState<InvoiceScreen> createState() => _InvoiceScreenState();
}

class _InvoiceScreenState extends ConsumerState<InvoiceScreen> {
  bool _busy = false;

  Future<void> _issue(String companyId) async {
    final l = context.l10n;
    final yes = await confirmFirst(context, title: l.issueConfirmTitle, body: l.issueConfirmBody, action: l.issueInvoice, icon: TI.send);
    if (!yes || !mounted) return;
    setState(() => _busy = true);
    await attempt(context, () => ref.read(workspaceProvider).post('/books/$companyId/invoices/${widget.id}', {'confirmed': true}));
    if (!mounted) return;
    ref.invalidate(remoteProvider);
    setState(() => _busy = false);
  }

  /// A saved invoice that was never issued can be deleted (kept archived on the server, books unchanged).
  Future<void> _deleteDraft(String companyId) async {
    final l = context.l10n;
    final yes = await confirmFirst(context, title: l.deleteDraft, body: l.deleteDraftConfirm, action: l.deleteDraft, danger: true, icon: TI.trash);
    if (!yes || !mounted) return;
    setState(() => _busy = true);
    final done = await attempt(context, () => ref.read(workspaceProvider).delete('/books/$companyId/invoices/${widget.id}'));
    if (!mounted) return;
    setState(() => _busy = false);
    if (!done) return;
    ref.invalidate(remoteProvider);
    toast(context, l.draftDeleted);
    context.go('/books/invoices');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CompanyPage(
      title: l.invoiceTitle,
      body: (company) => Remote(
        '/books/${company.id}/invoices/${widget.id}',
        builder: (i, refresh) => ApScroll(
          maxWidth: 860,
          onRefresh: refresh,
          children: [
            ApHero(
              title: '${i['number'] ?? l.notIssued}',
              badge: invoiceBadge(l, i['status']),
              sub: joined([
                i['customer'],
                if (i['dueDate'] != null) '${l.dueOn} ${dayText(context, i['dueDate'])}' else dayText(context, i['issueDate']),
                if (i['currency'] != null) money(i['currencyTotal'], '${i['currency']}'),
              ]),
            ),
            const SizedBox(height: AP.s3),
            if (i['status'] != 'saved' && (i['remaining'] as num? ?? 0) > 0) ...[ApNavyTotal(l.stillOwed, money(i['remaining'])), const SizedBox(height: AP.s3)],
            ApTable(
              columns: [
                ApColumn(l.lineDescription, flex: 3),
                ApColumn(l.lineQuantity, numeric: true),
                ApColumn(l.linePrice, flex: 2, numeric: true),
                ApColumn(l.vatLabel, flex: 2, numeric: true),
              ],
              rows: [
                for (final line in rowsOf(i['lines']))
                  [Text('${line['description']}'), Text('${line['quantity']}'), _amountIn(line['unit'], i['currency']), _amountIn(line['tax'], i['currency'])],
              ],
            ),
            const SizedBox(height: AP.s3),
            // A foreign-currency invoice is shown in its own currency first, with the dirham total the books hold.
            TotalsCard(i['foreign'] is Map
                ? [
                    (l.netAmount, _amountIn((i['foreign'] as Map)['net'], i['currency'], bold: true)),
                    (l.vatLabel, _amountIn((i['foreign'] as Map)['tax'], i['currency'], bold: true)),
                    (l.totalAmount, _amountIn((i['foreign'] as Map)['total'], i['currency'], bold: true)),
                    (l.totalInDirham, i['total']),
                  ]
                : [
                    (l.netAmount, i['net']),
                    (l.vatLabel, i['tax']),
                    (l.totalAmount, i['total']),
                  ]),
            if (i['foreign'] is Map) ...[
              const SizedBox(height: AP.s2),
              Text(rateCaption(l, '${i['currency']}', i['foreign'] as Map), style: TextStyle(color: AP.t3, fontSize: 12.5)),
            ],
            if (i['notes'] != null) ...[const SizedBox(height: AP.s3), Text('${i['notes']}', style: TextStyle(color: AP.t2))],
            if (rowsOf(i['credits']).isNotEmpty) ...[
              ApSectionTitle(l.creditNote),
              CardList([
                for (final c in rowsOf(i['credits']))
                  ApRow(
                    title: '${c['number']}'.length < 30 ? '${c['number']}' : l.creditNote,
                    icon: TI.invoices,
                    trailing: Money(c['total'], bold: true),
                    onTap: () => showPdfSheet(context, title: '${c['number']}'.length < 30 ? '${c['number']}' : l.creditNote, companyId: company.id, documentId: '${c['id']}'),
                  ),
              ]),
            ],
            const SizedBox(height: AP.s4),
            PdfActions(companyId: company.id, documentId: widget.id),
            if (i['status'] != 'saved') ...[
              const SizedBox(height: AP.s2),
              // An invoice in another currency is paid in that currency, at the rate on the payment date.
              if (i['canPost'] == true && (i['currency'] == null || i['settlement'] is Map) && (i['remaining'] as num? ?? 0) > 0) ...[
                ApButton(
                  l.recordPayment,
                  icon: TI.bank,
                  onPressed: () => showPaymentSheet(
                    context,
                    ref,
                    companyId: company.id,
                    documentId: widget.id,
                    received: true,
                    owed: (i['remaining'] as num).toInt(),
                    settlement: i['settlement'] is Map ? (i['settlement'] as Map).cast<String, dynamic>() : null,
                  ),
                ),
                const SizedBox(height: AP.s2),
              ],
              Row(
                children: [
                  Expanded(
                    child: ApButton(
                      l.emailDocument,
                      icon: TI.mail,
                      kind: BtnKind.secondary,
                      onPressed: () => showEmailSheet(context, companyId: company.id, documentId: widget.id, to: i['email'] as String?, number: i['number'] as String?, company: company.name),
                    ),
                  ),
                  if (i['canPost'] == true && (i['currency'] == null || i['foreign'] is Map) && i['discounted'] != true && (i['remaining'] as num? ?? 0) > 0) ...[
                    const SizedBox(width: AP.s2),
                    Expanded(
                      child: ApButton(
                        l.creditNote,
                        icon: TI.refresh,
                        kind: BtnKind.secondary,
                        onPressed: () => showCreditSheet(context, ref, companyId: company.id, invoice: i),
                      ),
                    ),
                  ],
                ],
              ),
            ],
            if (i['status'] == 'saved' && i['editable'] == true) ...[
              const SizedBox(height: AP.s4),
              ApButton(l.editInvoice, icon: TI.pencil, kind: BtnKind.secondary, onPressed: () => context.go('/books/invoices/${widget.id}/edit')),
            ] else if (i['status'] == 'saved' && i['editable'] == false) ...[
              const SizedBox(height: AP.s4),
              Text(i['canDraft'] == false ? l.salesCannotEdit : l.salesNoLinesToEdit, style: TextStyle(color: AP.t2, fontSize: 13)),
            ],
            if (i['status'] == 'saved' && i['canPost'] == true) ...[
              const SizedBox(height: AP.s4),
              ApButton(l.issueInvoice, icon: TI.check, loading: _busy, onPressed: () => _issue(company.id)),
              const SizedBox(height: AP.s2),
              Text(l.savedNotIssued, style: TextStyle(color: AP.t2, fontSize: 13)),
            ],
            if (i['status'] == 'saved' && i['canDraft'] != false) ...[
              const SizedBox(height: AP.s3),
              ApButton(l.deleteDraft, icon: TI.trash, kind: BtnKind.danger, loading: _busy, onPressed: () => _deleteDraft(company.id)),
            ],
          ],
        ),
      ),
    );
  }
}

/// An amount in the invoice's own currency (dirham when it has none).
Widget _amountIn(Object? fils, Object? currency, {bool bold = false}) => currency == null
    ? Money(fils, bold: bold)
    : Text(money(fils, '$currency'), textDirection: TextDirection.ltr, style: TextStyle(fontWeight: bold ? FontWeight.w700 : FontWeight.w500));

class TotalsCard extends StatelessWidget {
  const TotalsCard(this.rows, {super.key});
  final List<(String, Object?)> rows;
  @override
  Widget build(BuildContext context) => ApCard(
    padding: const EdgeInsets.all(AP.s4),
    child: Column(
      children: [
        for (final (label, value) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            // The amount drops to its own line when both cannot fit.
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AP.s2,
                children: [
                  Text(label, style: TextStyle(color: AP.t2)),
                  value is Widget ? value : Money(value, bold: true),
                ],
              ),
            ),
          ),
      ],
    ),
  );
}

class _Line {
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

  /// A whole quantity, which is all the books keep (the website refuses 1.5 too).
  int? get count {
    final typed = typedQuantity;
    return typed != null && typed == typed.roundToDouble() ? typed.toInt() : null;
  }

  /// Typed with a fraction: said plainly rather than "incomplete".
  bool get fractional => typedQuantity != null && count == null;
  String? get amount => cleanPrice(price.text);
  bool get ready => description.text.trim().isNotEmpty && (count ?? 0) > 0 && amount != null;
  int get net => ready ? count! * filsOf(amount!) : 0;

  void dispose() {
    description.dispose();
    quantity.dispose();
    price.dispose();
    fields.dispose();
  }
}

class NewInvoiceScreen extends ConsumerStatefulWidget {
  const NewInvoiceScreen({super.key, this.editId});

  /// The saved invoice being changed, or null for a new one.
  final String? editId;
  @override
  ConsumerState<NewInvoiceScreen> createState() => _NewInvoiceScreenState();
}

class _NewInvoiceScreenState extends ConsumerState<NewInvoiceScreen> {
  final _customer = TextEditingController();
  final _notes = TextEditingController();
  final _lines = [_Line()];

  /// The saved customer picked (its record is shown read-only under the name), and the details for this invoice.
  String? _customerId;
  Json? _customerRecord;
  final _billEmail = TextEditingController();
  final _billPhone = TextEditingController();
  final _billTrn = TextEditingController();
  final _billAddress = TextEditingController();
  final _billRef = TextEditingController();
  final _head = FieldValues();
  List<Map> _savedHead = const [];
  bool _savedRef = false;
  DateTime _date = DateTime.now();
  int _terms = 30;
  /// A due date of the person's own choosing (terms -1), as the website editor allows.
  DateTime? _due;

  /// The invoice currency (the books stay in AED). Another currency takes the Central Bank rate for the invoice date.
  String _currency = 'AED';
  String? _discountType;
  final _discountValue = TextEditingController();
  bool _busy = false;
  String? _error;

  /// The same invoice sent again is saved once.
  (String body, String key)? _sent;

  /// The revision being changed. Null until the saved invoice has been read.
  Object? _revision;

  /// The optional parts opened from "Add if needed".
  final _shown = <String>{};

  /// The item being typed; the others show as one line each.
  late _Line? _editing = _lines.first;

  void _fill(Json saved) {
    if (_revision != null) return;
    _revision = saved['revision'] ?? 0;
    _customer.text = '${saved['customer'] ?? ''}';
    _notes.text = '${saved['notes'] ?? ''}';
    _customerId = saved['customerId'] as String?;
    final billTo = saved['billTo'];
    if (billTo is Map) {
      _billEmail.text = '${billTo['email'] ?? ''}';
      _billPhone.text = '${billTo['phone'] ?? ''}';
      _billTrn.text = '${billTo['trn'] ?? ''}';
      _billAddress.text = '${billTo['address'] ?? ''}';
      _billRef.text = '${billTo['reference'] ?? ''}';
      _savedRef = _billRef.text.isNotEmpty;
      if (_customerId != null) _customerRecord = {'legalName': saved['customer'], 'email': billTo['email'], 'phone': billTo['phone'], 'trn': billTo['trn'], 'addressLine': billTo['address']};
    }
    _savedHead = [for (final f in (saved['fields'] as List? ?? const [])) if (f is Map) f];
    _head.load(_savedHead);
    _date = DateTime.tryParse('${saved['issueDate']}') ?? _date;
    final days = (saved['termsDays'] as num?)?.toInt();
    final due = DateTime.tryParse('${saved['dueDate']}');
    if (days != null) {
      _terms = days;
    } else if (due != null) {
      _terms = -1;
      _due = due;
    }
    final form = saved['form'] as Map?;
    _currency = saved['currency'] as String? ?? 'AED';
    final discount = form?['discount'] as Map?;
    if (discount != null) {
      _discountType = '${discount['type']}';
      _discountValue.text = '${discount['value']}';
    }
    final lines = rowsOf(form?['lines'] ?? saved['lines']);
    if (lines.isEmpty) return;
    for (final line in _lines) {
      line.dispose();
    }
    _lines
      ..clear()
      ..addAll([
        for (final saved in lines)
          _Line()
            ..description.text = '${saved['description']}'
            ..quantity.text = '${saved['quantity']}'
            // The price as it was typed: before any discount, in the invoice's own currency.
            ..price.text = saved['price'] is String ? '${saved['price']}' : plainAmount(saved['unit'] as num)
            ..vat = '${saved['vat'] ?? 'standard'}'
            ..productId = saved['productId'] as String?
            ..hadProduct = saved['productId'] != null
            ..savedFields = [for (final f in (saved['fields'] as List? ?? const [])) if (f is Map) f]
            ..fields.load([for (final f in (saved['fields'] as List? ?? const [])) if (f is Map) f]),
      ]);
    _editing = _lines.length == 1 ? _lines.first : null;
  }

  @override
  void dispose() {
    _customer.dispose();
    _notes.dispose();
    _discountValue.dispose();
    for (final c in [_billEmail, _billPhone, _billTrn, _billAddress, _billRef]) {
      c.dispose();
    }
    _head.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  /// The company's invoice fields (pack and custom); empty until read or when it has none.
  InvSetup _setup(Company company) => invSetupOf(ref.read(remoteProvider(sharedBooks(company.id, 'invoice-fields'))).value);

  Future<void> _save(Company company, {bool send = false, bool draft = false}) async {
    if (_busy) return;
    final l = context.l10n;
    if (_lines.any((line) => line.fractional)) return setState(() => _error = l.salesWholeQuantity);
    if (_customer.text.trim().isEmpty || !_lines.every((line) => line.ready)) {
      return setState(() => _error = l.invoiceIncomplete);
    }
    final setup = _setup(company);
    final headDefs = withStray(setup.invoice, _savedHead, 'invoice');
    final email = _billEmail.text.trim();
    final trn = _billTrn.text.replaceAll(RegExp(r'[\s-]'), '');
    if (email.isNotEmpty && !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) return setState(() => _error = l.invEmailBad);
    if (trn.isNotEmpty && !RegExp(r'^\d{15}$').hasMatch(trn)) return setState(() => _error = l.invTrnBad);
    final badHead = _head.firstBad(headDefs);
    if (badHead != null) return setState(() => _error = l.invFieldBad(badHead.label));
    for (final line in _lines) {
      final bad = line.fields.firstBad(withStray(setup.line, line.savedFields, 'line'));
      if (bad != null) return setState(() => _error = l.invFieldBad(bad.label));
    }
    final bill = {
      if (email.isNotEmpty) 'email': email,
      if (_billPhone.text.trim().isNotEmpty) 'phone': _billPhone.text.trim(),
      if (trn.isNotEmpty) 'trn': trn,
      if (_billAddress.text.trim().isNotEmpty) 'address': _billAddress.text.trim(),
      if (_billRef.text.trim().isNotEmpty) 'reference': _billRef.text.trim(),
    };
    final head = _head.toJson(headDefs);
    final body = <String, dynamic>{
      if (_customerId != null) 'customerId': _customerId,
      // Details for the customer record and the invoice's reference (sent empty when the saved reference was cleared).
      if (bill.isNotEmpty || _savedRef) 'billTo': bill,
      if (headDefs.isNotEmpty && (head.isNotEmpty || _savedHead.isNotEmpty)) 'fields': head,
      'customer': _customer.text.trim(),
      'issueDate': _date.toIso8601String().substring(0, 10),
      'termsDays': _terms == -1 ? null : _terms,
      if (_terms == -1) 'dueDate': isoDay(_due ?? _date),
      'notes': _notes.text.trim(),
      'currency': _currency,
      'lines': [
        for (final line in _lines)
          {
            'description': line.description.text.trim(),
            'quantity': line.count,
            'price': line.amount,
            'vat': line.vat,
            if (line.productId != null) 'productId': line.productId else if (line.hadProduct) 'productId': null,
            ...(() {
              final defs = withStray(setup.line, line.savedFields, 'line');
              final values = line.fields.toJson(defs);
              return {if (defs.isNotEmpty && (values.isNotEmpty || line.savedFields.isNotEmpty)) 'fields': values};
            })(),
          },
      ],
    };
    if (_discountType != null) {
      final typed = _discountValue.text.trim().isEmpty ? '0' : cleanPrice(_discountValue.text);
      if (typed == null) return setState(() => _error = l.numbersOnly);
      // A discount of nothing removes it.
      body['discount'] = num.parse(typed) == 0 ? null : {'type': _discountType, 'value': typed};
    }
    final text = jsonEncode(body);
    if (_sent?.$1 != text) _sent = (text, 'app-${newViId()}');
    setState(() {
      _busy = true;
      _error = null;
    });
    String? id;
    await attempt(context, () async {
      final workspace = ref.read(workspaceProvider);
      final sent = {...body, 'key': _sent!.$2};
      final saved = widget.editId == null
          ? await workspace.post('/books/${company.id}/invoices', sent)
          : await workspace.put('/books/${company.id}/invoices/${widget.editId}', {...sent, 'revision': _revision});
      id = saved['id'] as String? ?? widget.editId;
    });
    if (!mounted) return;
    if (id == null) return setState(() => _busy = false);
    ref.invalidate(remoteProvider);
    // Issue saves and issues in one step; Save & send then opens the email sheet. A draft is only saved.
    if (draft) {
      toast(context, l.draftSaved);
    } else {
      await _issueAndEmail(company, id!, email: send);
    }
    if (!mounted) return;
    context.go('/books/invoices/$id');
  }

  /// Save: the invoice is issued (as Issue does). Save & send: then the email sheet opens with the customer's address.
  Future<void> _issueAndEmail(Company company, String id, {required bool email}) async {
    final l = context.l10n;
    final workspace = ref.read(workspaceProvider);
    var detail = <String, dynamic>{};
    final ready = await attempt(context, () async {
      detail = await workspace.get('/books/${company.id}/invoices/$id');
      if (detail['status'] == 'saved') {
        if (detail['canPost'] != true) throw const ApiException(ApiError.forbidden);
        await workspace.post('/books/${company.id}/invoices/$id', {'confirmed': true});
        detail = await workspace.get('/books/${company.id}/invoices/$id');
      }
    });
    if (!mounted) return;
    if (!ready) {
      toast(context, email ? l.lightSavedNotIssued : l.savedNotIssued);
      return;
    }
    ref.invalidate(remoteProvider);
    if (!email) return;
    await showEmailSheet(context, companyId: company.id, documentId: id, to: detail['email'] as String?, number: detail['number'] as String?, company: company.name);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final net = _lines.fold(0, (sum, line) => sum + line.net);
    final vat = _lines.fold(0, (sum, line) => sum + vatOf(line.net, line.vat));
    void changed(String _) => setState(() => _error = null);
    Widget form(Company company) {
      final setup = invSetupOf(ref.watch(remoteProvider(sharedBooks(company.id, 'invoice-fields'))).value);
      final items = rowsOf(ref.watch(remoteProvider(sharedBooks(company.id, 'items?limit=200'))).value?['items']);
      final billFilled = [_billEmail, _billPhone, _billTrn, _billAddress].any((c) => c.text.trim().isNotEmpty);
      final billShown = _shown.contains('bill') || billFilled;
      final refShown = _shown.contains('ref') || _billRef.text.isNotEmpty || _savedRef;
      final currencyShown = _shown.contains('currency') || _currency != 'AED';
      final notesShown = _shown.contains('notes') || _notes.text.isNotEmpty;
      void show(String part) => setState(() => _shown.add(part));
      final total = _currency == 'AED' ? Money(net + vat, size: 20, weight: FontWeight.w600) : Text(money(net + vat, _currency), textDirection: TextDirection.ltr);
      return FormFrame(
        foot: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_error != null) Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(_error!, style: TextStyle(color: AP.neg, fontSize: 13))),
            // With a discount, the total is worked out when it is saved, as on the website.
            if (_discountType == null) FootTotal(l.totalWithVat, total),
            Row(
              children: [
                Expanded(child: ApButton(l.saveDraft, kind: BtnKind.secondary, onPressed: _busy ? null : () => _save(company, draft: true))),
                const SizedBox(width: 10),
                Expanded(child: ApButton(l.issueInvoice, loading: _busy, onPressed: () => _save(company))),
              ],
            ),
          ],
        ),
        children: [
          OutlineCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
          ApTextField(
            controller: _customer,
            onChanged: (text) {
              changed(text);
              // Typing another name leaves the saved customer; the details typed for this invoice stay.
              if (_customerId != null && text.trim() != '${_customerRecord?['legalName'] ?? ''}'.trim()) {
                setState(() {
                  _customerId = null;
                  _customerRecord = null;
                });
              }
            },
            decoration: InputDecoration(
              labelText: l.customerName,
              suffixIcon: IconButton(
                tooltip: l.invCustomerPick,
                icon: const Icon(TI.search, size: 20),
                onPressed: () async {
                  final picked = await showCustomerPicker(context, company.id);
                  if (picked != null) _pickCustomer(picked);
                },
              ),
            ),
          ),
          // Names already on file, to pick rather than retype.
          Consumer(
            builder: (context, ref, _) {
              final saved = ref.watch(remoteProvider(customersPath(company.id))).value;
              final typed = _customer.text.trim().toLowerCase();
              final matches = rowsOf(saved?['contacts'])
                  .where((c) => c['status'] != 'archived' && c['roles'] != 'supplier')
                  .where((c) => '${c['legalName']}'.toLowerCase().contains(typed) && '${c['legalName']}'.toLowerCase() != typed)
                  .take(4);
              return Wrap(
                spacing: AP.s2,
                children: [
                  for (final c in matches) ActionChip(label: Text('${c['legalName']}'), onPressed: () => _pickCustomer(c)),
                ],
              );
            },
          ),
          if (_customerRecord != null) CustomerSummary(customer: _customerRecord!),
          const SizedBox(height: AP.s3),
          Row(
            children: [
              Expanded(
                child: ApButton(
                  dayText(context, _date.toIso8601String()),
                  icon: TI.calendar,
                  kind: BtnKind.secondary,
                  onPressed: () async {
                    final now = DateTime.now();
                    final picked = await showApDatePicker(
                      context: context,
                      initialDate: _date,
                      firstDate: DateTime(now.year - 1),
                      lastDate: DateTime(now.year + 1),
                    );
                    if (picked != null) setState(() => _date = picked);
                  },
                ),
              ),
              const SizedBox(width: AP.s3),
              Expanded(
                child: ApDropdown<int>(
                  initialValue: _terms,
                  isExpanded: true,
                  icon: const Icon(TI.selector, size: 18),
                  decoration: InputDecoration(labelText: l.paymentDue),
                  items: [
                    DropdownMenuItem(value: 0, child: Text(l.dueOnReceipt)),
                    for (final days in [7, 14, 30]) DropdownMenuItem(value: days, child: Text(l.dueInDays(days))),
                    DropdownMenuItem(value: -1, child: Text(l.salesDueCustom)),
                  ],
                  onChanged: (value) => setState(() {
                    _terms = value ?? _terms;
                    if (_terms == -1) _due ??= _date.add(const Duration(days: 30));
                  }),
                ),
              ),
            ],
          ),
          if (_terms == -1) ...[
            const SizedBox(height: AP.s3),
            DateField(label: l.salesDueDate, value: _due ?? _date, onChanged: (d) => setState(() => _due = d.isBefore(_date) ? _date : d)),
          ],
              ],
            ),
          ),
          if (billShown) ...[
            const SizedBox(height: AP.s3),
            InvFold(
              key: const ValueKey('bill'),
              title: l.invBillTo,
              summary: () {
                final filled = [for (final c in [_billEmail, _billTrn]) if (c.text.trim().isNotEmpty) c.text.trim()].join(' · ');
                return filled.isEmpty ? null : filled;
              }(),
              initiallyOpen: _shown.contains('bill') || widget.editId != null,
              children: [
                ApTextField(controller: _billEmail, onChanged: changed, keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: l.invEmail)),
                ApTextField(controller: _billPhone, onChanged: changed, keyboardType: TextInputType.phone, decoration: InputDecoration(labelText: l.invPhone)),
                ApTextField(controller: _billTrn, onChanged: changed, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: l.invTrn)),
                ApTextField(controller: _billAddress, onChanged: changed, maxLength: 160, decoration: InputDecoration(labelText: l.invAddress, counterText: '')),
                Text(l.invBillToNote, style: TextStyle(color: AP.t3, fontSize: 12.5)),
              ],
            ),
          ],
          ApSectionTitle(l.productsAndServices),
          for (final (n, line) in _lines.indexed) ...[
            if (n > 0) const SizedBox(height: AP.s2),
            if (line == _editing || !line.ready) _lineCard(l, company, setup, items, line, changed) else _lineRow(l, line),
          ],
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ApButton(
              l.addProduct,
              icon: TI.plus,
              kind: BtnKind.ghost,
              block: false,
              onPressed: () => setState(() {
                _editing = _Line();
                _lines.add(_editing!);
              }),
            ),
          ),
          if (_discountType != null) ...[
            PickField<String>(label: l.discountLabel, value: _discountType, options: {'percent': l.discountPercent, 'amount': l.discountAmount}, onChanged: (v) => setState(() => _discountType = v)),
            ApTextField(
              controller: _discountValue,
              onChanged: changed,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: _discountType == 'percent' ? '${l.discountLabel} (%)' : '${l.discountLabel} ($_currency)'),
            ),
            Padding(padding: const EdgeInsets.symmetric(vertical: AP.s2), child: Text(l.amountsOnSave(_currency), style: TextStyle(color: AP.t2, fontSize: 13))),
          ] else if (_currency == 'AED')
            TotalsCard([(l.netAmount, net), (l.vatLabel, vat)])
          else
            TotalsCard([
              (l.netAmount, _amountIn(net, _currency, bold: true)),
              (l.vatLabel, _amountIn(vat, _currency, bold: true)),
              (l.salesBooksAed, _LiveAed(companyId: company.id, currency: _currency, date: isoDay(_date), minor: net + vat)),
            ]),
          if (_currency != 'AED') _RateCaption(companyId: company.id, currency: _currency, date: isoDay(_date)),
          // The company's industry fields: hidden when it has none.
          if (setup.invoice.isNotEmpty || _savedHead.isNotEmpty) ...[
            const SizedBox(height: AP.s3),
            Builder(builder: (context) {
              final defs = withStray(setup.invoice, _savedHead, 'invoice');
              final filled = _head.filled(defs);
              return InvFold(
                title: l.invDetails,
                summary: filled == 0 ? null : l.invFilled(filled),
                initiallyOpen: filled > 0,
                children: [for (final f in defs) InvFieldInput(field: f, controller: _head.of(f.key), onChanged: () => setState(() => _error = null))],
              );
            }),
          ] else if (setup.suggestedPack != null) ...[
            const SizedBox(height: AP.s2),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: EdgeInsetsDirectional.only(top: 2, end: AP.s2), child: Icon(TI.star, size: 16, color: AP.t3)),
                Expanded(child: Text(l.invPackHint(setup.suggestedPack!), style: TextStyle(color: AP.t3, fontSize: 12.5))),
              ],
            ),
          ],
          if (refShown) ...[
            const SizedBox(height: AP.s3),
            ApTextField(controller: _billRef, onChanged: changed, maxLength: 60, decoration: InputDecoration(labelText: l.invReference, counterText: '')),
          ],
          if (currencyShown) ...[
            const SizedBox(height: AP.s3),
            // The website editor's Currency: the invoice is written in it, the books keep AED at the CBUAE rate.
            PickField<String>(
              label: l.salesCurrency,
              value: _currency,
              options: {for (final c in bookCurrencies) c: c},
              onChanged: (v) => setState(() {
                _currency = v;
                _error = null;
              }),
            ),
          ],
          if (notesShown) ...[
            const SizedBox(height: AP.s3),
            ApTextField(controller: _notes, onChanged: changed, minLines: 2, maxLines: 4, maxLength: 1000, decoration: InputDecoration(labelText: l.invoiceNotes, counterText: '')),
          ],
          if (!billShown || !refShown || !currencyShown || !notesShown || _discountType == null) ...[
            ApSectionTitle(l.addIfNeeded),
            Wrap(
              spacing: AP.s2,
              children: [
                if (!notesShown) AddChip(l.notesShort, onTap: () => show('notes')),
                if (!refShown) AddChip(l.invReference, onTap: () => show('ref')),
                if (_discountType == null) AddChip(l.discountLabel, onTap: () => setState(() => _discountType = 'percent')),
                if (!currencyShown) AddChip(l.salesCurrency, onTap: () => show('currency')),
                if (!billShown) AddChip(l.invBillTo, onTap: () => show('bill')),
              ],
            ),
          ],
        ],
      );
    }
    return CompanyPage(
      title: widget.editId == null ? l.newInvoice : l.editInvoice,
      actions: (company) => [
        TextButton(
          onPressed: _busy ? null : () => _save(company, send: true),
          style: TextButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: AP.link2, textStyle: const TextStyle(fontFamily: 'Sora', fontFamilyFallback: ['IBMPlexSansArabic'], fontSize: 14, fontWeight: FontWeight.w600)),
          child: FittedBox(fit: BoxFit.scaleDown, child: Text(l.lightSaveSend)),
        ),
      ],
      body: (company) {
        // The same tree before and after filling, so typing keeps its place.
        if (widget.editId == null) return form(company);
        final path = '/books/${company.id}/invoices/${widget.editId}';
        return ApAsync<Json>(
          value: ref.watch(remoteProvider(path)),
          onRetry: () => ref.invalidate(remoteProvider(path)),
          data: (saved) {
            _fill(saved);
            return form(company);
          },
        );
      },
    );
  }

  /// A saved customer picked: its name and details fill the form (the reference stays as typed).
  void _pickCustomer(Json c) {
    setState(() {
      _customerId = c['id'] as String?;
      _customerRecord = c;
      _customer.text = '${c['legalName']}';
      _billEmail.text = '${c['email'] ?? ''}';
      _billPhone.text = '${c['phone'] ?? ''}';
      _billTrn.text = c['trn'] == null ? '' : '${c['trn']}';
      _billAddress.text = '${c['addressLine'] ?? ''}';
      _error = null;
    });
  }

  /// A saved product or service picked for a line: description, price, VAT (and item code / unit) are filled, as on the website.
  void _pickProduct(_Line line, InvSetup setup, Json item) {
    final fill = productFill(item, setup.line);
    setState(() {
      line.productId = fill.productId;
      line.productName = fill.name;
      line.description.text = fill.description;
      if (fill.price.isNotEmpty) line.price.text = fill.price;
      line.vat = fill.vat;
      fill.fields.forEach(line.fields.set);
      _error = null;
    });
  }

  /// A finished item on one line; a tap opens it again.
  Widget _lineRow(AppLocalizations l, _Line line) {
    final vat = switch (line.vat) { 'zero_rated' => l.vatZero, 'exempt' => l.vatExempt, _ => l.vatStandard };
    return OutlineCard(
      key: ObjectKey(line),
      child: ApRow(
        title: line.description.text.trim(),
        subtitle: '${line.count} × ${money(filsOf(line.amount!), _currency)}, $vat',
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [_amountIn(line.net, _currency == 'AED' ? null : _currency), const SizedBox(width: 6), Icon(TI.chevronForward, size: 18, color: AP.t3)],
        ),
        onTap: () => setState(() => _editing = line),
      ),
    );
  }

  Widget _lineCard(AppLocalizations l, Company company, InvSetup setup, List<Json> items, _Line line, ValueChanged<String> changed) => OutlineCard(
    key: ObjectKey(line),
    padding: const EdgeInsets.all(14),
    child: Column(
      children: [
        ProductPickField(
          companyId: company.id,
          name: line.productId == null ? null : (line.productName ?? items.where((i) => i['id'] == line.productId).map((i) => '${i['name']}').firstOrNull ?? l.invProduct),
          onPicked: (item) => _pickProduct(line, setup, item),
          onClear: () => setState(() {
            line.productId = null;
            line.productName = null;
          }),
        ),
        const SizedBox(height: AP.s2),
        ApTextField(
          controller: line.description,
          onChanged: changed,
          maxLength: 500,
          decoration: InputDecoration(labelText: l.lineDescription, counterText: ''),
        ),
        const SizedBox(height: AP.s2),
        Row(
          children: [
            SizedBox(
              width: 88,
              child: ApTextField(
                controller: line.quantity,
                onChanged: changed,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: l.lineQuantity),
              ),
            ),
            const SizedBox(width: AP.s2),
            Expanded(
              child: ApTextField(
                controller: line.price,
                onChanged: changed,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: '${l.linePrice} ($_currency)'),
              ),
            ),
          ],
        ),
        const SizedBox(height: AP.s2),
        Row(
          children: [
            Expanded(
              child: ApDropdown<String>(
                initialValue: line.vat,
                isExpanded: true,
                icon: const Icon(TI.selector, size: 18),
                decoration: InputDecoration(labelText: l.vatLabel),
                items: [
                  DropdownMenuItem(value: 'standard', child: Text(l.vatStandard)),
                  DropdownMenuItem(value: 'zero_rated', child: Text(l.vatZero)),
                  DropdownMenuItem(value: 'exempt', child: Text(l.vatExempt)),
                ],
                onChanged: (value) => setState(() => line.vat = value ?? line.vat),
              ),
            ),
            if (_lines.length > 1)
              IconButton(
                tooltip: l.removeLine,
                icon: const Icon(TI.trash),
                onPressed: () {
                  setState(() => _lines.remove(line));
                  WidgetsBinding.instance.addPostFrameCallback((_) => line.dispose());
                },
              ),
          ],
        ),
        // The company's per-line fields (chassis no., unit, charge type...), folded away until wanted.
        Builder(builder: (context) {
          final defs = withStray(setup.line, line.savedFields, 'line');
          if (defs.isEmpty) return const SizedBox.shrink();
          final filled = line.fields.filled(defs);
          return Padding(
            padding: const EdgeInsets.only(top: AP.s2),
            child: InvFold(
              card: false,
              title: l.invLineDetails,
              summary: filled == 0 ? null : l.invFilled(filled),
              initiallyOpen: filled > 0,
              children: [for (final f in defs) InvFieldInput(field: f, controller: line.fields.of(f.key), onChanged: () => setState(() => _error = null))],
            ),
          );
        }),
      ],
    ),
  );
}

/// "1 EUR = 4.0123 AED · CBUAE · 2026-12-14", as the website prints the rate under the totals.
String rateCaption(AppLocalizations l, String currency, Map fx) {
  final text = l.salesRateCaption(currency, '${fx['rateText'] ?? fx['rate']}', '${fx['asOf'] ?? fx['asOfDate']}');
  return fx['lastAvailable'] == true ? '$text · ${l.salesRateLastTable}' : text;
}

/// The live CBUAE rate for this currency and date, from the website's own rate route.
String _fxPath(String companyId, String currency, String date) => sharedBooks(companyId, 'fx?base=$currency&onDate=$date');

/// ISO 4217 decimals (JPY none, BHD three), for the AED preview the way the website converts.
int _exponent(String currency) => currency == 'JPY' ? 0 : currency == 'BHD' ? 3 : 2;

/// AED fils for an amount in the invoice currency at this rate, rounded half up.
int aedAtRate(int minor, String currency, String rateUnscaled, int scale) {
  final num = BigInt.from(minor) * BigInt.parse(rateUnscaled) * BigInt.from(100);
  final den = BigInt.from(10).pow(scale + _exponent(currency));
  final half = den ~/ BigInt.two;
  return ((num.isNegative ? num - half : num + half) ~/ den).toInt();
}

class _LiveAed extends ConsumerWidget {
  const _LiveAed({required this.companyId, required this.currency, required this.date, required this.minor});
  final String companyId;
  final String currency;
  final String date;
  final int minor;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rate = ref.watch(remoteProvider(_fxPath(companyId, currency, date)));
    return rate.when(
      data: (r) => r['rateUnscaled'] == null ? const Text('—') : Money(aedAtRate(minor, currency, '${r['rateUnscaled']}', (r['rateScale'] as num? ?? 8).toInt()), bold: true),
      loading: () => Text(context.l10n.salesRateLoading, style: TextStyle(color: AP.t3, fontSize: 13)),
      error: (_, _) => const Text('—'),
    );
  }
}

class _RateCaption extends ConsumerWidget {
  const _RateCaption({required this.companyId, required this.currency, required this.date});
  final String companyId;
  final String currency;
  final String date;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final rate = ref.watch(remoteProvider(_fxPath(companyId, currency, date))).value;
    final text = rate?['rateUnscaled'] == null
        ? l.salesRateUnavailable
        : rateCaption(l, currency, {
            'rateText': _rateText('${rate!['rateUnscaled']}', (rate['rateScale'] as num? ?? 8).toInt()),
            'asOf': rate['asOfDate'],
            'lastAvailable': rate['usedLastAvailable'] == true && rate['asOfDate'] != date,
          });
    return Padding(padding: const EdgeInsets.only(top: AP.s2), child: Text(text, style: TextStyle(color: AP.t3, fontSize: 12.5)));
  }
}

String _rateText(String unscaled, int scale) {
  final padded = unscaled.padLeft(scale + 1, '0');
  final whole = padded.substring(0, padded.length - scale);
  final frac = padded.substring(padded.length - scale).replaceAll(RegExp(r'0+$'), '');
  return frac.isEmpty ? whole : '$whole.$frac';
}
