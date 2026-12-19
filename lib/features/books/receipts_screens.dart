import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import '../../design/adaptive/date_sheet.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/chrome.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import '../vi/vi_chat.dart' show newViId;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'forms.dart' show PickField, isoDay;
import 'invoice_details.dart' show ProductPickField, productFill;
import 'invoice_screens.dart' show TotalsCard;
import 'money.dart';
import 'sales_actions.dart' show fileSaverProvider, fileSharerProvider, pdfWait, showEmailSheet;

const _methods = ['cash', 'card', 'bank_transfer', 'cheque'];

String _methodName(AppLocalizations l, Object? method) => switch (method) {
  'cash' => l.rcptMethodCash,
  'card' => l.rcptMethodCard,
  'bank_transfer' => l.rcptMethodBank,
  'cheque' => l.rcptMethodCheque,
  _ => '${method ?? ''}',
};

ApBadge _receiptBadge(AppLocalizations l, Object? status) => switch (status) {
  'void' || 'voided' => ApBadge('$status', kind: BadgeKind.neg),
  'paid' => ApBadge(l.statusPaid, kind: BadgeKind.pos),
  _ => ApBadge(l.statusSaved),
};

class ReceiptsScreen extends ConsumerStatefulWidget {
  const ReceiptsScreen({super.key});
  @override
  ConsumerState<ReceiptsScreen> createState() => _ReceiptsScreenState();
}

