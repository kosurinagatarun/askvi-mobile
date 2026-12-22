import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/intake.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'books_screens.dart';
import 'forms.dart';
import 'invoice_screens.dart' show TotalsCard;
import 'money.dart';
import 'payroll_history.dart' show PayrollJournalCard, payStateBadge;
import 'payroll_overview.dart' show stampText;
import 'payroll_screens.dart' show monthText;
import 'sales_actions.dart' show fileSaverProvider;

TextStyle get _note => TextStyle(color: AP.t2, fontSize: 13);

/// The bank file and the record of who was paid, for one approved payroll.
class PaymentsScreen extends ConsumerWidget {
  const PaymentsScreen(this.runId, {super.key});
  final String runId;

  Future<void> _download(BuildContext context, WidgetRef ref, String companyId) async {
    final l = context.l10n;
    var saved = false;
    final ok = await attempt(context, () async {
      final file = await ref.read(workspaceProvider).post('/payroll/$companyId/runs/$runId/sif', const {});
      saved = await ref.read(fileSaverProvider)('${file['fileName']}', base64Decode('${file['data']}'));
    });
    if (ok && saved && context.mounted) toast(context, l.fileSaved);
  }

  /// A bank file in one of the company's own layouts.
  Future<void> _template(BuildContext context, WidgetRef ref, String companyId, String templateId) async {
    final l = context.l10n;
    var saved = false;
    final ok = await attempt(context, () async {
      final file = await ref.read(workspaceProvider).post('/payroll/$companyId/runs/$runId/template', {'templateId': templateId});
      saved = await ref.read(fileSaverProvider)('${file['fileName']}', base64Decode('${file['data']}'));
    });
    ref.invalidate(remoteProvider);
    if (ok && saved && context.mounted) toast(context, l.fileSaved);
  }

