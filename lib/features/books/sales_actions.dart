import '../../core/env.dart';
import 'pdf_cache.dart';
import 'open_period.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../design/icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart' show CardList, joined;
import '../workspace/workspace.dart';
import 'forms.dart';
import 'invoice_screens.dart' show TotalsCard;
import 'money.dart';

/// Puts a file where the person chooses. False means they backed out.
final fileSaverProvider = Provider<Future<bool> Function(String name, Uint8List bytes)>(
  (ref) => (name, bytes) async => await FilePicker.saveFile(fileName: name, bytes: bytes, mimeType: switch (name.toLowerCase().split('.').last) {
    'pdf' => 'application/pdf',
    'csv' => 'text/csv',
    'xlsx' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    _ => 'application/octet-stream',
  }) != null,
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
  Json? settlement,
}) async {
  final done = await showApSheet<bool>(
    context,
    title: context.l10n.recordPayment,
    // An invoice in another currency: the amount in that currency, the rate on the payment date and the AED received,
    // as the website's payment dialog (the books post the realised exchange gain or loss).
    builder: (_) => settlement != null
        ? _ForeignPayment(companyId: companyId, documentId: documentId, settlement: settlement)
        : _Payment(companyId: companyId, documentId: documentId, received: received, owed: owed),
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
      final period = await openPeriodOrAsk(context, workspace, widget.companyId);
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

class _ForeignPayment extends ConsumerStatefulWidget {
  const _ForeignPayment({required this.companyId, required this.documentId, required this.settlement});
  final String companyId;
  final String documentId;
  final Json settlement;
  @override
  ConsumerState<_ForeignPayment> createState() => _ForeignPaymentState();
}

class _ForeignPaymentState extends ConsumerState<_ForeignPayment> {
  late final String _currency = '${widget.settlement['currency']}';
  late final int _decimals = (widget.settlement['exponent'] as num?)?.toInt() ?? currencyDecimals(_currency);
  late final int _owedForeign = (widget.settlement['remainingForeign'] as num? ?? 0).toInt();
  late final int _owedHome = (widget.settlement['remainingHome'] as num? ?? 0).toInt();
  late final _amount = TextEditingController(text: plainIn(_owedForeign, _decimals));
  final _rate = TextEditingController();
  final _home = TextEditingController();
  final _once = OnceKey();
  DateTime _date = DateTime.now();
  String? _account;
  String? _error;
  bool _busy = false;
  /// The AED was typed (the bank's figure), so the rate follows it rather than the other way round.
  bool _homeTyped = false;
  String? _rateFor;

  @override
  void dispose() {
    _amount.dispose();
    _rate.dispose();
    _home.dispose();
    super.dispose();
  }

  /// The rate as 8-decimal units ("3.6725" → 367250000), or null.
  int? get _rateUnscaled {
    final m = RegExp(r'^(\d{1,6})(?:\.(\d{1,8}))?$').firstMatch(_rate.text.trim());
    if (m == null) return null;
    final v = int.parse(m.group(1)!) * 100000000 + int.parse((m.group(2) ?? '').padRight(8, '0'));
    return v > 0 ? v : null;
  }

  /// AED fils at the rate, rounded half up, the way the website converts.
  int? _homeAt(int foreign, int rate) {
    final num = BigInt.from(foreign) * BigInt.from(rate) * BigInt.from(100);
    final den = BigInt.from(10).pow(8 + _decimals);
    return ((num + den ~/ BigInt.two) ~/ den).toInt();
  }

  void _refreshHome() {
    if (_homeTyped) return;
    final foreign = minorOf(_amount.text, _decimals), rate = _rateUnscaled;
    _home.text = foreign == null || rate == null ? '' : plainAmount(_homeAt(foreign, rate)!);
  }

  /// The rate the typed AED gives (the website's "implied" rate).
  void _rateFromHome() {
    final foreign = minorOf(_amount.text, _decimals), home = statementLike(_home.text);
    if (foreign == null || foreign == 0 || home == null) return;
    final rate = (BigInt.from(home) * BigInt.from(10).pow(6 + _decimals) ~/ BigInt.from(foreign)).toInt();
    _rate.text = (rate / 100000000).toStringAsFixed(8).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }

  Future<void> _save(String? account) async {
    if (_busy) return;
    final l = context.l10n;
    final foreign = minorOf(_amount.text, _decimals);
    final home = statementLike(_home.text);
    final rate = _rateUnscaled;
    if (foreign == null || foreign <= 0 || foreign > _owedForeign) return setState(() => _error = l.paymentTooMuch('$_currency ${plainIn(_owedForeign, _decimals)}'));
    if (home == null || home <= 0 || rate == null) return setState(() => _error = l.salesFxEnterBoth);
    if (account == null) return setState(() => _error = l.chooseAccount);
    final body = <String, dynamic>{
      'op': 'post_payment',
      'confirmed': true,
      'appliesToDocumentId': widget.documentId,
      'entryDate': isoDay(_date),
      'direction': 'customer',
      'amountMinor': '$home',
      'cashAccountCode': account,
      'transactionAmountMinor': '$foreign',
      'homeReceivedMinor': '$home',
      'rateUnscaled': '$rate',
    };
    setState(() {
      _busy = true;
      _error = null;
    });
    final done = await attempt(context, () async {
      final workspace = ref.read(workspaceProvider);
      final period = await openPeriodOrAsk(context, workspace, widget.companyId);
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
    final bank = rowsOf(books?['bank']);
    final accounts = {for (final a in bank) '${a['code']}': joined([a['name'], if ('${a['currency'] ?? 'AED'}' != 'AED') a['currency']])};
    // An account kept in the invoice's currency comes first: it then records the amount received in that currency.
    final same = bank.where((a) => a['currency'] == _currency).map((a) => '${a['code']}').firstOrNull;
    final account = _account ?? same ?? accounts.keys.firstOrNull;
    // The live CBUAE rate for the payment date, as the website dialog fetches it.
    final day = isoDay(_date);
    final live = ref.watch(remoteProvider(sharedBooks(widget.companyId, 'fx?base=$_currency&onDate=$day'))).value;
    if (_rateFor != day && live?['rateUnscaled'] != null) {
      _rateFor = day;
      final unscaled = int.tryParse('${live!['rateUnscaled']}');
      if (unscaled != null) {
        _rate.text = (unscaled / 100000000).toStringAsFixed(8).replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
        _refreshHome();
      }
    }
    final foreign = minorOf(_amount.text, _decimals);
    final home = statementLike(_home.text);
    // The share of the AED still open that this payment clears; the rest of what the bank received is exchange gain or loss.
    final cleared = foreign == null || _owedForeign == 0 ? null : (foreign >= _owedForeign ? _owedHome : (_owedHome * foreign / _owedForeign).round());
    final fxDiff = cleared == null || home == null ? null : home - cleared;
    return SheetForm(
      children: [
        Text(l.salesFxBalance('$_currency ${plainIn(_owedForeign, _decimals)}', money(_owedHome)), style: const TextStyle(color: AP.t2)),
        ApTextField(
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {
            _homeTyped = false;
            _refreshHome();
          }),
          decoration: InputDecoration(labelText: '${l.amountLabel} ($_currency)'),
        ),
        DateField(label: l.dateLabel, value: _date, onChanged: (d) => setState(() => _date = d)),
        ApTextField(
          controller: _rate,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {
            _homeTyped = false;
            _refreshHome();
          }),
          decoration: InputDecoration(labelText: l.salesFxRate(_currency)),
        ),
        ApTextField(
          controller: _home,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {
            _homeTyped = true;
            _rateFromHome();
          }),
          decoration: InputDecoration(labelText: l.salesFxAedReceived),
        ),
        if (fxDiff != null && fxDiff != 0)
          Text(fxDiff > 0 ? l.salesFxGain(money(fxDiff)) : l.salesFxLoss(money(-fxDiff)), style: TextStyle(color: fxDiff > 0 ? AP.pos : AP.neg, fontSize: 13)),
        Text(foreign != null && foreign >= _owedForeign ? l.salesFxMarksPaid : l.salesFxStaysOpen(_currency), style: const TextStyle(color: AP.t3, fontSize: 12.5)),
        PickField<String>(label: l.paidInto, value: account, options: accounts, onChanged: (code) => setState(() => _account = code)),
        if (account != null && bank.any((a) => '${a['code']}' == account && a['currency'] == _currency))
          Text(l.salesFxKeptInAccount(_currency), style: const TextStyle(color: AP.t3, fontSize: 12.5)),
        if (_error != null) FormError(_error!),
        ApButton('${l.recordPayment} · $_currency ${_amount.text.trim()}', loading: _busy, onPressed: () => _save(account)),
      ],
    );
  }
}

/// A typed AED amount in fils ("18,388.69"), or null.
int? statementLike(String typed) {
  final price = cleanPrice(typed);
  return price == null ? null : filsOf(price);
}

/// The server draws the designed PDF in about 5 seconds and falls back to the plain one after about 30.
const pdfWait = Duration(seconds: 45);

/// Saves the PDF the server makes, the same one the email carries.
Future<void> savePdf(BuildContext context, WidgetRef ref, String companyId, String documentId) =>
    runPdf(context, ref, companyId, {'kind': 'document', 'id': documentId}, PdfAction.download);

/// Saves a quote as the company's designed PDF (the same as the website's Download PDF).
Future<void> saveQuotePdf(BuildContext context, WidgetRef ref, String companyId, String quoteId) =>
    runPdf(context, ref, companyId, {'kind': 'quote', 'id': quoteId}, PdfAction.download);

enum PdfAction { preview, download, share }

/// Opens a PDF in the phone's own viewer. Returns false when no app can show it.
final pdfOpenerProvider = Provider<Future<bool> Function(String name, Uint8List bytes)>(
  (ref) => (name, bytes) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${name.replaceAll(RegExp(r'[\\/:*?"<>|]+'), '-')}');
    await file.writeAsBytes(bytes, flush: true);
    final result = await OpenFilex.open(file.path, type: 'application/pdf');
    return result.type == ResultType.done;
  },
);

