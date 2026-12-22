import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/search_list.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'books_screens.dart';
import 'forms.dart';
import 'invoice_screens.dart' show TotalsCard;
import 'sales_actions.dart' show fileSharerProvider, pdfOpenerProvider;
import 'money.dart';
import 'payroll_screens.dart' show monthText;
import 'sales_actions.dart' show fileSaverProvider;

TextStyle get _note => TextStyle(color: AP.t2, fontSize: 13);

/// One run's payslips: open a person's to read it or keep it as a PDF.
class PayslipsScreen extends StatelessWidget {
  const PayslipsScreen(this.runId, {super.key});
  final String runId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BooksPage(
      title: l.payslipsTitle,
      path: (id) => '/payroll/$id/runs/$runId/payslips',
      build_: (context, data, companyId) {
        final slips = rowsOf(data['payslips']);
        return [
          if (data['approved'] != true) ...[Text(l.payslipDraft, style: _note), const SizedBox(height: AP.s3)],
          if (slips.isEmpty)
            ApMessage(title: l.noEmployees, icon: TI.customers)
          else
            ...[
              ApSectionTitle(monthText(context, data['period'])),
              SearchList(rows: slips, text: (s) => '${s['name']} ${s['number'] ?? ''} ${s['jobTitle'] ?? ''}', builder: (shown) => CardList([
              for (final slip in shown)
                ApRow(
                  title: '${slip['name']}',
                  subtitle: joined([slip['number'], slip['jobTitle']]),
                  icon: TI.documents,
                  trailing: Money(slip['net'], bold: true),
                  onTap: () => showApSheet<void>(
                    context,
                    title: '${slip['name']}',
                    builder: (_) => _Payslip(companyId: companyId, runId: runId, slip: slip, draft: data['approved'] != true),
                  ),
                ),
              ]),
              ),
            ],
        ];
      },
    );
  }
}

class _Payslip extends ConsumerStatefulWidget {
  const _Payslip({required this.companyId, required this.runId, required this.slip, required this.draft});
  final String companyId;
  final String runId;
  final Json slip;
  final bool draft;
  @override
  ConsumerState<_Payslip> createState() => _PayslipState();
}

class _PayslipState extends ConsumerState<_Payslip> {
  bool _busy = false;

  Future<void> _save({bool share = false, bool preview = false}) async {
    if (_busy) return;
    final l = context.l10n;
    setState(() => _busy = true);
    var saved = false;
    final ok = await attempt(context, () async {
      final file = await ref.read(workspaceProvider).post('/payroll/${widget.companyId}/runs/${widget.runId}/payslips/${widget.slip['employeeId']}', const {});
      saved = await ref.read(preview ? pdfOpenerProvider : share ? fileSharerProvider : fileSaverProvider)('${file['fileName']}', base64Decode('${file['data']}'));
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok && !saved && preview) toast(context, l.lightNoPdfViewer);
    if (ok && saved && !share && !preview) toast(context, l.pdfSaved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final slip = widget.slip;
    List<(String, Object?)> rows(String key) => [for (final row in rowsOf(slip[key])) ('${row['label']}', row['amount'])];
    return SheetForm(
      children: [
        if (widget.draft) Text(l.payslipDraft, style: _note),
        Text(joined([slip['number'], slip['jobTitle'], slip['department']]), style: _note),
        Text(joined([slip['method'], slip['account']]), style: _note),
        ApSectionTitle(l.earningsLabel),
        TotalsCard([...rows('earnings'), (l.totalEarnings, slip['totalEarnings'])]),
        ApSectionTitle(l.deductionsLabel),
        TotalsCard([...rows('deductions'), (l.totalDeductions, slip['totalDeductions'])]),
        TotalsCard([(l.netPay, slip['net'])]),
        // Icon over label, like invoices, so the words are never cut to "Pre…" on a narrow phone.
        Row(children: [
          _slipAction(l.lightPreview, TI.eye, _busy ? null : () => _save(preview: true)),
          const SizedBox(width: AP.s2),
          _slipAction(l.lightDownload, TI.download, _busy ? null : _save, loading: _busy),
          const SizedBox(width: AP.s2),
          _slipAction(l.lightShare, TI.share, _busy ? null : () => _save(share: true)),
        ]),
      ],
    );
  }
}

Widget _slipAction(String label, IconData icon, VoidCallback? onTap, {bool loading = false}) => Expanded(
  child: Material(
    color: AP.card.withValues(alpha: 0.78),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: BorderSide(color: AP.line2)),
    child: InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          loading
              ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2))
              : Icon(icon, size: 22, color: onTap == null ? AP.t3 : AP.t1),
          const SizedBox(height: 4),
          Text(label, maxLines: 1, overflow: TextOverflow.visible, textAlign: TextAlign.center, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w500, color: AP.t1)),
        ]),
      ),
    ),
  ),
);
