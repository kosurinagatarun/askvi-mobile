import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../design/icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart' show CardList;
import '../workspace/workspace.dart';
import 'forms.dart';
import 'invoice_screens.dart' show TotalsCard;
import 'money.dart';

/// Puts a file where the person chooses. False means they backed out.
final fileSaverProvider = Provider<Future<bool> Function(String name, Uint8List bytes)>(
  (ref) => (name, bytes) async => await FilePicker.saveFile(fileName: name, bytes: bytes, mimeType: name.toLowerCase().endsWith('.pdf') ? 'application/pdf' : 'application/octet-stream') != null,
);

/// Hands a file to the phone's share sheet. False means nothing was shared.
final fileSharerProvider = Provider<Future<bool> Function(String name, Uint8List bytes)>(
  (ref) => (name, bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${name.replaceAll(RegExp(r'[\\/:*?"<>|]+'), '-')}');
    await file.writeAsBytes(bytes, flush: true);
    final result = await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    return result.status != ShareResultStatus.dismissed;
  },
);

/// Money received on an invoice, or paid on a bill.
Future<void> showPaymentSheet(
  BuildContext context,
  WidgetRef ref, {
  required String companyId,
  required String documentId,
  required bool received,
  required int owed,
}) async {
  final done = await showApSheet<bool>(
    context,
    title: context.l10n.recordPayment,
    builder: (_) => _Payment(companyId: companyId, documentId: documentId, received: received, owed: owed),
  );
  if (done == true) ref.invalidate(remoteProvider);
}

class _Payment extends ConsumerStatefulWidget {
  const _Payment({required this.companyId, required this.documentId, required this.received, required this.owed});
  final String companyId;
  final String documentId;
  final bool received;
  final int owed;
  @override
  ConsumerState<_Payment> createState() => _PaymentState();
}

class _PaymentState extends ConsumerState<_Payment> {
  late final _amount = TextEditingController(text: '${widget.owed ~/ 100}.${(widget.owed % 100).toString().padLeft(2, '0')}');
  final _once = OnceKey();
  DateTime _date = DateTime.now();
  String? _account;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save(String? account) async {
    if (_busy) return;
    final l = context.l10n;
    final amount = cleanPrice(_amount.text);
    final fils = amount == null ? 0 : filsOf(amount);
    if (fils <= 0 || fils > widget.owed) return setState(() => _error = l.paymentTooMuch(money(widget.owed)));
    if (account == null) return setState(() => _error = l.chooseAccount);
    final body = <String, dynamic>{
      'op': 'post_payment',
      'confirmed': true,
      'appliesToDocumentId': widget.documentId,
      'entryDate': isoDay(_date),
      'direction': widget.received ? 'customer' : 'supplier',
      'amountMinor': '$fils',
      'cashAccountCode': account,
    };
    setState(() {
      _busy = true;
      _error = null;
    });
    final done = await attempt(context, () async {
      final workspace = ref.read(workspaceProvider);
      final period = await openPeriodId(workspace, widget.companyId, l.noOpenPeriod);
      await workspace.post(sharedBooks(widget.companyId, 'journals'), {...body, 'periodId': period, 'idempotencyKey': _once.of(body)});
    });
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final books = ref.watch(remoteProvider('/books/${widget.companyId}')).value;
    final accounts = {for (final a in rowsOf(books?['bank'])) '${a['code']}': '${a['name']}'};
    final account = _account ?? accounts.keys.firstOrNull;
    return SheetForm(
      children: [
        ApTextField(
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: '${l.amountLabel} (AED)'),
        ),
        DateField(label: l.dateLabel, value: _date, onChanged: (d) => setState(() => _date = d)),
        PickField<String>(
          label: widget.received ? l.paidInto : l.paidFrom,
          value: account,
          options: accounts,
          onChanged: (code) => setState(() => _account = code),
        ),
        Text(l.paymentOnlyRecords, style: const TextStyle(color: AP.t2, fontSize: 13)),
        if (_error != null) FormError(_error!),
        ApButton(l.recordPayment, loading: _busy, onPressed: () => _save(account)),
      ],
    );
  }
}

