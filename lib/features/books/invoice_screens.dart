import 'dart:convert';
import 'package:flutter/material.dart';
import '../../design/adaptive/date_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/adaptive/table.dart';
import '../../design/chrome.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import '../vi/vi_chat.dart' show newViId;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'forms.dart' show PickField, confirmFirst, plainAmount;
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
          return ApScroll(
            maxWidth: 1000,
            onRefresh: refresh,
            children: [
              if (data['canDraft'] == true) ...[
                ApButton(l.newInvoice, icon: TI.plus, onPressed: () => context.go('/books/invoices/new')),
                const SizedBox(height: AP.s4),
              ],
              if (invoices.isEmpty)
                ApMessage(title: l.noInvoices, body: l.noInvoicesBody, icon: TI.invoices)
              else
                Column(
                  children: [
                    for (final i in invoices)
                      ApRecord(
                        title: '${i['customer']}',
                        fields: [
                          (l.recNumber, Text('${i['number']}')),
                          (l.recDate, Text(dayText(context, i['issueDate']))),
                          (l.statusLabel, invoiceBadge(l, i['status'])),
                          (l.recTotal, Money(i['total'], bold: true)),
                        ],
                        onTap: () => context.go('/books/invoices/${i['id']}'),
                      ),
                  ],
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
                    if (i['status'] != 'saved') (l.stillOwed, i['remaining']),
                  ]
                : [
                    (l.netAmount, i['net']),
                    (l.vatLabel, i['tax']),
                    (l.totalAmount, i['total']),
                    if (i['status'] != 'saved') (l.stillOwed, i['remaining']),
                  ]),
            if (i['notes'] != null) ...[const SizedBox(height: AP.s3), Text('${i['notes']}', style: const TextStyle(color: AP.t2))],
            if (rowsOf(i['credits']).isNotEmpty) ...[
              ApSectionTitle(l.creditNote),
              CardList([
                for (final c in rowsOf(i['credits']))
                  ApRow(
                    title: '${c['number']}'.length < 30 ? '${c['number']}' : l.creditNote,
                    icon: TI.invoices,
                    trailing: Money(c['total'], bold: true),
                    onTap: () => savePdf(context, ref, company.id, '${c['id']}'),
                  ),
              ]),
            ],
            if (i['status'] != 'saved') ...[
              const SizedBox(height: AP.s4),
              // An invoice in another currency is settled on the website, where the rate is entered.
              if (i['canPost'] == true && i['currency'] == null && (i['remaining'] as num? ?? 0) > 0) ...[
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
                  ),
                ),
                const SizedBox(height: AP.s2),
              ],
              ApButton(l.savePdfLabel, icon: TI.documents, kind: BtnKind.secondary, onPressed: () => savePdf(context, ref, company.id, widget.id)),
              const SizedBox(height: AP.s2),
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
                  if (i['canPost'] == true && i['currency'] == null && i['discounted'] != true && (i['remaining'] as num? ?? 0) > 0) ...[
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
              Text(l.editOnWebsite, style: const TextStyle(color: AP.t2, fontSize: 13)),
            ],
            if (i['status'] == 'saved' && i['canPost'] == true) ...[
              const SizedBox(height: AP.s4),
              ApButton(l.issueInvoice, icon: TI.check, loading: _busy, onPressed: () => _issue(company.id)),
              const SizedBox(height: AP.s2),
              Text(l.savedNotIssued, style: const TextStyle(color: AP.t2, fontSize: 13)),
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
                  Text(label, style: const TextStyle(color: AP.t2)),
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

  int? get count => int.tryParse(quantity.text.trim());
  String? get amount => cleanPrice(price.text);
  bool get ready => description.text.trim().isNotEmpty && (count ?? 0) > 0 && amount != null;
  int get net => ready ? count! * filsOf(amount!) : 0;

  void dispose() {
    description.dispose();
    quantity.dispose();
    price.dispose();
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
  DateTime _date = DateTime.now();
  int _terms = 30;

  /// Set when the saved invoice is in another currency or has a discount: the server works out the amounts.
  bool _adjusted = false;
  String? _currency;
  String? _discountType;
  final _discountValue = TextEditingController();
  bool _busy = false;
  String? _error;

  /// The same invoice sent again is saved once.
  (String body, String key)? _sent;

  /// The revision being changed. Null until the saved invoice has been read.
  Object? _revision;

  void _fill(Json saved) {
    if (_revision != null) return;
    _revision = saved['revision'] ?? 0;
    _customer.text = '${saved['customer'] ?? ''}';
    _notes.text = '${saved['notes'] ?? ''}';
    _date = DateTime.tryParse('${saved['issueDate']}') ?? _date;
    _terms = (saved['termsDays'] as num?)?.toInt() ?? _terms;
    final form = saved['form'] as Map?;
    _adjusted = form != null;
    _currency = saved['currency'] as String?;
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
            ..vat = '${saved['vat'] ?? 'standard'}',
      ]);
  }

  @override
  void dispose() {
    _customer.dispose();
    _notes.dispose();
    _discountValue.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _save(Company company) async {
    if (_busy) return;
    final l = context.l10n;
    if (_customer.text.trim().isEmpty || !_lines.every((line) => line.ready)) {
      return setState(() => _error = l.invoiceIncomplete);
    }
    final body = <String, dynamic>{
      'customer': _customer.text.trim(),
      'issueDate': _date.toIso8601String().substring(0, 10),
      'termsDays': _terms,
      'notes': _notes.text.trim(),
      'lines': [
        for (final line in _lines)
          {'description': line.description.text.trim(), 'quantity': line.count, 'price': line.amount, 'vat': line.vat},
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
    context.go('/books/invoices/$id');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final net = _lines.fold(0, (sum, line) => sum + line.net);
    final vat = _lines.fold(0, (sum, line) => sum + vatOf(line.net, line.vat));
    void changed(String _) => setState(() => _error = null);
    Widget form(Company company) => ApScroll(
        maxWidth: 640,
        children: [
          ApCard(
            padding: const EdgeInsets.all(AP.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
          ApTextField(controller: _customer, onChanged: changed, decoration: InputDecoration(labelText: l.customerName)),
          // Names already on file, to pick rather than retype.
          Consumer(
            builder: (context, ref, _) {
              final saved = ref.watch(remoteProvider(sharedBooks(company.id, 'contacts?role=customer&limit=100'))).value;
              final typed = _customer.text.trim().toLowerCase();
              final matches = rowsOf(saved?['contacts'])
                  .where((c) => c['status'] != 'archived')
                  .map((c) => '${c['legalName']}')
                  .where((name) => name.toLowerCase().contains(typed) && name.toLowerCase() != typed)
                  .take(4);
              return Wrap(
                spacing: AP.s2,
                children: [
                  for (final name in matches) ActionChip(label: Text(name), onPressed: () => setState(() => _customer.text = name)),
                ],
              );
            },
          ),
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
                  ],
                  onChanged: (value) => _terms = value ?? _terms,
                ),
              ),
            ],
          ),
              ],
            ),
          ),
          for (var n = 0; n < _lines.length; n++) ...[
            const SizedBox(height: AP.s3),
            _lineCard(l, _lines[n], changed),
          ],
          const SizedBox(height: AP.s2),
          ApButton(l.addLine, icon: TI.plus, kind: BtnKind.ghost, onPressed: () => setState(() => _lines.add(_Line()))),
          const SizedBox(height: AP.s2),
          ApTextField(controller: _notes, minLines: 2, maxLines: 4, maxLength: 1000, decoration: InputDecoration(labelText: l.invoiceNotes, counterText: '')),
          if (_discountType != null) ...[
            const SizedBox(height: AP.s2),
            PickField<String>(label: l.discountLabel, value: _discountType, options: {'percent': l.discountPercent, 'amount': l.discountAmount}, onChanged: (v) => setState(() => _discountType = v)),
            ApTextField(
              controller: _discountValue,
              onChanged: changed,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: _discountType == 'percent' ? '${l.discountLabel} (%)' : '${l.discountLabel} (${_currency ?? 'AED'})'),
            ),
          ],
          // With a discount or another currency, the amounts are worked out when it is saved, as on the website.
          if (_adjusted)
            Padding(padding: const EdgeInsets.only(top: AP.s2), child: Text(l.amountsOnSave(_currency ?? 'AED'), style: const TextStyle(color: AP.t2, fontSize: 13)))
          else
            TotalsCard([(l.netAmount, net), (l.vatLabel, vat), (l.totalAmount, net + vat)]),
          if (_error != null) ...[const SizedBox(height: AP.s3), Text(_error!, style: const TextStyle(color: AP.neg))],
          const SizedBox(height: AP.s4),
          ApButton(widget.editId == null ? l.saveInvoice : l.saveChanges, icon: TI.check, loading: _busy, onPressed: () => _save(company)),
        ],
      );
    return CompanyPage(
      title: widget.editId == null ? l.newInvoice : l.editInvoice,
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

  Widget _lineCard(AppLocalizations l, _Line line, ValueChanged<String> changed) => ApCard(
    key: ObjectKey(line),
    padding: const EdgeInsets.all(AP.s3),
    child: Column(
      children: [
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
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: l.lineQuantity),
              ),
            ),
            const SizedBox(width: AP.s2),
            Expanded(
              child: ApTextField(
                controller: line.price,
                onChanged: changed,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: '${l.linePrice} (${_currency ?? 'AED'})'),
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
      ],
    ),
  );
}