  Future<void> _review(BuildContext context, WidgetRef ref, String companyId, Json payment, bool verify) async {
    final l = context.l10n;
    var note = '';
    if (verify) {
      final yes = await confirmFirst(context, title: l.verifyTitle, body: l.verifyBody('${payment['reference']}', money(payment['amount'])), action: l.verifyLabel, icon: TI.error);
      if (!yes) return;
    } else {
      final reason = await showApSheet<String>(context, title: l.rejectLabel, builder: (_) => const _Reason());
      if (reason == null) return;
      note = reason;
    }
    if (!context.mounted) return;
    await attempt(context, () async {
      final done = await ref.read(workspaceProvider).post('/payroll/$companyId/runs/$runId/payments', {
        'action': verify ? 'verify' : 'reject',
        'paymentId': payment['id'],
        'note': note,
      });
      final problem = done['booksProblem'];
      if (problem is String && context.mounted) toast(context, '${l.notInBooks} $problem');
    });
    ref.invalidate(remoteProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return BooksPage(
      title: l.paymentsTitle,
      path: (id) => '/payroll/$id/runs/$runId/payments',
      build_: (context, data, companyId) {
        final employees = rowsOf(data['employees']);
        final waiting = employees.where((e) => e['status'] == 'unpaid' || e['status'] == 'failed').toList();
        final issues = rowsOf(data['issues']);
        final payments = rowsOf(data['payments']);
        final validation = data['validation'] is Map ? (data['validation'] as Map).cast<String, dynamic>() : null;
        final employer = data['employer'] is Map ? (data['employer'] as Map).cast<String, dynamic>() : const <String, dynamic>{};
        final templates = rowsOf(data['templates']);
        final journals = rowsOf(data['journals']);
        final audit = rowsOf(data['audit']);
        // The website's four steps: approved, awaiting payment confirmation, pending verification, paid and recorded.
        final state = data['state'];
        final rank = switch (state) {
          'verified' => 3,
          'reported_paid' || 'partially_paid' => 2,
          'exported' => 1,
          _ => 0,
        };
        final steps = [l.payStApproved, l.payStExported, state == 'partially_paid' ? l.payStPartly : l.payStReported, l.payStVerified];
        return [
          Text(l.noMoneyMoves, style: _note),
          const SizedBox(height: AP.s3),
          if (state != null) ...[
            ApCard(
              padding: const EdgeInsets.all(AP.s4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The badge drops under the month when both cannot fit.
                  Wrap(
                    spacing: AP.s2,
                    runSpacing: AP.s1,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [Text('${monthText(context, data['period'])} · v${data['version'] ?? 1}', style: const TextStyle(fontWeight: FontWeight.w600)), payStateBadge(l, state)],
                  ),
                  const SizedBox(height: 2),
                  Text(l.payWApprovedLine(dayText(context, data['due']), stampText(context, data['approvedAt']), '${data['approvedBy'] ?? '—'}'), style: _note),
                  const SizedBox(height: AP.s3),
                  for (var i = 0; i < steps.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Icon(i < rank ? TI.checkCircle : TI.hourglass, size: 16, color: i < rank ? AP.pos : i == rank ? AP.link : AP.t4),
                          const SizedBox(width: AP.s2),
                          Expanded(child: Text(steps[i], style: TextStyle(fontSize: 13.5, color: i <= rank ? AP.t1 : AP.t3, fontWeight: i == rank ? FontWeight.w600 : FontWeight.w400))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AP.s3),
          ],
          if (validation != null) ...[
            ApStats([
              (l.payWRecords, Text('${validation['records']} · ${validation['ok'] == true ? l.payWValid : l.payWNotValid}')),
              (l.payWFileTotal, Money(validation['fileTotal'], size: 22, weight: FontWeight.w600)),
              (l.payWMarkedPaid, Text(l.payWOf(data['paidCount'] as int? ?? 0, employees.length))),
              (l.payWPendingPayments, Text('${data['pending'] ?? 0}')),
            ]),
            const SizedBox(height: AP.s2),
            Text(l.payWFileTotalNote(money(validation['scrTotal']), money(validation['payrollNet'])), style: _note),
            const SizedBox(height: AP.s3),
          ],
          TotalsCard([(l.netPay, data['payable']), (l.recordedPaid, data['reported']), (l.checkedPaid, data['verified']), (l.stillToPay, data['unpaid'])]),
          ApSectionTitle(l.payWValidation),
          Text(l.payWEmployerLine('${employer['id'] ?? ''}'.isEmpty ? l.payWNotSet : '${employer['id']}', '${employer['routing'] ?? ''}'.isEmpty ? l.payWNotSet : '${employer['routing']}'), style: _note),
          if (validation != null) ...[
            const SizedBox(height: AP.s2),
            Text(validation['ok'] == true ? l.payWAllPassed : l.payWFixBefore, style: TextStyle(fontSize: 13, color: validation['ok'] == true ? AP.pos : AP.neg)),
          ],
          if (data['canExport'] == true) ...[
            const SizedBox(height: AP.s2),
            Text(data['exportedAt'] != null ? l.payWLastDownloaded(stampText(context, data['exportedAt'])) : l.payWNotDownloaded, style: _note),
          ],
          const SizedBox(height: AP.s2),
          Text(l.wpsTestOnly, style: _note),
          if (issues.isNotEmpty) ...[
            const SizedBox(height: AP.s2),
            CardList([
              for (final issue in issues)
                ApRow(title: '${issue['scope']}', subtitle: '${issue['message']}', icon: issue['level'] == 'error' ? TI.error : TI.help),
            ]),
          ],
          if (data['canDownload'] == true) ...[
            const SizedBox(height: AP.s3),
            ApButton(l.downloadWps, icon: TI.documents, kind: BtnKind.secondary, onPressed: () => _download(context, ref, companyId)),
          ],
          ApSectionTitle(l.payWVerification),
          CardList([
            ApRow(title: l.payWPendingPayments, trailing: Text('${data['pending'] ?? 0}')),
            ApRow(
              title: l.payWReview,
              trailing: Text(state == 'verified' ? l.payWComplete : (data['toReview'] as int? ?? 0) > 0 ? l.payWToReview(data['toReview'] as int) : '—'),
            ),
          ]),
          if (data['canExport'] == true) ...[
            const SizedBox(height: AP.s3),
            for (final t in templates) ...[
              ApButton(l.payWDownloadTemplate('${t['name']}'), icon: TI.download, kind: BtnKind.secondary, onPressed: () => _template(context, ref, companyId, '${t['id']}')),
              const SizedBox(height: AP.s2),
            ],
          ],
          ApSectionTitle(monthText(context, data['period'])),
          CardList([
            for (final e in employees)
              ApRow(
                title: '${e['name']}',
                icon: TI.customers,
                trailing: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Money(e['net'], bold: true),
                    const SizedBox(height: 2),
                    switch (e['status']) {
                      'verified' => ApBadge(l.checkedPaid, kind: BadgeKind.pos),
                      'reported' => ApBadge(l.recordedPaid, kind: BadgeKind.info),
                      'failed' => ApBadge(l.paymentFailed, kind: BadgeKind.neg),
                      _ => ApBadge(l.statusUnpaid, kind: BadgeKind.warn),
                    },
                  ],
                ),
              ),
          ]),
          if (data['canRecord'] == true && waiting.isNotEmpty) ...[
            const SizedBox(height: AP.s3),
            ApButton(
              l.recordPayment,
              icon: TI.plus,
              onPressed: () async {
                final added = await showApSheet<bool>(
                  context,
                  title: l.recordPayment,
                  builder: (_) => _Record(companyId: companyId, runId: runId, waiting: waiting, methods: rowsOf(data['methods'])),
                );
                if (added == true) ref.invalidate(remoteProvider);
              },
            ),
          ],
          if (payments.isNotEmpty) ApSectionTitle(l.paymentRecords),
          for (final p in payments) ...[
            ApCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Wraps rather than overflowing when text is large.
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: AP.s3,
                    children: [
                      Text('${p['reference']}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      Money(p['amount'], bold: true),
                    ],
                  ),
                  Text(joined([dayText(context, p['date']), p['method'], p['provider'], p['note']]), style: _note),
                  if (p['recordedBy'] != null) Text(l.payWRecordedBy('${p['recordedBy']}', stampText(context, p['recordedAt'])), style: _note),
                  if (p['reviewedBy'] != null) Text(l.payWReviewedBy('${p['reviewedBy']}', stampText(context, p['reviewedAt'])), style: _note),
                  if ('${p['notes'] ?? ''}'.isNotEmpty) Text(l.payWNotes('${p['notes']}'), style: _note),
                  if (p['proof'] != null)
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        icon: const Icon(TI.documents, size: 16),
                        label: Text('${l.viewProof} (${p['proof']})', overflow: TextOverflow.ellipsis),
                        // The link works for two minutes, as on the website.
                        onPressed: p['proofUrl'] == null ? null : () => ref.read(linkOpenerProvider)(Uri.parse('${p['proofUrl']}')),
                      ),
                    ),
                  const SizedBox(height: AP.s2),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: switch (p['status']) {
                      'verified' => ApBadge(l.checkedPaid, kind: BadgeKind.pos),
                      'rejected' => ApBadge(l.rejectedLabel, kind: BadgeKind.neg),
                      _ => ApBadge(l.waitingCheck, kind: BadgeKind.warn),
                    },
                  ),
                  if (p['status'] == 'reported' && data['canReview'] == true) ...[
                    const SizedBox(height: AP.s2),
                    if (p['mine'] == true)
                      Text(l.someoneElseChecks, style: _note)
                    else
                      Wrap(
                        spacing: AP.s2,
                        children: [
                          ApButton(l.verifyLabel, block: false, onPressed: () => _review(context, ref, companyId, p, true)),
                          ApButton(l.rejectLabel, block: false, kind: BtnKind.secondary, onPressed: () => _review(context, ref, companyId, p, false)),
                        ],
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AP.s2),
          ],
          if (data.containsKey('journals')) ...[
            ApSectionTitle(l.payWJournals),
            Text(l.payWJournalsHelp, style: _note),
            const SizedBox(height: AP.s2),
            if (journals.isEmpty) Text(l.payWNoJournals, style: _note),
            for (final j in journals) PayrollJournalCard(j, companyId: companyId),
          ],
          if (audit.isNotEmpty) ...[
            ApSectionTitle(l.payWAudit),
            Text(l.payWAuditHelp, style: _note),
            const SizedBox(height: AP.s2),
            CardList([
              for (final a in audit) ApRow(title: '${a['action']}', subtitle: joined([a['detail'], a['by'], stampText(context, a['at'])]), icon: TI.requests),
            ]),
          ],
        ];
      },
    );
  }
}