/// Saves the PDF the server makes, the same one the email carries.
Future<void> savePdf(BuildContext context, WidgetRef ref, String companyId, String documentId) async {
  final l = context.l10n;
  var saved = false;
  final ok = await attempt(context, () async {
    final file = await ref.read(workspaceProvider).get(sharedBooks(companyId, 'documents/$documentId/pdf'));
    saved = await ref.read(fileSaverProvider)('${file['fileName']}', base64Decode('${file['data']}'));
  });
  if (ok && saved && context.mounted) toast(context, l.pdfSaved);
}

/// Saves a quote as the company's designed PDF (the same as the website's Download PDF).
Future<void> saveQuotePdf(BuildContext context, WidgetRef ref, String companyId, String quoteId) async {
  final l = context.l10n;
  var saved = false;
  final ok = await attempt(context, () async {
    final file = await ref.read(workspaceProvider).get(sharedBooks(companyId, 'estimates/$quoteId/pdf'));
    saved = await ref.read(fileSaverProvider)('${file['fileName']}', base64Decode('${file['data']}'));
  });
  if (ok && saved && context.mounted) toast(context, l.pdfSaved);
}

Future<void> showEmailSheet(BuildContext context, {required String companyId, required String documentId, String? to, String? number, String? company}) async {
  final sent = await showApSheet<String>(
    context,
    title: context.l10n.emailDocument,
    builder: (_) => _Email(companyId: companyId, documentId: documentId, to: to, number: number, company: company),
  );
  if (sent != null && context.mounted) toast(context, context.l10n.emailSentTo(sent));
}

class _Email extends ConsumerStatefulWidget {
  const _Email({required this.companyId, required this.documentId, this.to, this.number, this.company});
  final String? number;
  final String? company;
  final String companyId;
  final String documentId;
  final String? to;
  @override
  ConsumerState<_Email> createState() => _EmailState();
}