final pdfCacheProvider = Provider<PdfCache>((ref) {
  ref.watch(workspaceProvider);
  return PdfCache();
});

/// Fetch ahead of the tap only against a real server; the demo has nothing to wait for.
final pdfWarmProvider = Provider<bool>((ref) => Env.hasApi);

String _pdfKey(String companyId, Json which) => '$companyId/${which['kind']}/${which['id']}';

Future<Json> _fetchPdf(PdfCache cache, Workspace workspace, String companyId, Json which) =>
    cache.fetch(_pdfKey(companyId, which), () => workspace.post('/books/$companyId/pdf', which, wait: pdfWait));

/// Makes the designed PDF on the server ("Preparing" stays on screen meanwhile), then previews, saves or shares it.
Future<void> runPdf(BuildContext context, WidgetRef ref, String companyId, Json which, PdfAction action) async {
  final l = context.l10n;
  Json? file;
  final cache = ref.read(pdfCacheProvider);
  final workspace = ref.read(workspaceProvider);
  // Already here: open it at once, with nothing to wait for.
  final ready = cache.ready(_pdfKey(companyId, which));
  final navigator = Navigator.of(context, rootNavigator: true);
  var showing = !ready;
  if (!ready) {
  unawaited(
    showDialog<void>(
      context: context,
      useRootNavigator: true,
      barrierDismissible: false,
      builder: (_) => PopScope(canPop: false, child: _Preparing(l.salesPreparingPdf)),
    ).whenComplete(() => showing = false),
  );
  }
  final ok = await attempt(context, () async {
    file = await _fetchPdf(cache, workspace, companyId, which);
  });
  if (showing && navigator.mounted) navigator.pop();
  if (!ok || file == null || !context.mounted) return;
  final name = '${file!['fileName']}';
  final bytes = base64Decode('${file!['data']}');
  var done = false;
  await attempt(context, () async {
    done = await ref.read(switch (action) {
      PdfAction.preview => pdfOpenerProvider,
      PdfAction.download => fileSaverProvider,
      PdfAction.share => fileSharerProvider,
    })(name, bytes);
  });
  if (!context.mounted) return;
  if (action == PdfAction.preview && !done) toast(context, l.lightNoPdfViewer);
  if (action == PdfAction.download && done) toast(context, l.pdfSaved);
}

