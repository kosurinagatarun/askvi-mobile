import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'forms.dart';
import 'invoice_screens.dart' show TotalsCard;
import 'money.dart';
import 'payroll_screens.dart' show monthText;
import 'sales_actions.dart' show fileSaverProvider;

const _note = TextStyle(color: AP.t2, fontSize: 13);

/// The website's "Payslips and reports": one payroll's summary, the variance against another, and the CSV files.
class PayrollReportsScreen extends StatelessWidget {
  const PayrollReportsScreen({super.key});
  @override
  Widget build(BuildContext context) => CompanyPage(
    title: context.l10n.navPayrollReports,
    body: (company) => _Reports(companyId: company.id),
  );
}

class _Reports extends ConsumerStatefulWidget {
  const _Reports({required this.companyId});
  final String companyId;
  @override
  ConsumerState<_Reports> createState() => _ReportsState();
}

class _ReportsState extends ConsumerState<_Reports> {
  String? _runId;
  // '' means "None"; null lets the server pick the previous month, as the website does.
  String? _compareId;
  String? _downloading;

  String get _path {
    final query = {'runId': ?_runId, 'compareId': ?_compareId};
    final base = '/payroll/${widget.companyId}/reports';
    return query.isEmpty ? base : '$base?${Uri(queryParameters: query).query}';
  }

  Future<void> _export(Json data, String kind) async {
    if (_downloading != null) return;
    final l = context.l10n;
    setState(() => _downloading = kind);
    var saved = false;
    final query = {'runId': '${data['selected']}', if (data['compareId'] != null) 'compareId': '${data['compareId']}', 'export': kind};
    final ok = await attempt(context, () async {
      final file = await ref.read(workspaceProvider).get('/payroll/${widget.companyId}/reports?${Uri(queryParameters: query).query}');
      saved = await ref.read(fileSaverProvider)('${file['fileName']}', base64Decode('${file['data']}'));
    });
    if (!mounted) return;
    setState(() => _downloading = null);
    if (ok && saved) toast(context, l.fileSaved);
  }

  @override
  Widget build(BuildContext context) => Remote(_path, builder: (data, refresh) => ApScroll(maxWidth: 860, onRefresh: refresh, children: _page(context, data)));

  List<Widget> _page(BuildContext context, Json data) {
    final l = context.l10n;
    final runs = rowsOf(data['runs']);
    if (runs.isEmpty || data['selected'] == null) {
      return [ApMessage(title: l.payRepNoRuns, body: l.payRepNoRunsBody, icon: TI.payroll)];
    }
    final selected = '${data['selected']}';
    final month = monthText(context, data['period']);
    String label(Json r) => r['approved'] == true
        ? l.payRepRunLabel(monthText(context, r['period']), r['version'] as int? ?? 1)
        : l.payRepDraftRun(monthText(context, r['period']), r['version'] as int? ?? 1);
    final s = (data['summary'] as Map?) ?? const {};
    final variance = (data['variance'] as Map?)?.cast<String, dynamic>();
    return [
      PickField<String>(
        label: l.payRepRun,
        value: selected,
        options: {for (final r in runs) '${r['id']}': label(r)},
        onChanged: (v) => setState(() {
          _runId = v;
          _compareId = null;
        }),
      ),
      const SizedBox(height: AP.s2),
      PickField<String>(
        label: l.payRepCompare,
        value: '${data['compareId'] ?? ''}',
        options: {'': l.payRepNone, for (final r in runs.where((r) => r['id'] != selected)) '${r['id']}': l.payRepRunLabel(monthText(context, r['period']), r['version'] as int? ?? 1)},
        onChanged: (v) => setState(() {
          _runId = selected;
          _compareId = v;
        }),
      ),
      if (data['approved'] != true) ...[
        const SizedBox(height: AP.s3),
        ApCard(padding: const EdgeInsets.all(AP.s4), child: Text(l.payRepDraftWarn, style: const TextStyle(color: AP.warn))),
      ],
      ApSectionTitle(l.payRepSummary),
      ApStats([
        (l.payRepEmployeesPaid, Text('${s['employees'] ?? 0}')),
        (l.payRepNet, Money(s['net'] ?? 0, size: 24, weight: FontWeight.w300)),
      ]),
      const SizedBox(height: AP.s3),
      TotalsCard([
        (l.payRepBasic, s['basic']),
        (l.payRepAllowances, s['allowances']),
        (l.payRepGrossRegular, s['grossRegular']),
        (l.payRepOvertime, s['overtime']),
        (l.payRepBonus, s['bonus']),
        (l.payRepExtras, s['extras']),
        (l.payRepUnpaidLeave, s['unpaidLeave']),
        (l.payRepAuthorised, s['authorisedDeductions']),
        (l.payRepTotalDeductions, s['deductions']),
        (l.payRepNet, s['net']),
      ]),
      const SizedBox(height: AP.s2),
      Text('${l.payRepDue}: ${dayText(context, s['due'])}', style: _note),
      ApSectionTitle('${l.payslipsTitle} · $month'),
      CardList([
        for (final p in rowsOf(data['payslips']))
          ApRow(
            title: '${p['name']}',
            subtitle: joined([p['number'], p['jobTitle']]),
            trailing: Money(p['net'], bold: true),
            onTap: () => context.go('/books/payroll/runs/$selected/payslips'),
          ),
      ]),
      const SizedBox(height: AP.s2),
      ApButton(l.payRepAllPayslips, icon: TI.documents, kind: BtnKind.secondary, onPressed: () => context.go('/books/payroll/runs/$selected/payslips')),
      if (variance != null) ..._variance(context, l, variance),
      ApSectionTitle(l.payRepFiles),
      CardList([
        for (final f in rowsOf(data['exports']))
          ApRow(
            title: _exportTitle(l, '${f['kind']}'),
            subtitle: f['kind'] == 'variance' && variance != null
                ? l.payRepVs(monthText(context, variance['to']), monthText(context, variance['from']))
                : _exportSub(l, '${f['kind']}'),
            icon: TI.documents,
            trailing: f['available'] == true
                ? (_downloading == f['kind'] ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : Text(l.payRepCsv, style: const TextStyle(color: AP.mid, fontWeight: FontWeight.w600)))
                : Text(f['note'] == 'Approve first' ? l.payRepApproveFirst : l.payRepNotYet, style: _note),
            onTap: f['available'] == true ? () => _export(data, '${f['kind']}') : null,
          ),
      ]),
      const SizedBox(height: AP.s2),
      Text(l.payRepFilesNote, style: _note),
    ];
  }