class _ReceiptsScreenState extends ConsumerState<ReceiptsScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CompanyPage(
      title: l.rcptTitle,
      body: (company) => Remote(
        '/books/${company.id}/receipts',
        builder: (data, refresh) {
          final all = rowsOf(data['receipts']);
          final q = _query.trim().toLowerCase();
          final shown = q.isEmpty ? all : all.where((r) => '${r['customer']} ${r['number']}'.toLowerCase().contains(q)).toList();
          final total = shown.fold<num>(0, (sum, r) => sum + (r['total'] is num ? r['total'] as num : 0));
          return ApScroll(
            maxWidth: 1000,
            onRefresh: refresh,
            children: [
              if (data['canPost'] == true) ...[
                ApButton(l.rcptNew, icon: TI.plus, onPressed: () => context.go('/books/receipts/new')),
                const SizedBox(height: AP.s4),
              ],
              if (all.isEmpty)
                ApMessage(title: l.rcptEmpty, body: l.rcptEmptyBody, icon: TI.invoices)
              else ...[
                ApTextField(
                  controller: _search,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(hintText: l.rcptSearchHint, prefixIcon: const Icon(TI.search, size: 20)),
                ),
                const SizedBox(height: AP.s3),
                if (shown.isEmpty)
                  Padding(padding: const EdgeInsets.only(top: AP.s4), child: ApMessage(title: l.rcptNoMatch, icon: TI.search))
                else ...[
                  TotalsCard([(l.rcptTotalSum, total)]),
                  const SizedBox(height: AP.s3),
                  for (final r in shown)
                    ApRecord(
                      title: '${r['customer']}',
                      fields: [
                        (l.recNumber, Text('${r['number']}')),
                        (l.recDate, Text(dayText(context, r['date']))),
                        (l.rcptMethod, Text(_methodName(l, r['method']))),
                        (l.recTotal, Money(r['total'], bold: true)),
                      ],
                      onTap: () => context.go('/books/receipts/${r['id']}'),
                    ),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _Line {
  final description = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final price = TextEditingController();
  String vat = 'standard';

  /// The saved product or service picked for this line (shown by name; the receipt keeps the description and price).
  String? productName;

  num? get typedQuantity {
    final text = cleanPrice(quantity.text);
    return text == null ? null : num.parse(text);
  }

  int? get count {
    final typed = typedQuantity;
    return typed != null && typed == typed.roundToDouble() ? typed.toInt() : null;
  }

  bool get fractional => typedQuantity != null && count == null;
  String? get amount => cleanPrice(price.text);
  bool get ready => description.text.trim().isNotEmpty && (count ?? 0) > 0 && amount != null;
  int get net => ready ? count! * filsOf(amount!) : 0;

  void dispose() {
    description.dispose();
    quantity.dispose();
    price.dispose();
  }
}

class NewReceiptScreen extends ConsumerStatefulWidget {
  const NewReceiptScreen({super.key});
  @override
  ConsumerState<NewReceiptScreen> createState() => _NewReceiptScreenState();
}

class _NewReceiptScreenState extends ConsumerState<NewReceiptScreen> {
  final _customer = TextEditingController();
  final _notes = TextEditingController();
  final _lines = [_Line()];
  DateTime _date = DateTime.now();
  String _currency = 'AED';
  String _method = 'cash';
  String? _account;
  bool _busy = false;
  String? _error;

  /// The same receipt sent again is saved once.
  (String body, String key)? _sent;

  @override
  void dispose() {
    _customer.dispose();
    _notes.dispose();
    for (final line in _lines) {
      line.dispose();
    }
    super.dispose();
  }

  Future<void> _save(Company company, String? account, {required bool send}) async {
    if (_busy) return;
    final l = context.l10n;
    if (_lines.any((line) => line.fractional)) return setState(() => _error = l.salesWholeQuantity);
    if (_customer.text.trim().isEmpty || !_lines.every((line) => line.ready)) return setState(() => _error = l.invoiceIncomplete);
    if (account == null) return setState(() => _error = l.rcptNoAccount);
    final body = <String, dynamic>{
      'customerName': _customer.text.trim(),
      'date': isoDay(_date),
      'paidInto': account,
      'method': _method,
      'notes': _notes.text.trim(),
      if (_currency != 'AED') 'currency': _currency,
      'lines': [
        for (final line in _lines) {'description': line.description.text.trim(), 'quantity': line.count, 'unitPrice': line.amount, 'vat': line.vat},
      ],
    };
    final text = jsonEncode(body);
    if (_sent?.$1 != text) _sent = (text, 'app-${newViId()}');
    setState(() {
      _busy = true;
      _error = null;
    });
    String? id;
    await attempt(context, () async {
      final saved = await ref.read(workspaceProvider).post('/books/${company.id}/receipts', {...body, 'key': _sent!.$2});
      id = saved['id'] as String?;
    });
    if (!mounted) return;
    if (id == null) return setState(() => _busy = false);
    ref.invalidate(remoteProvider);
    toast(context, l.rcptSaved);
    if (send) {
      await showEmailSheet(context, companyId: company.id, documentId: id!, number: null, company: company.name);
      if (!mounted) return;
    }
    context.go('/books/receipts/$id');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final net = _lines.fold(0, (sum, line) => sum + line.net);
    final vat = _lines.fold(0, (sum, line) => sum + vatOf(line.net, line.vat));
    void changed(String _) => setState(() => _error = null);
    return CompanyPage(
      title: l.rcptNew,
      body: (company) {
        final books = ref.watch(remoteProvider('/books/${company.id}')).value;
        final accounts = {for (final a in rowsOf(books?['bank'])) '${a['code']}': '${a['name']}'};
        final account = accounts.containsKey(_account) ? _account : accounts.keys.firstOrNull;
        return ApScroll(
          maxWidth: 640,
          children: [
            ApCard(
              padding: const EdgeInsets.all(AP.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ApTextField(controller: _customer, onChanged: changed, decoration: InputDecoration(labelText: l.customerName)),
                  Consumer(
                    builder: (context, ref, _) {
                      final saved = ref.watch(remoteProvider(sharedBooks(company.id, 'contacts?role=customer&limit=100'))).value;
                      final typed = _customer.text.trim().toLowerCase();
                      final matches = rowsOf(saved?['contacts'])
                          .where((c) => c['status'] != 'archived')
                          .map((c) => '${c['legalName']}')
                          .where((name) => name.toLowerCase().contains(typed) && name.toLowerCase() != typed)
                          .take(4);
                      return Wrap(spacing: AP.s2, children: [for (final name in matches) ActionChip(label: Text(name), onPressed: () => setState(() => _customer.text = name))]);
                    },
                  ),
                  const SizedBox(height: AP.s3),
                  ApButton(
                    dayText(context, _date.toIso8601String()),
                    icon: TI.calendar,
                    kind: BtnKind.secondary,
                    onPressed: () async {
                      final now = DateTime.now();
                      final picked = await showApDatePicker(context: context, initialDate: _date, firstDate: DateTime(now.year - 1), lastDate: DateTime(now.year + 1));
                      if (picked != null) setState(() => _date = picked);
                    },
                  ),
                  const SizedBox(height: AP.s3),
                  PickField<String>(label: l.salesCurrency, value: _currency, options: {for (final c in bookCurrencies) c: c}, onChanged: (v) => setState(() => _currency = v)),
                  const SizedBox(height: AP.s3),
                  if (accounts.isEmpty && books != null)
                    Text(l.rcptNoAccounts, style: const TextStyle(color: AP.t2, fontSize: 13))
                  else
                    PickField<String>(label: l.paidInto, value: account, options: accounts, onChanged: (v) => setState(() => _account = v)),
                  const SizedBox(height: AP.s3),
                  PickField<String>(label: l.rcptMethod, value: _method, options: {for (final m in _methods) m: _methodName(l, m)}, onChanged: (v) => setState(() => _method = v)),
                ],
              ),
            ),
            for (var n = 0; n < _lines.length; n++) ...[const SizedBox(height: AP.s3), _lineCard(l, _lines[n], changed)],
            const SizedBox(height: AP.s2),
            ApButton(l.addLine, icon: TI.plus, kind: BtnKind.ghost, onPressed: () => setState(() => _lines.add(_Line()))),
            const SizedBox(height: AP.s2),
            ApTextField(controller: _notes, minLines: 2, maxLines: 4, maxLength: 1000, decoration: InputDecoration(labelText: l.invoiceNotes, counterText: '')),
            const SizedBox(height: AP.s2),
            TotalsCard([
              (l.netAmount, _in(net)),
              (l.vatLabel, _in(vat)),
              (l.totalAmount, _in(net + vat)),
            ]),
            if (_error != null) ...[const SizedBox(height: AP.s3), Text(_error!, style: const TextStyle(color: AP.neg))],
            const SizedBox(height: AP.s4),
            ApButton(l.rcptSaveSend, icon: TI.send, loading: _busy, onPressed: () => _save(company, account, send: true)),
            const SizedBox(height: AP.s2),
            ApButton(l.rcptSave, icon: TI.check, kind: BtnKind.secondary, loading: _busy, onPressed: () => _save(company, account, send: false)),
          ],
        );
      },
    );
  }

  Widget _in(int fils) => _currency == 'AED' ? Money(fils, bold: true) : Text(money(fils, _currency), textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w700));

  Widget _lineCard(AppLocalizations l, _Line line, ValueChanged<String> changed) => ApCard(
    key: ObjectKey(line),
    padding: const EdgeInsets.all(AP.s3),
    child: Column(
      children: [
        ProductPickField(
          companyId: ref.read(currentCompanyProvider)!.id,
          name: line.productName,
          onPicked: (item) {
            final fill = productFill(item);
            setState(() {
              line.productName = fill.name;
              line.description.text = fill.description;
              if (fill.price.isNotEmpty) line.price.text = fill.price;
              line.vat = fill.vat;
              _error = null;
            });
          },
          onClear: () => setState(() => line.productName = null),
        ),
        const SizedBox(height: AP.s2),
        ApTextField(controller: line.description, onChanged: changed, maxLength: 500, decoration: InputDecoration(labelText: l.lineDescription, counterText: '')),
        const SizedBox(height: AP.s2),
        Row(
          children: [
            SizedBox(
              width: 88,
              child: ApTextField(controller: line.quantity, onChanged: changed, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: l.lineQuantity)),
            ),
            const SizedBox(width: AP.s2),
            Expanded(
              child: ApTextField(controller: line.price, onChanged: changed, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: InputDecoration(labelText: '${l.linePrice} ($_currency)')),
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

enum _PdfUse { preview, download, share }

class ReceiptScreen extends ConsumerStatefulWidget {
  const ReceiptScreen(this.id, {super.key});
  final String id;
  @override
  ConsumerState<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends ConsumerState<ReceiptScreen> {
  bool _busy = false;

  /// Asks the server for the receipt's designed PDF (the same call invoices use), then previews, saves or shares it.
  Future<void> _pdf(String companyId, _PdfUse use) async {
    if (_busy) return;
    final l = context.l10n;
    setState(() => _busy = true);
    Json? file;
    final ok = await attempt(context, () async {
      file = await ref.read(workspaceProvider).post('/books/$companyId/pdf', {'kind': 'document', 'id': widget.id}, wait: pdfWait);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok || file == null) return;
    final name = '${file!['fileName']}';
    final bytes = base64Decode('${file!['data']}');
    await attempt(context, () async {
      switch (use) {
        case _PdfUse.download:
          if (await ref.read(fileSaverProvider)(name, bytes) && mounted) toast(context, l.pdfSaved);
        case _PdfUse.share:
          await ref.read(fileSharerProvider)(name, bytes);
        case _PdfUse.preview:
          final dir = await getTemporaryDirectory();
          final path = '${dir.path}/${name.replaceAll(RegExp(r'[\\/:*?"<>|]+'), '-')}';
          await File(path).writeAsBytes(bytes, flush: true);
          // The phone's own viewer; when it has none, the share sheet still lets the person open it.
          if (!await ref.read(linkOpenerProvider)(Uri.file(path))) await ref.read(fileSharerProvider)(name, bytes);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CompanyPage(
      title: l.rcptViewTitle,
      body: (company) => Remote(
        '/books/${company.id}/receipts',
        builder: (data, refresh) {
          final r = rowsOf(data['receipts']).where((row) => '${row['id']}' == widget.id).firstOrNull;
          if (r == null) return ApMessage(title: l.rcptViewTitle, icon: TI.invoices, action: l.rcptTitle, onAction: () => context.go('/books/receipts'));
          return ApScroll(
            maxWidth: 860,
            onRefresh: refresh,
            children: [
              ApHero(
                title: '${r['number'] ?? l.rcptViewTitle}',
                badge: _receiptBadge(l, r['status']),
                sub: joined(['${r['customer']}', dayText(context, r['date']), if (r['method'] != null) _methodName(l, r['method'])]),
              ),
              const SizedBox(height: AP.s3),
              TotalsCard([(l.totalAmount, r['total'])]),
              const SizedBox(height: AP.s4),
              ApButton(l.rcptPreview, icon: TI.documents, loading: _busy, onPressed: () => _pdf(company.id, _PdfUse.preview)),
              const SizedBox(height: AP.s2),
              Row(
                children: [
                  Expanded(child: ApButton(l.savePdfLabel, icon: TI.download, kind: BtnKind.secondary, onPressed: _busy ? null : () => _pdf(company.id, _PdfUse.download))),
                  const SizedBox(width: AP.s2),
                  Expanded(child: ApButton(l.rcptShare, icon: TI.externalLink, kind: BtnKind.secondary, onPressed: _busy ? null : () => _pdf(company.id, _PdfUse.share))),
                ],
              ),
              const SizedBox(height: AP.s2),
              ApButton(
                l.emailDocument,
                icon: TI.mail,
                kind: BtnKind.secondary,
                onPressed: () => showEmailSheet(context, companyId: company.id, documentId: widget.id, number: r['number'] as String?, company: company.name),
              ),
            ],
          );
        },
      ),
    );
  }
}