class _Reason extends StatefulWidget {
  const _Reason();
  @override
  State<_Reason> createState() => _ReasonState();
}

class _ReasonState extends State<_Reason> {
  final _text = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SheetForm(
      children: [
        ApTextField(controller: _text, maxLines: 2, decoration: InputDecoration(labelText: l.rejectReason)),
        if (_error != null) FormError(_error!),
        ApButton(l.rejectLabel, onPressed: () => _text.text.trim().isEmpty ? setState(() => _error = l.rejectReason) : Navigator.pop(context, _text.text.trim())),
      ],
    );
  }
}

class _Record extends ConsumerStatefulWidget {
  const _Record({required this.companyId, required this.runId, required this.waiting, required this.methods});
  final String companyId;
  final String runId;
  final List<Json> waiting;
  final List<Json> methods;
  @override
  ConsumerState<_Record> createState() => _RecordState();
}

class _RecordState extends ConsumerState<_Record> {
  final _provider = TextEditingController();
  final _reference = TextEditingController();
  final _amount = TextEditingController();
  late final Map<String, String> _marks = {for (final e in widget.waiting) '${e['id']}': 'paid'};
  late String _method = '${widget.methods.firstOrNull?['value'] ?? 'wps_bank'}';
  DateTime _date = DateTime.now();
  bool _differs = false;
  bool _declared = false;
  PickedDocument? _proof;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void dispose() {
    _provider.dispose();
    _reference.dispose();
    _amount.dispose();
    super.dispose();
  }