/// Preview, Download and Share for one saved invoice, estimate or credit note.
class PdfActions extends ConsumerStatefulWidget {
  const PdfActions({super.key, required this.companyId, required this.documentId, this.quote = false});
  final String companyId;
  final String documentId;
  final bool quote;

  @override
  ConsumerState<PdfActions> createState() => _PdfActionsState();
}

class _PdfActionsState extends ConsumerState<PdfActions> {
  Json get _which => {'kind': widget.quote ? 'quote' : 'document', 'id': widget.documentId};

  @override
  void initState() {
    super.initState();
    // Get the PDF ready while the person is still reading, so Preview opens at once.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !ref.read(pdfWarmProvider)) return;
      _fetchPdf(ref.read(pdfCacheProvider), ref.read(workspaceProvider), widget.companyId, _which).ignore();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final companyId = widget.companyId;
    final which = _which;
    // Icon over label, so Preview, Download and Share are never cut to "Pre…" on a narrow phone.
    Widget button(String label, IconData icon, PdfAction action) => Expanded(
      child: Material(
        color: Colors.white.withValues(alpha: 0.78),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: AP.line2)),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => runPdf(context, ref, companyId, which, action),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 22, color: AP.t1),
                const SizedBox(height: 4),
                Text(label, maxLines: 1, overflow: TextOverflow.visible, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: AP.t1)),
              ],
            ),
          ),
        ),
      ),
    );
    return Row(
      children: [
        button(l.lightPreview, TI.eye, PdfAction.preview),
        const SizedBox(width: AP.s2),
        button(l.lightDownload, TI.download, PdfAction.download),
        const SizedBox(width: AP.s2),
        button(l.lightShare, TI.share, PdfAction.share),
      ],
    );
  }
}

