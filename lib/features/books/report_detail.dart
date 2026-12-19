import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/date_sheet.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'forms.dart';
import 'money.dart';
import 'sales_actions.dart' show fileSaverProvider, fileSharerProvider;

/// The reports the website lists, in its order: (route kind, title, note, icon).
List<(String, String, String, IconData)> reportKinds(AppLocalizations l) => [
  ('profit-and-loss', l.profitAndLoss, l.rptPnlNote, TI.reports),
  ('balance-sheet', l.balanceSheet, l.rptBsNote, TI.books),
  ('cash-flow', l.rptCashFlow, l.rptCfNote, TI.bank),
  ('trial-balance', l.rptTrialBalance, l.rptTbNote, TI.overview),
  ('receivables', l.rptReceivables, l.receivablesNote, TI.invoices),
  ('payables', l.rptPayables, l.payablesNote, TI.bills),
];

/// Balance sheet, trial balance and ageing are "as at" one day; the rest cover a period.
bool reportAsAt(String kind) => kind == 'balance-sheet' || kind == 'trial-balance' || kind == 'receivables' || kind == 'payables';

/// A period as the website report picker offers it, or chosen dates.
class ReportPeriod {
  const ReportPeriod(this.id, {this.start, this.end});
  final String id;
  final String? start;
  final String? end;
  static const ytd = ReportPeriod('ytd');

  String query() => id == 'custom' ? 'start=$start&end=$end&asOf=$end' : 'period=$id';
}

String reportPeriodName(AppLocalizations l, String id) => switch (id) {
  'month' => l.rptPeriodMonth,
  'lastmonth' => l.rptPeriodLastMonth,
  'lastquarter' => l.rptPeriodLastQuarter,
  'lastyear' => l.rptPeriodLastYear,
  'custom' => l.rptPeriodCustom,
  _ => l.rptPeriodYtd,
};

/// A chip that opens the period choices.
class ReportPeriodPicker extends StatelessWidget {
  const ReportPeriodPicker({super.key, required this.value, required this.asAt, required this.onChanged, this.data});
  final ReportPeriod value;
  final bool asAt;
  final ValueChanged<ReportPeriod> onChanged;
  /// The last answer, for the dates it covered.
  final Json? data;

