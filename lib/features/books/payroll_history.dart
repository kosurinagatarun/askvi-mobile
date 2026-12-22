import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'books_screens.dart';
import 'forms.dart' show confirmFirst;
import 'money.dart';
import 'payroll_overview.dart' show stampText;
import 'payroll_screens.dart' show monthText;
import 'sales_actions.dart' show fileSaverProvider;

TextStyle get _note => TextStyle(color: AP.t2, fontSize: 13);

/// The words and colour of a run's state, as the website's history and WPS pages show them.
ApBadge payStateBadge(AppLocalizations l, Object? state) => switch (state) {
  'calculated' => ApBadge(l.payStCalculated, kind: BadgeKind.info),
  'superseded' => ApBadge(l.payStSuperseded),
  'approved' => ApBadge(l.payStApproved, kind: BadgeKind.pos),
  'exported' => ApBadge(l.payStExported, kind: BadgeKind.info),
  'partially_paid' => ApBadge(l.payStPartly, kind: BadgeKind.warn),
  'reported_paid' => ApBadge(l.payStReported, kind: BadgeKind.info),
  'verified' => ApBadge(l.payStVerified, kind: BadgeKind.pos),
  'rejected' => ApBadge(l.payStRejected, kind: BadgeKind.neg),
  'correction_required' => ApBadge(l.payStCorrection, kind: BadgeKind.warn),
  _ => ApBadge(l.payStDraft, kind: BadgeKind.warn),
};

/// "Post to Books": brings every waiting payroll journal up to date. Payroll reviewers only (the server checks).
Future<void> postPayrollJournals(BuildContext context, WidgetRef ref, String companyId) async {
  final l = context.l10n;
  final done = await attempt(context, () => ref.read(workspaceProvider).post('/payroll/$companyId/journals', const {}));
  ref.invalidate(remoteProvider);
  if (done && context.mounted) toast(context, l.payHPostedToast);
}

/// One payroll journal: its lines, whether it balances, and the post button when it may be posted.
class PayrollJournalCard extends ConsumerWidget {
  const PayrollJournalCard(this.j, {super.key, required this.companyId});
  final Json j;
  final String companyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final badge = switch (j['status']) {
      'posted' => ApBadge(l.payHPosted, kind: BadgeKind.pos),
      'reversed' => ApBadge(l.payHReversed),
      _ => ApBadge(l.payHPrepared),
    };
    TableRow line(String a, String d, String c, {bool bold = false}) {
      final style = TextStyle(fontSize: 13, fontWeight: bold ? FontWeight.w600 : FontWeight.w400);
      return TableRow(children: [
        Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text(a, style: style)),
        Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text(d, style: style, textAlign: TextAlign.end, textDirection: TextDirection.ltr)),
        Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Text(c, style: style, textAlign: TextAlign.end, textDirection: TextDirection.ltr)),
      ]);
    }

    String amount(Object? fils) => (fils is num && fils != 0) ? money(fils, '').trim() : '';
    return Padding(
      padding: const EdgeInsets.only(bottom: AP.s2),
      child: ApCard(
        padding: const EdgeInsets.all(AP.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(children: [Expanded(child: Text('${j['description']}', style: const TextStyle(fontWeight: FontWeight.w600))), badge]),
            const SizedBox(height: 2),
            Text(
              joined([
                dayText(context, j['date']),
                j['source'] == 'accrual' ? l.payHAccrual : l.payHPayment,
                j['balanced'] == true ? l.payHBalanced : l.payHNotBalanced,
              ]),
              style: _note,
            ),
            const SizedBox(height: AP.s2),
            Table(
              columnWidths: const {0: FlexColumnWidth(3), 1: FlexColumnWidth(2), 2: FlexColumnWidth(2)},
              children: [
                line(l.accountLabel, l.payHDebit, l.payHCredit, bold: true),
                for (final row in rowsOf(j['lines'])) line('${row['account']}', amount(row['debit']), amount(row['credit'])),
                line(l.payHTotal, money(j['total'], '').trim(), money(j['total'], '').trim(), bold: true),
              ],
            ),
            if (j['waitingForPayment'] == true) ...[const SizedBox(height: AP.s2), Text(l.payHWaitingPayment, style: _note)],
            if (j['canPost'] == true) ...[
              const SizedBox(height: AP.s3),
              ApButton(l.payHPost, kind: BtnKind.secondary, icon: TI.books, onPressed: () => postPayrollJournals(context, ref, companyId)),
            ],
          ],
        ),
      ),
    );
  }
}

/// The website's Payroll history: run versions, journal & ledger, and the audit log.
class PayrollHistoryScreen extends ConsumerStatefulWidget {
  const PayrollHistoryScreen({super.key, this.initialTab = 0});
  final int initialTab;
  @override
  ConsumerState<PayrollHistoryScreen> createState() => _PayrollHistoryScreenState();
}

class _PayrollHistoryScreenState extends ConsumerState<PayrollHistoryScreen> {
  late int _tab = widget.initialTab;
  String? _saving;

  Future<void> _csv(String companyId, String kind) async {
    if (_saving != null) return;
    final l = context.l10n;
    setState(() => _saving = kind);
    var saved = false;
    final ok = await attempt(context, () async {
      // The same files and audit entry as the website's CSV buttons.
      final file = await ref.read(workspaceProvider).get('/payroll/$companyId/reports?export=$kind');
      saved = await ref.read(fileSaverProvider)('${file['fileName']}', base64Decode('${file['data']}'));
    });
    if (!mounted) return;
    setState(() => _saving = null);
    if (ok && saved) toast(context, l.fileSaved);
  }

