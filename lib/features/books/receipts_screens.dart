import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/chrome.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/search_list.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/firm_access.dart';
import '../company/companies.dart';
import '../vi/vi_chat.dart' show newViId;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'forms.dart' show DateField, PickField, isoDay;
import 'invoice_details.dart' show showCustomerPicker;
import 'invoice_screens.dart' show TotalsCard;
import 'money.dart';
import 'sale_form.dart';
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

class ReceiptsScreen extends ConsumerWidget {
  const ReceiptsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return CompanyPage(
      title: l.rcptTitle,
      body: (company) => Remote(
        '/books/${company.id}/receipts',
        builder: (data, refresh) {
          final all = rowsOf(data['receipts']);
          return ApScroll(
            maxWidth: 1000,
            onRefresh: refresh,
            children: [
              if (data['canPost'] == true && canMake(company.firm, 'receipts')) ...[
                ApButton(l.rcptNew, icon: TI.plus, onPressed: () => context.go('/books/receipts/new')),
                const SizedBox(height: AP.s4),
              ],
              if (all.isEmpty)
                ApMessage(title: l.rcptEmpty, body: l.rcptEmptyBody, icon: TI.invoices)
              else
                SearchList(
                  rows: all,
                  capped: all.length >= 200,
                  text: (r) => '${r['customer']} ${r['number']} ${dayText(context, r['date'])} ${amountWords(r['total'])}',
                  filters: [
                    for (final m in _methods)
                      if (all.any((r) => r['method'] == m)) (_methodName(l, m), (r) => r['method'] == m),
                  ],
                  builder: (shown) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TotalsCard([(l.rcptTotalSum, shown.fold<num>(0, (sum, r) => sum + (r['total'] is num ? r['total'] as num : 0)))]),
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
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class NewReceiptScreen extends ConsumerStatefulWidget {
  const NewReceiptScreen({super.key});
  @override
  ConsumerState<NewReceiptScreen> createState() => _NewReceiptScreenState();
}

class _NewReceiptScreenState extends ConsumerState<NewReceiptScreen> {
  String _customer = '';
  Json? _customerRecord;
  final _notes = TextEditingController();
  final _lines = <SaleLine>[];
  DateTime _date = DateTime.now();
  String _currency = 'AED';
  String _method = 'cash';
  String? _account;
  bool _showNotes = false;
  bool _showCurrency = false;
  bool _busy = false;
  String? _error;

  /// The same receipt sent again is saved once.
  (String body, String key)? _sent;

  @override
  void dispose() {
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
    if (_customer.trim().isEmpty) return setState(() => _error = l.saleNeedCustomer);
    if (_lines.isEmpty) return setState(() => _error = l.saleNeedItem);
    if (!_lines.every((line) => line.ready)) return setState(() => _error = l.invoiceIncomplete);
    if (account == null) return setState(() => _error = l.rcptNoAccount);
    final body = <String, dynamic>{
      'customerName': _customer.trim(),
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
    return CompanyPage(
      title: l.rcptNew,
      body: (company) {
        final books = ref.watch(remoteProvider('/books/${company.id}')).value;
        final accounts = {for (final a in rowsOf(books?['bank'])) '${a['code']}': '${a['name']}'};
        final account = accounts.containsKey(_account) ? _account : accounts.keys.firstOrNull;
        // One step at a time: the customer first, then the products and the rest.
        final started = _customer.isNotEmpty || _lines.isNotEmpty;
        return FormFrame(
          foot: FormFoot(
            error: _error,
            total: _lines.isEmpty ? null : FootTotal(l.totalWithVat, saleAmount(net + vat, _currency, foot: true)),
            second: ApButton(l.lightSave, kind: BtnKind.secondary, onPressed: _busy ? null : () => _save(company, account, send: false)),
            main: ApButton(l.lightSaveSendEstimate, loading: _busy, onPressed: () => _save(company, account, send: true)),
          ),
          children: [
            CustomerCard(
              name: _customer,
              record: _customerRecord,
              onTap: () async {
                final picked = await showCustomerPicker(context, company.id, typed: true);
                if (picked == null || !mounted) return;
                setState(() {
                  _customer = '${picked['legalName']}';
                  _customerRecord = picked;
                  _error = null;
                });
              },
            ),
            if (started) ...[
              const SizedBox(height: AP.s3),
              ItemsCard(
                lines: _lines,
                currency: _currency,
                onAdd: () => _changed(addSaleLine(context, _lines, companyId: company.id, currency: _currency)),
                onOpen: (line) => _changed(editSaleLine(context, _lines, line, companyId: company.id, currency: _currency)),
                totals: [(l.netAmount, saleAmount(net, _currency)), (l.vatLabel, saleAmount(vat, _currency))],
              ),
              const SizedBox(height: AP.s3),
              SaleCard(
                title: l.saleReceiptDetails,
                value: l.saleReceived(dayText(context, isoDay(_date))),
                under: [
                  _methodName(l, _method),
                  if (account != null) l.saleInto(accounts[account]!) else if (books != null) l.rcptNoAccounts,
                ],
                onTap: () => _details(accounts, account),
              ),
            ],
            if (_currency != 'AED' || _showCurrency) ...[
              const SizedBox(height: AP.s3),
              PickField<String>(label: l.salesCurrency, value: _currency, options: {for (final c in bookCurrencies) c: c}, onChanged: (v) => setState(() => _currency = v)),
            ],
            if (_showNotes) ...[
              const SizedBox(height: AP.s3),
              ApTextField(controller: _notes, minLines: 2, maxLines: 4, maxLength: 1000, decoration: InputDecoration(labelText: l.invoiceNotes, counterText: '')),
            ],
            if (started && (!_showNotes || (_currency == 'AED' && !_showCurrency))) ...[
              ApSectionTitle(l.addIfNeeded),
              Wrap(
                spacing: AP.s2,
                children: [
                  if (!_showNotes) AddChip(l.notesShort, onTap: () => setState(() => _showNotes = true)),
                  if (_currency == 'AED' && !_showCurrency) AddChip(l.salesCurrency, onTap: () => setState(() => _showCurrency = true)),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  /// An item was added, changed or removed: the amounts follow.
  Future<void> _changed(Future<bool> work) async {
    if (await work && mounted) setState(() => _error = null);
  }

  /// The date, how it was paid and into which account, on a page of their own.
  Future<void> _details(Map<String, String> accounts, String? current) async {
    final l = context.l10n;
    var date = _date, method = _method;
    var account = current;
    final save = await showSaleDetails(
      context,
      title: l.saleReceiptDetails,
      fields: (context, set) => [
        DateField(label: l.dateLabel, value: date, onChanged: (d) => set(() => date = d)),
        PickField<String>(label: l.rcptMethod, value: method, options: {for (final m in _methods) m: _methodName(l, m)}, onChanged: (v) => set(() => method = v)),
        if (accounts.isEmpty)
          Text(l.rcptNoAccounts, style: TextStyle(color: AP.t2, fontSize: 13))
        else
          PickField<String>(label: l.paidInto, value: account, options: accounts, onChanged: (v) => set(() => account = v)),
      ],
    );
    if (!save || !mounted) return;
    setState(() {
      _date = date;
      _method = method;
      _account = account;
      _error = null;
    });
  }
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
