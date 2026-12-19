import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'money.dart';
import 'payroll_screens.dart' show monthText;

const _note = TextStyle(color: AP.t2, fontSize: 13);

/// Date and time in UAE time, as the website writes it.
String stampText(BuildContext context, Object? iso) {
  final at = DateTime.tryParse('$iso');
  if (at == null) return '—';
  final uae = at.toUtc().add(const Duration(hours: 4));
  return (DateFormat.yMMMd(Localizations.localeOf(context).languageCode).add_Hm()..useNativeDigits = false).format(uae);
}

/// The website overview's parts under the run list: due banner, the four figures, cost chart, AskVi checks,
/// where things stand, recent activity and the history link. Everything comes from GET /payroll/{id}.
List<Widget> payrollOverview(BuildContext context, Json data, String companyId) {
  final l = context.l10n;
  final cur = data['current'] is Map ? (data['current'] as Map).cast<String, dynamic>() : null;
  final stand = data['stand'] is Map ? (data['stand'] as Map).cast<String, dynamic>() : const <String, dynamic>{};
  final chart = rowsOf(data['chart']);
  final checks = rowsOf(data['checks']);
  final activity = rowsOf(data['activity']);
  final month = cur == null ? '' : monthText(context, cur['period']);
  final left = cur?['daysLeft'] as int?;
  Widget tile(String label, String value, String sub) => ApRow(title: label, subtitle: sub, trailing: Text(value, style: const TextStyle(fontWeight: FontWeight.w600)));
  return [
    if (cur != null && left != null && left <= 5 && cur['status'] != 'verified') ...[
      const SizedBox(height: AP.s3),
      ApCard(
        padding: const EdgeInsets.all(AP.s4),
        child: Row(
          children: [
            Icon(TI.hourglass, size: 18, color: left < 0 ? AP.neg : AP.warn),
            const SizedBox(width: AP.s3),
            Expanded(
              child: Text(
                left < 0 ? l.payOvOverdueBanner(month, -left) : left == 0 ? l.payOvDueTodayBanner(month) : l.payOvDueBanner(month, left),
                style: TextStyle(color: left < 0 ? AP.neg : AP.warn, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    ],
    if (cur != null) ...[
      ApSectionTitle(month),
      ApStats([
        (l.payOvGrossRegular, Money(cur['grossRegular'], size: 22, weight: FontWeight.w300)),
        (l.payOvAdditional, Money(cur['additions'], size: 22, weight: FontWeight.w300)),
        (l.payOvDeductions, Money(cur['deductions'], size: 22, weight: FontWeight.w300)),
        (l.payOvCost, Money(cur['cost'], size: 22, weight: FontWeight.w300)),
      ]),
    ],
    ApSectionTitle(l.payOvChartTitle),
    ApCard(
      padding: const EdgeInsets.all(AP.s4),
      child: chart.isEmpty
          ? ApMessage(title: l.payOvChartEmpty, body: l.payOvChartEmptyBody, icon: TI.reports)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CostChart(chart),
                const SizedBox(height: AP.s3),
                Text(l.payOvChartNote, style: _note),
              ],
            ),
    ),
    ApSectionTitle(l.payOvChecks),
    if (checks.isEmpty)
      ApMessage(title: l.payOvChecksEmpty, body: l.payOvChecksEmptyBody, icon: TI.check)
    else
      CardList([
        for (final c in checks)
          ApRow(
            title: '${c['text']}',
            icon: c['tone'] == 'neg' || c['tone'] == 'warn' ? TI.error : c['tone'] == 'good' ? TI.check : TI.about,
            amber: c['tone'] == 'neg' || c['tone'] == 'warn',
          ),
      ]),
    const SizedBox(height: AP.s2),
    Text(l.payOvChecksNote, style: _note),
    ApSectionTitle(l.payOvStand),
    CardList([
      tile(l.payOvActive, '${data['activeEmployees'] ?? 0}', l.payOvInactive(stand['inactive'] as int? ?? 0)),
      tile(l.payOvBasic, money(stand['basic']), l.payOvBasicNote),
      tile(l.payOvMonthlyGross, cur == null ? '—' : money(cur['monthlyGross']), month),
      tile(l.payOvTotalDeductions, cur == null ? '—' : money(cur['deductions']), l.payOvDeductionsNote),
      tile(l.payOvNet, cur == null ? '—' : money(cur['net']), month),
      tile(
        l.payOvAwaitingApproval,
        '${(stand['awaitingApproval'] as List? ?? const []).length}',
        (stand['awaitingApproval'] as List? ?? const []).isEmpty ? l.payOvNothingPending : [for (final p in stand['awaitingApproval'] as List) monthText(context, p)].join(', '),
      ),
      tile(l.payOvAwaitingPayment, money(stand['awaitingPayment']), l.payOvBatches(stand['awaitingPaymentRuns'] as int? ?? 0)),
      tile(l.payOvReported, '${stand['reportedCount'] ?? 0}', money(stand['reported'])),
      tile(l.payOvGratuity, money(data['gratuity']), l.payOvGratuityNote),
      tile(l.payOvVerified, '${stand['verifiedCount'] ?? 0}', money(stand['verified'])),
    ]),
    ApSectionTitle(l.payOvActivity),
    if (activity.isEmpty)
      ApMessage(title: l.payOvActivityEmpty, body: l.payOvActivityEmptyBody, icon: TI.history)
    else
      CardList([
        for (final a in activity)
          ApRow(
            title: '${a['action']}',
            subtitle: joined([a['detail'], a['by'], stampText(context, a['at'])]),
            icon: switch (a['icon']) {
              'check' => TI.check,
              'download' => TI.download,
              _ => TI.requests,
            },
          ),
      ]),
    const SizedBox(height: AP.s3),
    Text(l.payOvFine, style: _note),
  ];
}

/// The website's cost chart: a line over a soft fill; each month's dot says how far that payroll got.
class CostChart extends StatelessWidget {
  const CostChart(this.points, {super.key});
  final List<Json> points;

  static Color kindColor(Object? kind) => switch (kind) {
    'verified' => AP.pos,
    'approved' => AP.mid,
    _ => AP.amber,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Semantics(
      label: '${l.payOvChartTitle}: ${[for (final p in points) '${p['label']} ${money(p['value'])}'].join('; ')}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: 150, child: CustomPaint(painter: _CostPainter(points))),
          const SizedBox(height: AP.s2),
          ExcludeSemantics(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final p in points)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: AP.s3),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${p['label']}', style: const TextStyle(fontSize: 11.5, color: AP.t3)),
                          Text(money(p['value'], '').trim(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AP.s2),
          ExcludeSemantics(
            child: Wrap(
              spacing: AP.s3,
              runSpacing: AP.s1,
              children: [
                for (final (kind, label) in [('verified', l.payOvKeyVerified), ('approved', l.payOvKeyApproved), ('draft', l.payOvKeyDraft)])
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(width: 9, height: 9, decoration: BoxDecoration(color: kindColor(kind), shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Flexible(child: Text(label, style: const TextStyle(fontSize: 12, color: AP.t2))),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CostPainter extends CustomPainter {
  _CostPainter(this.points);
  final List<Json> points;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final values = [for (final p in points) ((p['value'] as num?) ?? 0).toDouble()];
    final top = values.fold<double>(1, (a, b) => b > a ? b : a);
    final at = [
      for (var i = 0; i < values.length; i++)
        Offset((i + .5) / values.length * size.width, size.height - values[i] / top * size.height * .78 - 6),
    ];
    final line = Path()..moveTo(0, at.first.dy);
    for (final p in at) {
      line.lineTo(p.dx, p.dy);
    }
    line.lineTo(size.width, at.last.dy);
    final fill = Path.from(line)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(fill, Paint()..color = AP.mid.withValues(alpha: .08));
    canvas.drawPath(line, Paint()
      ..color = AP.mid
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2);
    for (var i = 0; i < at.length; i++) {
      canvas.drawCircle(at[i], 5.5, Paint()..color = Colors.white);
      canvas.drawCircle(at[i], 4, Paint()..color = CostChart.kindColor(points[i]['kind']));
    }
  }

  @override
  bool shouldRepaint(_CostPainter old) => old.points != points;
}