  Future<void> _revise(String companyId, Json run) async {
    final l = context.l10n;
    final yes = await confirmFirst(context, title: l.reviseTitle, body: l.reviseBody, action: l.createRevision, icon: TI.payroll);
    if (!yes || !mounted) return;
    String? id;
    await attempt(context, () async => id = (await ref.read(workspaceProvider).post('/payroll/$companyId/runs/${run['id']}', {'action': 'revise'}))['id'] as String?);
    if (!mounted) return;
    ref.invalidate(remoteProvider);
    if (id != null) {
      toast(context, l.revisionCreated);
      context.go('/books/payroll/runs/$id');
    }
  }

  List<Widget> _runs(Json data, String companyId) {
    final l = context.l10n;
    final runs = rowsOf(data['runs']);
    return [
      if (runs.isEmpty)
        ApMessage(title: l.payHNoRuns, body: l.payHNoRunsBody, icon: TI.history)
      else
        for (final r in runs)
          ApRecord(
            title: monthText(context, r['period']),
            badge: payStateBadge(l, r['state']),
            fields: [
              (l.statusLabel, Text(joined([l.payHVersion(r['version'] as int? ?? 1), if (r['revision'] == true) l.payHRevision, if (r['replacedBy'] != null) l.payHReplacedBy(r['replacedBy'] as int)]))),
              if (r['employees'] != null) (l.employeesTitle, Text('${r['employees']}')),
              if (r['grossRegular'] != null) (l.payOvGrossRegular, Money(r['grossRegular'])),
              if (r['net'] != null) (l.netPay, Money(r['net'], bold: true)),
              if (r['approvedAt'] != null) (l.payHApproved, Text(joined([stampText(context, r['approvedAt']), r['approvedBy']]))),
            ],
            onTap: () => context.go('/books/payroll/runs/${r['id']}'),
          ),
      for (final r in runs.where((r) => r['canRevise'] == true)) ...[
        ApButton('${l.createRevision} · ${monthText(context, r['period'])}', icon: TI.refresh, kind: BtnKind.secondary, onPressed: () => _revise(companyId, r)),
        const SizedBox(height: AP.s2),
      ],
      const SizedBox(height: AP.s2),
      Row(children: [Icon(TI.lock, size: 15, color: AP.t3), const SizedBox(width: AP.s2), Expanded(child: Text(l.payHLockNote, style: _note))]),
    ];
  }

  List<Widget> _journals(Json data, String companyId) {
    final l = context.l10n;
    final journals = rowsOf(data['journals']);
    final ledger = rowsOf(data['ledger']);
    return [
      Text(l.payHJournalsHelp, style: _note),
      const SizedBox(height: AP.s3),
      ApButton(l.payHExportJournal, icon: TI.download, kind: BtnKind.secondary, loading: _saving == 'journal', onPressed: () => _csv(companyId, 'journal')),
      ApSectionTitle(l.payHJournals),
      if (journals.isEmpty)
        ApMessage(title: l.payHNoJournals, body: l.payHNoJournalsBody, icon: TI.books)
      else
        for (final j in journals) PayrollJournalCard(j, companyId: companyId),
      ApSectionTitle(l.payHLedger),
      Text(l.payHLedgerHelp, style: _note),
      const SizedBox(height: AP.s2),
      CardList([
        if (ledger.isEmpty) ApRow(title: l.payHLedgerEmpty),
        for (final row in ledger)
          ApRow(
            title: '${row['account']}',
            trailing: Text(
              switch ((row['balance'] as num?) ?? 0) {
                0 => '0.00',
                final n when n > 0 => l.payHDr(money(n, '').trim()),
                final n => l.payHCr(money(-n, '').trim()),
              },
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
      ]),
      const SizedBox(height: AP.s2),
      Text(l.payHLedgerNote, style: _note),
    ];
  }

  List<Widget> _audit(Json data, String companyId) {
    final l = context.l10n;
    final audit = rowsOf(data['audit']);
    return [
      ApButton(l.payHExportAudit, icon: TI.download, kind: BtnKind.secondary, loading: _saving == 'audit', onPressed: () => _csv(companyId, 'audit')),
      const SizedBox(height: AP.s3),
      if (audit.isEmpty)
        ApMessage(title: l.payOvActivityEmpty, body: l.payOvActivityEmptyBody, icon: TI.history)
      else
        CardList([
          for (final a in audit)
            ApRow(title: '${a['action']}', subtitle: joined([a['detail'], a['by'], stampText(context, a['at'])]), icon: TI.requests),
        ]),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BooksPage(
      title: l.payOvHistory,
      path: (id) => '/payroll/$id/history',
      build_: (context, data, companyId) {
        final tabs = [
          l.payHTabRuns(rowsOf(data['runs']).length),
          l.payHTabJournals(rowsOf(data['journals']).length),
          l.payHTabAudit(rowsOf(data['audit']).length),
        ];
        return [
          Text(l.payHLede, style: _note),
          const SizedBox(height: AP.s3),
          Wrap(
            spacing: AP.s2,
            runSpacing: AP.s2,
            children: [
              for (var i = 0; i < tabs.length; i++) ChoiceChip(label: Text(tabs[i]), selected: _tab == i, onSelected: (_) => setState(() => _tab = i)),
            ],
          ),
          const SizedBox(height: AP.s3),
          ...switch (_tab) {
            1 => _journals(data, companyId),
            2 => _audit(data, companyId),
            _ => _runs(data, companyId),
          },
        ];
      },
    );
  }
}