  Future<void> _choose(BuildContext context) async {
    final l = context.l10n;
    final ids = asAt ? ['ytd', 'lastmonth', 'lastquarter', 'lastyear', 'custom'] : ['ytd', 'month', 'lastmonth', 'lastquarter', 'lastyear', 'custom'];
    final picked = await showApSheet<String>(
      context,
      title: l.rptPeriod,
      builder: (c) => SheetMenu([
        for (final id in ids)
          ApRow(title: reportPeriodName(l, id), icon: id == value.id ? TI.check : TI.calendar, onTap: () => Navigator.pop(c, id)),
      ]),
    );
    if (picked == null || !context.mounted) return;
    if (picked != 'custom') return onChanged(ReportPeriod(picked));
    final now = DateTime.now();
    DateTime? from;
    if (!asAt) {
      from = await showApDatePicker(context: context, initialDate: DateTime(now.year), firstDate: DateTime(now.year - 6), lastDate: now);
      if (from == null || !context.mounted) return;
    }
    final to = await showApDatePicker(context: context, initialDate: now, firstDate: from ?? DateTime(now.year - 6), lastDate: DateTime(now.year + 1, 12, 31));
    if (to == null) return;
    onChanged(ReportPeriod('custom', start: isoDay(from ?? DateTime(to.year)), end: isoDay(to)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final d = data;
    final dates = d == null
        ? ''
        : asAt
        ? l.rptAsAt(dayText(context, d['asOf']))
        : l.periodRange(dayText(context, d['start']), dayText(context, d['end']));
    // One tap target: the row (with its label). A second, unlabelled one on the card fails screen readers.
    return ApCard(
      child: ApRow(
        title: reportPeriodName(l, value.id),
        subtitle: dates.isEmpty ? null : dates,
        icon: TI.calendar,
        trailing: const Icon(TI.selector, size: 18, color: AP.t3),
        onTap: () => _choose(context),
      ),
    );
  }
}

/// A fixed label from the server's report key.
String reportLabel(AppLocalizations l, Json line) {
  final year = '${line['year'] ?? ''}';
  return switch ('${line['key']}') {
    'income' => l.incomeLabel,
    'totalIncome' => l.rptTotalIncome,
    'operatingExpenses' => l.rptOperatingExpenses,
    'totalOperatingExpenses' => l.rptTotalOperatingExpenses,
    'netProfit' => l.rptNetProfit,
    'revenue' => l.rptRevenue,
    'netMargin' => l.rptNetMargin,
    'assets' => l.assetsLabel,
    'totalAssets' => l.rptTotalAssets,
    'liabilities' => l.liabilitiesLabel,
    'totalLiabilities' => l.rptTotalLiabilities,
    'equity' => l.equityLabel,
    'totalEquity' => l.rptTotalEquity,
    'netWorth' => l.rptNetWorth,
    'totalLiabilitiesAndEquity' => l.rptTotalLiabEquity,
    'priorYearsEarnings' => l.rptPriorYearsEarnings(year),
    'currentYearEarnings' => l.rptCurrentYearEarnings(year),
    'totals' => l.rptTotals,
    'totalDebit' => l.rptTotalDebit,
    'totalCredit' => l.rptTotalCredit,
    'cashIn' => l.rptCashIn,
    'cashOut' => l.rptCashOut,
    'netChange' => l.rptNetChange,
    'cashAtStart' => l.rptCashAtStart,
    'operating' => l.rptOperating,
    'investing' => l.rptInvesting,
    'financing' => l.rptFinancing,
    'cashReceived' => l.rptCashReceived,
    'cashPaid' => l.rptCashPaid,
    'operatingNet' => l.rptOperatingNet,
    'investingNet' => l.rptInvestingNet,
    'financingNet' => l.rptFinancingNet,
    'netChangeInCash' => l.rptNetChangeInCash,
    'cashAtEnd' => l.rptCashAtEnd,
    'buckets' => l.totalAmount,
    'totalReceivable' => l.rptTotalReceivable,
    'totalPayable' => l.rptTotalPayable,
    'pastDue' => l.rptPastDue,
    'paidAheadCustomers' => l.rptPaidAheadCustomers,
    'paidAheadSuppliers' => l.rptPaidAheadSuppliers,
    'netOwedCustomers' => l.rptNetOwedCustomers,
    'netOwedSuppliers' => l.rptNetOwedSuppliers,
    final other => other,
  };
}

/// One report: period, headline figures, then every line with the company's own account names.
class ReportDetailView extends ConsumerStatefulWidget {
  const ReportDetailView(this.kind, {super.key});
  final String kind;
  @override
  ConsumerState<ReportDetailView> createState() => _ReportDetailViewState();
}

class _ReportDetailViewState extends ConsumerState<ReportDetailView> {
  ReportPeriod _period = ReportPeriod.ytd;
  bool _busy = false;
  /// Compared with the same dates a year earlier ("year") or the period just before ("period"), as on the website.
  String? _compare;

  String _path(String companyId) => '/books/$companyId/reports/${widget.kind}?${_period.query()}${_compare == null ? '' : '&compare=$_compare'}';

  Future<void> _file(String companyId, {required bool share, String format = 'pdf'}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final l = context.l10n;
    var saved = false;
    final ok = await attempt(context, () async {
      final answer = await ref.read(workspaceProvider).get('${_path(companyId)}&format=$format');
      final file = answer['file'] as Map?;
      if (file == null) return;
      saved = await ref.read(share ? fileSharerProvider : fileSaverProvider)('${file['fileName']}', base64Decode('${file['data']}'));
    });
    if (mounted) {
      setState(() => _busy = false);
      if (ok && saved && !share) toast(context, format == 'pdf' ? l.pdfSaved : l.rptFileSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final meta = reportKinds(l).where((k) => k.$1 == widget.kind).firstOrNull;
    if (meta == null) return ApPage(title: l.navReports, child: ApMessage(title: l.rptUnknown, icon: TI.reports));
    final asAt = reportAsAt(widget.kind);
    return CompanyPage(
      title: meta.$2,
      body: (company) => Remote(
        _path(company.id),
        builder: (data, refresh) {
          final available = data['available'] == true;
          final headline = rowsOf(data['headline']);
          final lines = rowsOf(data['lines']);
          return ApScroll(
            maxWidth: 860,
            onRefresh: refresh,
            children: [
              ReportPeriodPicker(value: _period, asAt: asAt, data: data, onChanged: (p) => setState(() => _period = p)),
              if ((data['compareModes'] as List? ?? const []).isNotEmpty) ...[
                const SizedBox(height: AP.s2),
                _ComparePicker(value: _compare, data: data, onChanged: (v) => setState(() => _compare = v)),
              ],
              const SizedBox(height: AP.s3),
              if (!available)
                ApMessage(title: l.nothingPosted, icon: meta.$4)
              else ...[
                if (headline.isNotEmpty)
                  ApStats([
                    for (final h in headline)
                      (
                        reportLabel(l, h),
                        h['percent'] != null || h['key'] == 'netMargin'
                            ? Text(h['percent'] == null ? '—' : '${h['percent']}%')
                            : h.containsKey('prior')
                            ? Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                                Money(h['minor'], size: 22, weight: FontWeight.w300),
                                Text(l.rptVs(h['prior'] == null ? '—' : money(h['prior'])), style: const TextStyle(fontSize: 12, color: AP.t3)),
                              ])
                            : Money(h['minor'], size: 22, weight: FontWeight.w300),
                      ),
                  ]),
                if (data['balanced'] == false) ...[
                  const SizedBox(height: AP.s3),
                  UnbalancedHelp(trialBalance: widget.kind == 'trial-balance', difference: _difference(widget.kind, headline)),
                ],
                const SizedBox(height: AP.s3),
                ReportLines(kind: widget.kind, lines: lines),
                const SizedBox(height: AP.s2),
                Text(l.rptFootnote, style: const TextStyle(fontSize: 12.5, color: AP.t3)),
                const SizedBox(height: AP.s4),
                Row(
                  children: [
                    Expanded(child: ApButton(l.savePdfLabel, icon: TI.download, kind: BtnKind.secondary, loading: _busy, onPressed: () => _file(company.id, share: false))),
                    const SizedBox(width: AP.s3),
                    Expanded(child: ApButton(l.shareLabel, icon: TI.share, kind: BtnKind.secondary, onPressed: _busy ? null : () => _file(company.id, share: true))),
                  ],
                ),
                const SizedBox(height: AP.s2),
                // The website's CSV and Excel downloads.
                Row(
                  children: [
                    Expanded(child: ApButton(l.rptExportCsv, icon: TI.download, kind: BtnKind.ghost, onPressed: _busy ? null : () => _file(company.id, share: false, format: 'csv'))),
                    const SizedBox(width: AP.s3),
                    Expanded(child: ApButton(l.rptExportExcel, icon: TI.download, kind: BtnKind.ghost, onPressed: _busy ? null : () => _file(company.id, share: false, format: 'xlsx'))),
                  ],
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// The report lines on one card: headings, accounts, subtotals and totals.
class ReportLines extends StatelessWidget {
  const ReportLines({super.key, required this.kind, required this.lines, this.linked = true});
  final String kind;

  /// Account names open the ledger. Off in the light app, where the ledger is on the website.
  final bool linked;
  final List<Json> lines;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rows = <Widget>[];
    for (final line in lines) {
      final type = '${line['kind']}';
      final label = line['name'] != null ? '${line['name']}' : reportLabel(l, line);
      final code = line['code'] as String?;
      void open() => context.go('/books/ledger?account=$code');
      final onOpen = linked && code != null ? open : null;
      if (type == 'group') {
        rows.add(Padding(
          padding: const EdgeInsets.fromLTRB(AP.s4, AP.s4, AP.s4, AP.s1),
          child: Text(label, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AP.t3)),
        ));
        continue;
      }
      final strong = type != 'row';
      if (line['buckets'] is List) {
        final b = (line['buckets'] as List).cast<num?>();
        final names = [l.notYetDue, l.late30, l.late60, l.late90, l.lateOlder];
        rows.add(_Line(
          label: label,
          strong: strong,
          sub: joined([for (var i = 0; i < b.length && i < 5; i++) if ((b[i] ?? 0) != 0) '${names[i]}: ${money(b[i])}']),
          value: Money(line['minor'], bold: strong),
        ));
        continue;
      }
      if (line.containsKey('debit') || line.containsKey('credit')) {
        rows.add(_Line(
          label: label,
          code: code,
          strong: strong,
          value: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if ((line['debit'] as num? ?? 0) != 0 || strong) Text('${l.debitLabel} ${money(line['debit'])}', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 13.5, fontWeight: strong ? FontWeight.w700 : FontWeight.w500)),
              if ((line['credit'] as num? ?? 0) != 0 || strong) Text('${l.creditLabel} ${money(line['credit'])}', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 13.5, fontWeight: strong ? FontWeight.w700 : FontWeight.w500)),
            ],
          ),
          onTap: onOpen,
        ));
        continue;
      }
      rows.add(_Line(
        label: label,
        code: code,
        strong: strong,
        big: type == 'total',
        // Compared: the other period's amount under this one.
        sub: line.containsKey('prior') ? l.rptVs(line['prior'] == null ? '—' : money(line['prior'])) : null,
        value: Money(line['minor'], bold: strong, size: type == 'total' ? 15.5 : 14),
        onTap: onOpen,
      ));
    }
    return ApCard(child: Padding(padding: const EdgeInsets.symmetric(vertical: AP.s2), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows)));
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.code, this.sub, this.strong = false, this.big = false, this.onTap});
  final String label;
  final String? code;
  final String? sub;
  final Widget value;
  final bool strong;
  final bool big;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      decoration: strong ? const BoxDecoration(border: Border(top: BorderSide(color: AP.line2))) : null,
      padding: EdgeInsetsDirectional.fromSTEB(strong ? AP.s4 : AP.s5, AP.s2, AP.s4, AP.s2),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: big ? 15.5 : 14.5, fontWeight: strong ? FontWeight.w600 : FontWeight.w400, color: onTap != null ? AP.mid2 : null)),
                if (code != null || (sub?.isNotEmpty ?? false)) Text(joined([code, sub]), style: const TextStyle(fontSize: 12, color: AP.t3)),
              ],
            ),
          ),
          const SizedBox(width: AP.s3),
          // Large text: the amount shrinks rather than running off the screen.
          Flexible(
            flex: 0,
            child: LayoutBuilder(
              builder: (context, box) => ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.5),
                child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerEnd, child: value),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Assets less liabilities and equity (balance sheet), or debits less credits (trial balance).