  /// The total of those marked paid.
  int get _expected => widget.waiting.where((e) => _marks['${e['id']}'] == 'paid').fold(0, (sum, e) => sum + (e['net'] as num).toInt());

  void _fill() => _amount.text = '${_expected ~/ 100}.${(_expected % 100).toString().padLeft(2, '0')}';

  static const _proofTypes = {'pdf': 'application/pdf', 'png': 'image/png', 'jpg': 'image/jpeg', 'jpeg': 'image/jpeg'};

  /// A payment confirmation from the bank: PDF, PNG or JPG, up to 5 MB.
  Future<void> _attach() async {
    final l = context.l10n;
    PickedDocument? file;
    await attempt(context, () async => file = await ref.read(licencePickerProvider).file());
    if (file == null || !mounted) return;
    final type = _proofTypes[file!.name.split('.').last.toLowerCase()];
    if (type == null) return setState(() => _error = l.proofTypes);
    if (file!.bytes.length > 5 * 1024 * 1024) return setState(() => _error = l.proofTooLarge);
    setState(() {
      _proof = file;
      _error = null;
    });
  }

  Future<void> _save() async {
    if (_busy) return;
    final l = context.l10n;
    final amount = cleanPrice(_amount.text);
    if (_marks.values.every((m) => m == 'none') || amount == null || _provider.text.trim().isEmpty || _reference.text.trim().isEmpty) {
      return setState(() => _error = l.paymentIncomplete);
    }
    if (!_declared) return setState(() => _error = l.declareFirst);
    if (filsOf(amount) != _expected && !_differs) return setState(() => _error = l.confirmDifferenceFirst);
    setState(() {
      _busy = true;
      _error = null;
    });
    final done = await attempt(
      context,
      () => ref.read(workspaceProvider).post('/payroll/${widget.companyId}/runs/${widget.runId}/payments', {
        'action': 'record',
        'paymentDate': isoDay(_date),
        'method': _method,
        'provider': _provider.text.trim(),
        'reference': _reference.text.trim(),
        'amount': amount,
        'marks': {
          for (final e in _marks.entries)
            if (e.value != 'none') e.key: e.value,
        },
        'confirmDifference': _differs,
        'declared': _declared,
        if (_proof != null)
          'proof': {'name': _proof!.name, 'type': _proofTypes[_proof!.name.split('.').last.toLowerCase()], 'data': base64Encode(_proof!.bytes)},
      }),
    );
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  Widget _tick(String label, bool value, ValueChanged<bool> set) => CheckboxListTile(
    contentPadding: EdgeInsets.zero,
    controlAffinity: ListTileControlAffinity.leading,
    title: Text(label),
    value: value,
    onChanged: (v) => setState(() => set(v ?? false)),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final amount = cleanPrice(_amount.text);
    return SheetForm(
      children: [
        for (final e in widget.waiting)
          PickField<String>(
            label: '${e['name']} · ${money(e['net'])}',
            value: _marks['${e['id']}'],
            options: {'paid': l.statusPaid, 'failed': l.paymentFailed, 'none': l.leaveOut},
            onChanged: (v) => setState(() {
              _marks['${e['id']}'] = v;
              _fill();
            }),
          ),
        DateField(label: l.dateLabel, value: _date, onChanged: (d) => setState(() => _date = d)),
        PickField<String>(
          label: l.payMethod,
          value: _method,
          options: {for (final m in widget.methods) '${m['value']}': '${m['label']}'},
          onChanged: (v) => setState(() => _method = v),
        ),
        ApTextField(controller: _provider, decoration: InputDecoration(labelText: l.bankOrExchange)),
        ApTextField(controller: _reference, decoration: InputDecoration(labelText: l.paymentReference)),
        ApTextField(
          controller: _amount,
          onChanged: (_) => setState(() => _error = null),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: '${l.amountPaid} (AED)'),
        ),
        ApButton(
          _proof == null ? l.attachProof : _proof!.name,
          icon: _proof == null ? TI.upload : TI.check,
          kind: BtnKind.secondary,
          onPressed: _attach,
        ),
        Text(l.proofOptional, style: _note),
        if (amount != null && filsOf(amount) != _expected) _tick(l.amountDiffers(money(_expected)), _differs, (v) => _differs = v),
        _tick(l.paymentDeclaration, _declared, (v) => _declared = v),
        Text(l.noMoneyMoves, style: _note),
        if (_error != null) FormError(_error!),
        ApButton(l.recordPayment, loading: _busy, onPressed: _save),
      ],
    );
  }
}