/// A credit note's three PDF actions, in a sheet.
Future<void> showPdfSheet(BuildContext context, {required String title, required String companyId, required String documentId}) =>
    showApSheet<void>(context, title: title, builder: (_) => SheetForm(children: [PdfActions(companyId: companyId, documentId: documentId)]));

class _Preparing extends StatelessWidget {
  const _Preparing(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: const Color(0xFFF4F4F1),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AP.rMomentXl)),
    child: Padding(
      padding: const EdgeInsets.all(AP.s5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4)),
          const SizedBox(width: AP.s4),
          Flexible(child: Text(text, style: const TextStyle(color: AP.t2, fontSize: 14.5, height: 1.4))),
        ],
      ),
    ),
  );
}

/// Emails an invoice or credit note, or a quote when [quote] is set. Returns whether it went.
Future<bool> showEmailSheet(BuildContext context, {required String companyId, required String documentId, String? to, String? number, String? company, bool quote = false}) async {
  final sent = await showApSheet<String>(
    context,
    title: context.l10n.emailDocument,
    builder: (_) => _Email(companyId: companyId, documentId: documentId, to: to, number: number, company: company, quote: quote),
  );
  if (sent != null && context.mounted) toast(context, context.l10n.emailSentTo(sent));
  return sent != null;
}