int? _difference(String kind, List<Json> headline) {
  num v(String k) => (headline.where((h) => h['key'] == k).firstOrNull?['minor'] as num?) ?? 0;
  return kind == 'trial-balance' ? (v('totalDebit') - v('totalCredit')).toInt() : (v('totalAssets') - v('totalLiabilities') - v('netWorth')).toInt();
}

/// Says what an unbalanced statement means and where to fix it, in the app.
class UnbalancedHelp extends StatelessWidget {
  const UnbalancedHelp({super.key, this.trialBalance = false, this.difference});
  final bool trialBalance;
  final int? difference;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ApCard(
      padding: const EdgeInsets.all(AP.s4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(trialBalance ? l.rptTbNotBalanced : l.sheetNotBalanced, style: const TextStyle(color: AP.neg, fontWeight: FontWeight.w600)),
        if (difference != null && difference != 0) Text(l.rptUnbalancedDiff(money(difference!.abs())), style: const TextStyle(color: AP.neg)),
        const SizedBox(height: AP.s2),
        Text(l.rptUnbalancedHelp, style: const TextStyle(color: AP.t2, fontSize: 13)),
        const SizedBox(height: AP.s3),
        Row(children: [
          if (!trialBalance) ...[
            Expanded(child: ApButton(l.rptTrialBalance, icon: TI.overview, kind: BtnKind.secondary, onPressed: () => context.go('/books/reports/trial-balance'))),
            const SizedBox(width: AP.s2),
          ],
          Expanded(child: ApButton(l.navLedger, icon: TI.books, kind: BtnKind.secondary, onPressed: () => context.go('/books/ledger'))),
        ]),
      ]),
    );
  }
}