class _EmailState extends ConsumerState<_Email> {
  late final _to = TextEditingController(text: widget.to ?? '');
  final _message = TextEditingController();
  TextEditingController? _subject;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _subject?.dispose();
    _to.dispose();
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy) return;
    final to = _to.text.trim();
    if (!RegExp(r'^[^\s@,;]+@[^\s@,;]+\.[^\s@,;]+$').hasMatch(to)) return setState(() => _error = context.l10n.enterEmail);
    setState(() {
      _busy = true;
      _error = null;
    });
    final done = await attempt(context, () async {
      try {
        await ref.read(workspaceProvider).post(
          sharedBooks(widget.companyId, 'documents/${widget.documentId}/send'),
          {'to': to, 'message': _message.text.trim(), if (_subject != null && _subject!.text.trim().isNotEmpty) 'subject': _subject!.text.trim()},
          wait: const Duration(seconds: 60),
        );
      } on ApiException catch (e) {
        // The server says why mail could not go, which is worth showing.
        if (e.code?.contains(' ') ?? false) throw ApiException(ApiError.rejected, code: e.code);
        rethrow;
      }
    });
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(to);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SheetForm(
      children: [
        ApTextField(
          controller: _to,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(labelText: l.emailLabel),
        ),
        if (widget.number != null && widget.company != null)
          ApTextField(
            controller: _subject ??= TextEditingController(text: l.emailSubject(widget.number!, widget.company!)),
            decoration: InputDecoration(labelText: l.subjectLabel),
          ),
        ApTextField(controller: _message, maxLines: 3, decoration: InputDecoration(labelText: l.messageOptional)),
        if (widget.number != null)
          CardList([ApRow(title: '${widget.number!.replaceAll(RegExp(r'[\\/:*?"<>|]+'), '-')}.pdf', subtitle: l.attachedLabel, icon: TI.documents)]),
        if (_error != null) FormError(_error!),
        ApButton(l.sendEmail, loading: _busy, onPressed: _send),
      ],
    );
  }
}

/// A credit note against an issued invoice: choose how many of each line to give back.
Future<void> showCreditSheet(BuildContext context, WidgetRef ref, {required String companyId, required Json invoice}) async {
  final done = await showApSheet<bool>(
    context,
    title: context.l10n.creditNote,
    builder: (_) => _Credit(companyId: companyId, invoice: invoice),
  );
  if (done == true) ref.invalidate(remoteProvider);
}

class _Credit extends ConsumerStatefulWidget {
  const _Credit({required this.companyId, required this.invoice});
  final String companyId;
  final Json invoice;
  @override
  ConsumerState<_Credit> createState() => _CreditState();
}

class _CreditState extends ConsumerState<_Credit> {
  late final _lines = rowsOf(widget.invoice['lines']);
  late final int _invoiceNet = (widget.invoice['net'] as num?)?.toInt() ?? 0;
  late final int _invoiceTax = (widget.invoice['tax'] as num?)?.toInt() ?? 0;
  late final _amount = TextEditingController(text: (_invoiceNet / 100).toStringAsFixed(2));
  final _once = OnceKey();
  final _reason = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _reason.dispose();
    _amount.dispose();
    super.dispose();
  }

  /// The typed amount before VAT, in fils; null when it is not a usable number.
  int? get _net {
    final typed = cleanPrice(_amount.text);
    final fils = typed == null ? null : filsOf(typed);
    return fils == null || fils <= 0 ? null : fils;
  }

  /// VAT at the same share of the amount as on the invoice itself.
  int get _tax => _invoiceNet <= 0 ? 0 : ((_net ?? 0) * _invoiceTax / _invoiceNet).round();

  /// One line for the credited amount, with the invoice's own VAT treatment when every line has the same one.
  List<Map<String, Object?>> get _chosen {
    final net = _net;
    if (net == null) return const [];
    final treatments = {for (final line in _lines) line['vat']};
    return [
      {
        'description': _reason.text.trim().isEmpty ? widget.invoice['number'] ?? 'Credit note' : _reason.text.trim(),
        'quantity': 1,
        'unitMinor': net,
        'taxMinor': _tax,
        if (treatments.length == 1 && treatments.first != null) 'vat': treatments.first,
      },
    ];
  }

  Future<void> _issue() async {
    if (_busy) return;
    final l = context.l10n;
    final lines = _chosen;
    final net = _net;
    if (lines.isEmpty || net == null) return setState(() => _error = l.nothingToCredit);
    if (net > _invoiceNet) return setState(() => _error = l.creditTooMuch);
    if (!await confirmFirst(context, title: l.creditConfirmTitle, body: l.creditConfirmBody(money(net + _tax)), action: l.issueCreditNote, icon: TI.check)) {
      return;
    }
    if (!mounted) return;
    final payload = <String, dynamic>{
      'schemaVersion': 1,
      'issueDate': isoDay(DateTime.now()),
      'currency': 'AED',
      'counterpartyName': widget.invoice['customer'],
      'lines': lines,
      'netMinor': net,
      'taxMinor': _tax,
      'grossMinor': net + _tax,
      'referencedDocumentId': widget.invoice['id'],
      // Why it was issued: kept on the credit note and shown on its copy.
      if (_reason.text.trim().isNotEmpty) 'details': {'notes': _reason.text.trim()},
    };
    setState(() {
      _busy = true;
      _error = null;
    });
    final done = await attempt(context, () async {
      final workspace = ref.read(workspaceProvider);
      final key = _once.of(payload);
      final period = await openPeriodId(workspace, widget.companyId, l.noOpenPeriod);
      final draft = await workspace.post(sharedBooks(widget.companyId, 'documents/drafts'), {
        'apiVersion': 'v1',
        'documentKind': 'credit_note',
        'idempotencyKey': key,
        'payload': payload,
      });
      await workspace.post(sharedBooks(widget.companyId, 'journals'), {
        'op': 'post_document',
        'confirmed': true,
        'documentId': draft['documentId'],
        'periodId': period,
        'idempotencyKey': 'app-issue-${draft['documentId']}',
      });
    });
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SheetForm(
      children: [
        ApTextField(controller: _reason, maxLength: 200, decoration: InputDecoration(labelText: l.creditReason, counterText: '')),
        ApTextField(
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() => _error = null),
          decoration: InputDecoration(labelText: '${l.amountBeforeVat} (AED)'),
        ),
        TotalsCard([(l.vatLabel, _tax), (l.creditTotal, (_net ?? 0) + _tax)]),
        if (_error != null) FormError(_error!),
        ApButton(l.issueCreditNote, loading: _busy, onPressed: _issue),
      ],
    );
  }
}