class _Email extends ConsumerStatefulWidget {
  const _Email({required this.companyId, required this.documentId, this.to, this.number, this.company, this.quote = false});
  final bool quote;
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
          sharedBooks(widget.companyId, widget.quote ? 'estimates/${widget.documentId}/send' : 'documents/${widget.documentId}/send'),
          {'to': to, 'message': _message.text.trim(), if (_subject != null && _subject!.text.trim().isNotEmpty) 'subject': _subject!.text.trim()},
          // The PDF is made before the email goes, which can take a while the first time.
          wait: pdfWait,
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
            controller: _subject ??= TextEditingController(
              text: widget.quote ? l.salesQuoteSubject(widget.number!, widget.company!) : l.emailSubject(widget.number!, widget.company!),
            ),
            decoration: InputDecoration(labelText: l.subjectLabel),
          ),
        ApTextField(controller: _message, maxLines: 3, decoration: InputDecoration(labelText: l.messageOptional)),
        if (widget.quote) Text(l.salesQuoteEmailNote, style: const TextStyle(color: AP.t2, fontSize: 13)),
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
  // A foreign-currency invoice is credited in its own currency (its net and VAT as shown on it).
  late final int _invoiceNet = ((widget.invoice['foreign'] is Map ? (widget.invoice['foreign'] as Map)['net'] : widget.invoice['net']) as num?)?.toInt() ?? 0;
  late final int _invoiceTax = ((widget.invoice['foreign'] is Map ? (widget.invoice['foreign'] as Map)['tax'] : widget.invoice['tax']) as num?)?.toInt() ?? 0;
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

  /// The invoice's own currency when it is not AED: the credit note is then made in it, at the invoice's rate.
  String? get _foreign => widget.invoice['foreign'] is Map ? widget.invoice['currency'] as String? : null;

  Future<void> _issueForeign() async {
    final l = context.l10n;
    final typed = cleanPrice(_amount.text);
    final net = typed == null ? null : filsOf(typed);
    final foreignNet = ((widget.invoice['foreign'] as Map)['net'] as num? ?? 0).toInt();
    if (net == null || net <= 0) return setState(() => _error = l.nothingToCredit);
    if (net > foreignNet) return setState(() => _error = l.creditTooMuch);
    final shown = '$_foreign ${plainAmount(net)}';
    if (!await confirmFirst(context, title: l.creditConfirmTitle, body: l.creditConfirmBody(shown), action: l.issueCreditNote, icon: TI.check)) return;
    if (!mounted) return;
    final body = <String, dynamic>{'invoiceId': widget.invoice['id'], 'net': typed, 'reason': _reason.text.trim()};
    setState(() {
      _busy = true;
      _error = null;
    });
    final done = await attempt(context, () => ref.read(workspaceProvider).post('/books/${widget.companyId}/credit-notes', {...body, 'key': _once.of(body)}));
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  Future<void> _issue() async {
    if (_busy) return;
    if (_foreign != null) return _issueForeign();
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
      final period = await openPeriodOrAsk(context, workspace, widget.companyId);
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
          decoration: InputDecoration(labelText: '${l.amountBeforeVat} (${_foreign ?? 'AED'})'),
        ),
        if (_foreign == null)
          TotalsCard([(l.vatLabel, _tax), (l.creditTotal, (_net ?? 0) + _tax)])
        else ...[
          TotalsCard([
            (l.vatLabel, Text(money(_tax, _foreign!), textDirection: TextDirection.ltr)),
            (l.creditTotal, Text(money((_net ?? 0) + _tax, _foreign!), textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w700))),
          ]),
          Text(l.salesFxCreditRate(_foreign!), style: const TextStyle(color: AP.t3, fontSize: 12.5)),
        ],
        if (_error != null) FormError(_error!),
        ApButton(l.issueCreditNote, loading: _busy, onPressed: _issue),
      ],
    );
  }
}
