import 'package:flutter/material.dart';
import 'bank_reconcile.dart';
import 'ledger_views.dart';
import 'report_detail.dart';

/// /books/reports/:kind — profit-and-loss, balance-sheet, trial-balance, cash-flow, receivables, payables.
class ReportDetailScreen extends StatelessWidget {
  const ReportDetailScreen(this.kind, {super.key});
  /// profit-and-loss, balance-sheet, trial-balance, cash-flow, receivables, payables
  final String kind;
  @override
  Widget build(BuildContext context) => ReportDetailView(kind);
}

/// /books/ledger?account=1010
class LedgerScreen extends StatelessWidget {
  const LedgerScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final account = ledgerAccountFrom(context);
    return LedgerView(key: ValueKey(account), account: account);
  }
}

/// /books/chart
class ChartScreen extends StatelessWidget {
  const ChartScreen({super.key});
  @override
  Widget build(BuildContext context) => const ChartView();
}

/// /books/bank/:code/reconcile
class ReconcileScreen extends StatelessWidget {
  const ReconcileScreen(this.code, {super.key});
  final String code;
  @override
  Widget build(BuildContext context) => ReconcileView(code);
}