/// No comparison, the same dates a year earlier, or the period just before.
class _ComparePicker extends StatelessWidget {
  const _ComparePicker({required this.value, required this.data, required this.onChanged});
  final String? value;
  final Json data;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    String name(String? id) => switch (id) { 'year' => l.rptCompareYear, 'period' => l.rptComparePeriod, _ => l.rptCompareNone };
    final compare = data['compare'] as Map?;
    final asAt = data['asAt'] == true;
    final dates = compare == null ? null : asAt ? l.rptAsAt(dayText(context, compare['asOf'])) : l.periodRange(dayText(context, compare['start']), dayText(context, compare['end']));
    return ApCard(
      child: ApRow(
        title: '${l.rptCompare}: ${name(value)}',
        subtitle: dates,
        icon: TI.overview,
        trailing: const Icon(TI.selector, size: 18, color: AP.t3),
        onTap: () async {
          final picked = await showApSheet<String>(
            context,
            title: l.rptCompare,
            builder: (c) => SheetMenu([
              for (final id in [null, 'year', 'period'])
                ApRow(title: name(id), icon: id == value ? TI.check : TI.calendar, onTap: () => Navigator.pop(c, id ?? 'none')),
            ]),
          );
          if (picked != null) onChanged(picked == 'none' ? null : picked);
        },
      ),
    );
  }
}