  List<Widget> _variance(BuildContext context, AppLocalizations l, Json v) {
    final before = monthText(context, v['from']);
    final now = monthText(context, v['to']);
    final total = (v['total'] as Map?) ?? const {};
    String change(Object? amount, Object? pct) => '${money(amount)}${pct == null ? ' · ${l.payRepNewPerson}' : ' · $pct%'}';
    return [
      ApSectionTitle('${l.payRepVariance} · ${l.payRepVs(now, before)}'),
      for (final r in rowsOf(v['rows']))
        ApRecord(
          title: '${r['name']}',
          fields: [
            (before, Money(r['before'])),
            (now, Money(r['now'])),
            (l.payRepChange, Text(change(r['change'], r['pct']), textDirection: TextDirection.ltr)),
            if ((r['drivers'] as List?)?.isNotEmpty == true) ('', Text(joined([for (final d in r['drivers'] as List) _driver(l, '$d')]), style: _note)),
          ],
        ),
      ApRecord(
        title: l.payRepTotal,
        fields: [
          (before, Money(total['before'])),
          (now, Money(total['now'], bold: true)),
          (l.payRepChange, Text(change(total['change'], total['pct']), textDirection: TextDirection.ltr)),
        ],
      ),
    ];
  }
}

String _driver(AppLocalizations l, String d) => switch (d) {
  'Joined' => l.payDrvJoined,
  'Not in current' => l.payDrvNotInCurrent,
  'Salary change' => l.payDrvSalary,
  'Overtime' => l.payDrvOvertime,
  'Unpaid leave' => l.payDrvUnpaidLeave,
  'Bonus' => l.payDrvBonus,
  _ => d,
};

String _exportTitle(AppLocalizations l, String kind) => switch (kind) {
  'summary' => l.payExpSummary,
  'salary' => l.payExpSalary,
  'bank' => l.payExpBank,
  'wps-validation' => l.payExpWps,
  'payment-status' => l.payExpStatus,
  'unpaid' => l.payExpUnpaid,
  'variance' => l.payExpVariance,
  'gratuity' => l.payExpGratuity,
  'journal' => l.payExpJournal,
  'audit' => l.payExpAudit,
  _ => kind,
};

String _exportSub(AppLocalizations l, String kind) => switch (kind) {
  'summary' => l.payExpSummarySub,
  'salary' => l.payExpSalarySub,
  'bank' => l.payExpBankSub,
  'wps-validation' => l.payExpWpsSub,
  'payment-status' => l.payExpStatusSub,
  'unpaid' => l.payExpUnpaidSub,
  'variance' => l.payExpVarianceSub,
  'gratuity' => l.payExpGratuitySub,
  'journal' => l.payExpJournalSub,
  'audit' => l.payExpAuditSub,
  _ => '',
};
