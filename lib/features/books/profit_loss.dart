import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/web_link.dart';
import '../../design/adaptive/page.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/adaptive/states.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'money.dart';
import 'report_detail.dart';

/// Profit and loss for the phone: view only. Period, headline figures and lines; every other report,
/// comparison and download lives on the website, one tap away through a signed link.
class ProfitLossScreen extends ConsumerStatefulWidget {
  const ProfitLossScreen({super.key});
  @override
  ConsumerState<ProfitLossScreen> createState() => _ProfitLossScreenState();
}

class _ProfitLossScreenState extends ConsumerState<ProfitLossScreen> {
  ReportPeriod _period = ReportPeriod.ytd;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CompanyPage(
      title: l.profitAndLoss,
      body: (company) => Remote(
        '/books/${company.id}/reports/profit-and-loss?${_period.query()}',
        builder: (data, refresh) {
          final headline = rowsOf(data['headline']);
          final lines = rowsOf(data['lines']);
          return ApScroll(
            maxWidth: 860,
            onRefresh: refresh,
            children: [
              ReportPeriodPicker(value: _period, asAt: false, data: data, onChanged: (p) => setState(() => _period = p)),
              const SizedBox(height: AP.s3),
              if (data['available'] != true)
                ApMessage(title: l.nothingPosted, icon: TI.reports)
              else ...[
                for (final h in headline.where((h) => h['key'] == 'netProfit').take(1)) ...[ApBlueTotal(reportLabel(l, h), money(h['minor'])), const SizedBox(height: AP.s3)],
                if (headline.isNotEmpty)
                  ApStats([
                    for (final h in headline.where((h) => h['key'] != 'netProfit'))
                      (
                        reportLabel(l, h),
                        h['percent'] != null || h['key'] == 'netMargin'
                            ? Text(h['percent'] == null ? '—' : '${h['percent']}%')
                            : Money(h['minor'], size: 22, weight: FontWeight.w600),
                      ),
                  ]),
                const SizedBox(height: AP.s3),
                ReportLines(kind: 'profit-and-loss', lines: lines, linked: false),
                const SizedBox(height: AP.s2),
                Text(l.rptFootnote, style: TextStyle(fontSize: 12.5, color: AP.t3)),
              ],
              const SizedBox(height: AP.s4),
              CardList([
                ApRow(
                  title: l.lightFullReports,
                  subtitle: l.lightFullReportsSub,
                  icon: TI.externalLink,
                  onTap: () => openWebPage(context, ref, '/app/accounting/reports/profit-and-loss?companyId=${company.id}'),
                ),
              ]),
            ],
          );
        },
      ),
    );
  }
}
