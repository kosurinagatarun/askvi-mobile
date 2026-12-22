import 'package:flutter/material.dart';
import 'forms.dart' show confirmFirst, SheetForm, PickField, DateField, FormError;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/chrome.dart';
import '../../design/icons.dart';
import '../../design/search_list.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../shell/section_add.dart' show PlaceGrid;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'books_screens.dart';
import 'invoice_screens.dart' show TotalsCard;
import 'money.dart';
import 'payroll_edit.dart';
import 'payroll_overview.dart';

String monthText(BuildContext context, Object? period) {
  final month = DateTime.tryParse('$period-01');
  return month == null
      ? '$period'
      : (DateFormat('MMMM y', Localizations.localeOf(context).languageCode)..useNativeDigits = false).format(month);
}

ApBadge runBadge(AppLocalizations l, Object? status) => switch (status) {
  'calculated' => ApBadge(l.runCalculated, kind: BadgeKind.info),
  'approved' || 'exported' => ApBadge(l.runApproved, kind: BadgeKind.pos),
  'correction_required' => ApBadge(l.runCorrection, kind: BadgeKind.warn),
  _ => ApBadge(l.runDraft),
};

TextStyle get _note => TextStyle(color: AP.t2, fontSize: 13);

/// Choose a month and start its payroll.
Future<void> startPayroll(BuildContext context, WidgetRef ref, String companyId, List<String> periods) async {
  final l = context.l10n;
  final period = await showApSheet<String>(
    context,
    title: l.chooseMonth,
    builder: (c) => CardList([
      for (final p in periods) ApRow(title: monthText(c, p), subtitle: l.notStarted, onTap: () => Navigator.pop(c, p)),
    ]),
  );
  if (period == null || !context.mounted) return;
  String? id;
  await attempt(context, () async {
    id = (await ref.read(workspaceProvider).post('/payroll/$companyId/runs', {'period': period}))['id'] as String?;
  });
  if (id == null || !context.mounted) return;
  ref.invalidate(remoteProvider);
  context.go('/books/payroll/runs/$id');
}

class PayrollScreen extends ConsumerWidget {
  const PayrollScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return BooksPage(
      title: l.navPayroll,
      path: (id) => '/payroll/$id',
      build_: (context, data, companyId) {
        final runs = rowsOf(data['runs']);
        final periods = [for (final p in data['periods'] as List? ?? const []) '$p'];
        final phone = ScreenSize.of(context) == ScreenSize.phone;
        return [
          if (phone) ...[
            if (runs.isNotEmpty) _LatestRun(runs.first),
            const SizedBox(height: AP.s2),
            PlaceGrid(columns: 3, [
              (TI.people, l.employeesTitle, '/books/payroll/employees'),
              (TI.documents, l.payslipsTitle, '/books/payroll/payslips'),
              (TI.bank, l.paymentsShort, '/books/payroll/payments'),
              (TI.gratuity, l.navGratuity, '/books/gratuity'),
              (TI.reports, l.navPayrollReports, '/books/payroll/reports'),
              (TI.settings, l.payrollSettings, '/books/payroll/settings'),
            ]),
            const SizedBox(height: AP.s2),
          ],
          if (!phone) ...[
            CardList([
              ApRow(
                title: l.employeesTitle,
                subtitle: l.activeCount(data['activeEmployees'] as int? ?? 0),
                icon: TI.customers,
                trailing: Icon(TI.chevronForward, size: 18, color: AP.t3),
                onTap: () => context.go('/books/payroll/employees'),
              ),
            ]),
            const SizedBox(height: AP.s4),
          ],
          // On a phone this is in the + menu, and here only until the first payroll exists.
          if (data['canPrepare'] == true && periods.isNotEmpty && (!phone || runs.isEmpty)) ...[
            ApButton(l.startPayroll, icon: TI.plus, onPressed: () => startPayroll(context, ref, companyId, periods)),
            const SizedBox(height: AP.s4),
          ],
          if (runs.isEmpty)
            ApMessage(title: l.noRuns, icon: TI.payroll)
          else if (!phone || runs.length > 1) ...[
            if (phone) ApSectionTitle(l.previousPayrolls),
            CardList([
              for (final r in runs.skip(phone ? 1 : 0))
                ApRow(
                  title: monthText(context, r['period']),
                  subtitle: l.employeeCount(r['employees'] as int? ?? 0),
                  trailing: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [Money(r['net'], bold: true), const SizedBox(height: 2), runBadge(l, r['status'])],
                  ),
                  onTap: () => context.go('/books/payroll/runs/${r['id']}'),
                ),
            ]),
          ],
          if (data['canPayments'] == true && runs.any((r) => r['status'] != 'draft' && r['status'] != 'calculated')) ...[
            const SizedBox(height: AP.s3),
            CardList([
              ApRow(
                title: l.payOvWps,
                icon: TI.bank,
                // The website opens the latest approved payroll that is not yet fully paid.
                onTap: () => context.go('/books/payroll/runs/${runs.firstWhere((r) => r['status'] != 'draft' && r['status'] != 'calculated')['id']}/payments'),
              ),
            ]),
          ],
          ...payrollOverview(context, data, companyId),
          // Room for the + over the end of the page.
          if (phone) const SizedBox(height: 56),
        ];
      },
    );
  }
}

/// The newest month on a phone: its net pay, how far it got, and the way in.
class _LatestRun extends StatelessWidget {
  const _LatestRun(this.run);
  final Json run;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final path = '/books/payroll/runs/${run['id']}';
    return OutlineCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AP.s2,
            runSpacing: AP.s1,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(monthText(context, run['period']), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              runBadge(l, run['status']),
            ],
          ),
          const SizedBox(height: 8),
          Money(run['net'], size: 26, weight: FontWeight.w600),
          const SizedBox(height: 2),
          Text(
            joined([l.netPayFor(run['employees'] as int? ?? 0), if (run['due'] != null) '${l.wagesDueOn} ${dayText(context, run['due'])}']),
            style: TextStyle(fontSize: 12.5, color: AP.t3),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Flexible(child: ApButton(l.reviewLabel, block: false, onPressed: () => context.go(path))),
              const SizedBox(width: 10),
              Flexible(child: ApButton(l.payslipsTitle, block: false, kind: BtnKind.secondary, onPressed: () => context.go('$path/payslips'))),
            ],
          ),
        ],
      ),
    );
  }
}

class RunScreen extends ConsumerStatefulWidget {
  const RunScreen(this.id, {super.key});
  final String id;
  @override
  ConsumerState<RunScreen> createState() => _RunScreenState();
}

class _RunScreenState extends ConsumerState<RunScreen> {
  bool _busy = false;

  Future<void> _send(String companyId, Json body) async {
    setState(() => _busy = true);
    final l = context.l10n;
    await attempt(context, () async {
      final done = await ref.read(workspaceProvider).post('/payroll/$companyId/runs/${widget.id}', body);
      // Approved, but the entry did not reach Books: say so.
      final problem = done['booksProblem'];
      if (problem is String && mounted) toast(context, '${l.notInBooks} $problem');
    });
    if (!mounted) return;
    ref.invalidate(remoteProvider);
    setState(() => _busy = false);
  }

  Future<void> _enter(String companyId, Json person, String month) =>
      showRunInputSheet(context, ref, companyId: companyId, runId: widget.id, employeeId: '${person['employeeId']}', month: month, net: person['net']);

  Future<void> _approve(String companyId, String month, Object? net) async {
    final l = context.l10n;
    final yes = await confirmFirst(context, title: l.approveTitle(month), body: l.approveBody(money(net)), action: l.approvePayroll, icon: TI.payroll);
    if (yes && mounted) await _send(companyId, {'action': 'approve', 'confirmed': true});
  }

  /// Flag an approved payroll as needing correction. Nothing changes except the flag and the audit record.
  Future<void> _flag(String companyId) async {
    final l = context.l10n;
    final reason = await showApSheet<String>(context, title: l.markCorrection, builder: (_) => const _CorrectionReason());
    if (reason == null || !mounted) return;
    setState(() => _busy = true);
    await attempt(context, () => ref.read(workspaceProvider).post('/payroll/$companyId/runs/${widget.id}', {'action': 'correction', 'reason': reason}));
    if (!mounted) return;
    ref.invalidate(remoteProvider);
    setState(() => _busy = false);
    toast(context, l.markedCorrection);
  }

  /// A controlled revision: the approved version stays as superseded, and a new draft is made from it.
  Future<void> _revise(String companyId) async {
    final l = context.l10n;
    final yes = await confirmFirst(context, title: l.reviseTitle, body: l.reviseBody, action: l.createRevision, icon: TI.payroll);
    if (!yes || !mounted) return;
    setState(() => _busy = true);
    String? id;
    await attempt(context, () async {
      final done = await ref.read(workspaceProvider).post('/payroll/$companyId/runs/${widget.id}', {'action': 'revise'});
      id = done['id'] as String?;
    });
    if (!mounted) return;
    ref.invalidate(remoteProvider);
    setState(() => _busy = false);
    if (id != null) {
      toast(context, l.revisionCreated);
      context.go('/books/payroll/runs/$id');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BooksPage(
      title: l.navPayroll,
      path: (id) => '/payroll/$id/runs/${widget.id}',
      build_: (context, data, companyId) {
        final totals = (data['totals'] as Map?) ?? const {};
        final month = monthText(context, data['period']);
        return [
          ApHero(title: month, badge: runBadge(l, data['status']), sub: '${l.wagesDueOn} ${dayText(context, data['due'])}'),
          const SizedBox(height: AP.s3),
          if (totals['net'] != null) ...[ApNavyTotal(l.totalToPay, money(totals['net'])), const SizedBox(height: AP.s3)],
          ApStats([
            (l.grossPay, Money(((totals['grossRegular'] as num?) ?? 0) + ((totals['additions'] as num?) ?? 0), size: 24, weight: FontWeight.w600)),
            (l.deductionsLabel, Money(totals['deductions'], size: 24, weight: FontWeight.w600)),
          ]),
          const SizedBox(height: AP.s3),
          for (final line in rowsOf(data['lines']))
            ApRecord(
              title: '${line['name']}',
              fields: [
                if (joined([line['number'], ...(line['warnings'] as List? ?? const [])]).isNotEmpty) (l.recNumber, Text(joined([line['number'], ...(line['warnings'] as List? ?? const [])]))),
                for (final part in rowsOf(line['earnings'])) ('${part['label']}', Money(part['amount'])),
                (l.netPay, Money(line['net'], size: 20, weight: FontWeight.w600)),
              ],
              onTap: data['canEditInputs'] == true ? () => _enter(companyId, line, month) : null,
            ),
          for (final x in rowsOf(data['excluded']))
            ApRecord(
              title: '${x['name']}',
              badge: ApBadge(l.notIncluded, kind: BadgeKind.warn),
              fields: [(l.statusLabel, Text(joined(x['reasons'] as List? ?? const [])))],
              onTap: data['canEditInputs'] == true ? () => _enter(companyId, x, month) : null,
            ),
          if (data['canEditInputs'] == true) ...[const SizedBox(height: AP.s2), Text(l.tapToEnter, style: _note)],
          if (data['canCalculate'] == true) ...[
            const SizedBox(height: AP.s4),
            ApButton(l.calculatePayroll, icon: TI.check, loading: _busy, onPressed: () => _send(companyId, {'action': 'calculate'})),
            const SizedBox(height: AP.s2),
            Text(l.beforeCalculate, style: _note),
          ],
          if (data['canApprove'] == true) ...[
            const SizedBox(height: AP.s4),
            ApButton(l.approvePayroll, icon: TI.check, loading: _busy, onPressed: () => _approve(companyId, month, totals['net'])),
            const SizedBox(height: AP.s2),
            Text(l.nothingPaidYet, textAlign: TextAlign.center, style: _note),
          ],
          if (rowsOf(data['lines']).isNotEmpty) ...[
            const SizedBox(height: AP.s4),
            ApButton(l.payslipsTitle, icon: TI.documents, kind: BtnKind.secondary, onPressed: () => context.go('/books/payroll/runs/${widget.id}/payslips')),
          ],
          if (data['approved'] == true) ...[
            const SizedBox(height: AP.s4),
            ApButton(l.paymentsTitle, icon: TI.bank, onPressed: () => context.go('/books/payroll/runs/${widget.id}/payments')),
          ],
          if (data['correctionNote'] != null) ...[
            const SizedBox(height: AP.s3),
            ApCard(child: Text('${l.correctionRequested}: ${data['correctionNote']}', style: TextStyle(color: AP.t2))),
          ],
          if (data['canCorrect'] == true) ...[
            const SizedBox(height: AP.s4),
            ApButton(l.markCorrection, icon: TI.pencil, kind: BtnKind.secondary, loading: _busy, onPressed: () => _flag(companyId)),
            const SizedBox(height: AP.s2),
            ApButton(l.createRevision, icon: TI.refresh, kind: BtnKind.secondary, loading: _busy, onPressed: () => _revise(companyId)),
            const SizedBox(height: AP.s2),
            Text(l.revisionNote, style: _note),
          ],
        ];
      },
    );
  }
}

class EmployeesScreen extends StatelessWidget {
  const EmployeesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BooksPage(
      title: l.employeesTitle,
      path: (id) => '/payroll/$id/employees',
      build_: (context, data, companyId) {
        final rows = rowsOf(data['employees']);
        final edit = data['canEdit'] == true;
        return [
          if (edit) ...[
            ApButton(l.addEmployee, icon: TI.plus, onPressed: () => context.go('/books/payroll/employees/new')),
            const SizedBox(height: AP.s4),
          ],
          if (rows.isNotEmpty && data['missingWps'] != null) ...[
            // The website's figures above its Employees list.
            ApStats([
              (l.payMissingWps, Text('${data['missingWps']}')),
              (l.payBlocked, Text('${data['blocked'] ?? 0}')),
            ]),
            const SizedBox(height: AP.s3),
          ],
          if (rows.isEmpty) ApMessage(title: l.noEmployees, icon: TI.customers) else SearchList(
            rows: rows,
            text: (e) => '${e['name']} ${e['number'] ?? ''} ${e['jobTitle'] ?? ''}',
            filters: [(l.activeLabel, (e) => e['status'] != 'inactive'), (l.inactive, (e) => e['status'] == 'inactive')],
            builder: (shown) => Column(children: [
            for (final e in shown)
              ApRecord(
                title: '${e['name']}',
                fields: [
                  (l.jobTitle, Text(joined([e['jobTitle'], if (e['status'] == 'inactive') l.inactive]))),
                  (l.joinedOn, Text(dayText(context, e['joined']))),
                  if (e['paidBy'] != null) (l.payPaidBy, Text(joined([e['paidBy'], e['account']]))),
                  (l.monthlyPay, Money((e['salary'] as Map?)?['total'] ?? 0, bold: true)),
                  if (e['blocked'] != null) (l.statusLabel, Text('${e['blocked']}', style: TextStyle(color: AP.warn))),
                ],
                onTap: () => showApSheet<void>(
                  context,
                  title: '${e['name']}',
                  builder: (c) {
                    final salary = (e['salary'] as Map?) ?? const {};
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(joined([e['number'], e['jobTitle'], '${l.joinedOn} ${dayText(c, e['joined'])}']), style: _note),
                        const SizedBox(height: AP.s3),
                        Consumer(builder: (_, ref, _) {
                          final owed = ref.watch(remoteProvider('/payroll/$companyId/gratuity')).maybeWhen(
                            data: (d) => rowsOf(d['rows']).where((r) => r['name'] == e['name']).map((r) => r['amount']).firstOrNull,
                            orElse: () => null,
                          );
                          return Padding(
                            padding: const EdgeInsets.only(bottom: AP.s3),
                            child: ApStats([
                              (l.monthlyPay, Money(salary['total'] ?? 0, size: 22, weight: FontWeight.w600)),
                              (l.gratuityToday, owed == null ? const Text('—', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600)) : Money(owed, size: 22, weight: FontWeight.w600)),
                            ]),
                          );
                        }),
                        TotalsCard([
                          (l.basicPay, salary['basic'] ?? 0),
                          (l.housingPay, salary['housing'] ?? 0),
                          (l.transportPay, salary['transport'] ?? 0),
                          (l.otherPay, salary['other'] ?? 0),
                          (l.totalAmount, salary['total'] ?? 0),
                        ]),
                        const SizedBox(height: AP.s3),
                        Row(children: [
                          if (edit) ...[
                            Expanded(
                              child: ApButton(
                                l.editEmployee,
                                kind: BtnKind.secondary,
                                onPressed: () {
                                  Navigator.pop(c);
                                  context.go('/books/payroll/employees/${e['id']}');
                                },
                              ),
                            ),
                            const SizedBox(width: AP.s2),
                          ],
                          Expanded(
                            child: ApButton(
                              l.payslipsTitle,
                              onPressed: () {
                                Navigator.pop(c);
                                context.go('/books/payroll/payslips');
                              },
                            ),
                          ),
                        ]),
                      ],
                    );
                  },
                ),
              ),
          ]),
          ),
        ];
      },
    );
  }
}

class GratuityScreen extends StatelessWidget {
  const GratuityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BooksPage(
      title: l.navGratuity,
      path: (id) => '/payroll/$id/gratuity',
      build_: (context, data, companyId) {
        final rows = rowsOf(data['rows']);
        return [
          if (ScreenSize.of(context) == ScreenSize.phone) ...[
            ApHero(script: l.handGratuity, title: l.navGratuity, sub: l.gratuityRules),
            const SizedBox(height: AP.s3),
            ApStats([
              (l.gratuityToday, Money(data['total'], size: 24, weight: FontWeight.w600)),
              (l.setAsideLabel, data['setAside'] == null ? Text(l.notSetYet, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: AP.t3)) : Money(data['setAside'], size: 24, weight: FontWeight.w600)),
            ]),
          ] else
            TotalsCard([(l.gratuityToday, data['total'])]),
          const SizedBox(height: AP.s3),
          if (data['canSetAside'] == true) ...[
            ApButton(
              l.recordSetAside,
              kind: BtnKind.secondary,
              onPressed: () => showApSheet<void>(context, title: l.setAsideLabel, builder: (_) => _SetAside(companyId, data['setAside'])),
            ),
            const SizedBox(height: AP.s2),
          ],
          ApButton(
            l.calculateOne,
            kind: BtnKind.secondary,
            onPressed: () => showApSheet<void>(context, title: l.calculateOne, builder: (_) => _Calculator(companyId, rows)),
          ),
          const SizedBox(height: AP.s4),
          if (rows.isNotEmpty)
            Column(children: [
              for (final r in rows)
                ApRecord(
                  title: '${r['name']}',
                  fields: [
                    (l.joinedOn, Text(dayText(context, r['joined']))),
                    (l.navGratuity, r['amount'] == null ? ApBadge(l.notCalculated) : Money(r['amount'], bold: true)),
                  ],
                ),
            ]),
          if (ScreenSize.of(context) != ScreenSize.phone) ...[const SizedBox(height: AP.s3), Text(l.gratuityRules, style: _note)],
        ];
      },
    );
  }
}

class _Calculator extends ConsumerStatefulWidget {
  const _Calculator(this.companyId, this.people);
  final String companyId;
  final List<Json> people;
  @override
  ConsumerState<_Calculator> createState() => _CalculatorState();
}

/// Pick a person from the company's own list: their start day and basic pay are already known.
class _CalculatorState extends ConsumerState<_Calculator> {
  int? _who;
  String _reason = 'resigned';
  DateTime _end = DateTime.now();
  Json? _result;
  bool _busy = false;

  Json? get _person => _who == null ? null : widget.people[_who!];

  Future<void> _calculate() async {
    final person = _person;
    final join = DateTime.tryParse('${person?['joined']}');
    if (person == null || join == null) return;
    setState(() {
      _busy = true;
      _result = null;
    });
    String day(DateTime d) => d.toIso8601String().substring(0, 10);
    final basic = '${((person['basic'] as num?) ?? 0) / 100}';
    Json? result;
    await attempt(context, () async {
      result = await ref
          .read(workspaceProvider)
          .get('/payroll/${widget.companyId}/gratuity?join=${day(join)}&end=${day(_end)}&basic=$basic&unpaid=0');
    });
    if (mounted) {
      setState(() {
        _busy = false;
        _result = result;
      });
    }
  }

  String _service(BuildContext context, Object? years) {
    final l = context.l10n;
    final total = ((num.tryParse('$years') ?? 0) * 12).round();
    return l.serviceLength(total ~/ 12, total % 12);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final person = _person;
    final result = _result;
    return SheetForm(
      children: [
        PickField<int>(
          label: l.personLabel,
          value: _who,
          options: {for (final (i, p) in widget.people.indexed) i: '${p['name']}'},
          onChanged: (v) => setState(() {
            _who = v;
            _result = null;
          }),
        ),
        DateField(
          label: l.lastDay,
          value: _end,
          onChanged: (d) => setState(() {
            _end = d;
            _result = null;
          }),
        ),
        PickField<String>(
          label: l.reasonLabel,
          value: _reason,
          options: {'resigned': l.reasonResigned, 'contract_ended': l.reasonContractEnded, 'company_ended': l.reasonCompanyEnded},
          onChanged: (v) => setState(() => _reason = v),
        ),
        if (result != null && person != null)
          TotalsCard([
            (l.serviceLabel, Text(_service(context, result['years']), style: const TextStyle(fontWeight: FontWeight.w600))),
            (l.basicPay, person['basic']),
            if (result['amount'] != null) (l.gratuityDue, result['amount']),
          ]),
        if (result?['message'] != null) Text('${result!['message']}', style: _note),
        if (result?['capped'] == true) Text(l.gratuityCapped, style: _note),
        if (result != null) Text(l.reasonSameAmount, style: _note),
        ApButton(result == null ? l.calculate : l.done, loading: _busy, onPressed: _person == null ? null : (result == null ? _calculate : () => Navigator.of(context).pop())),
        Text(l.gratuityRules, style: _note),
      ],
    );
  }
}

/// Every payroll run, to open its payslips or its bank file.
class RunsIndexScreen extends StatelessWidget {
  const RunsIndexScreen({super.key, required this.payments});
  final bool payments;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BooksPage(
      title: payments ? l.paymentsTitle : l.payslipsTitle,
      path: (id) => '/payroll/$id',
      build_: (context, data, companyId) {
        final runs = rowsOf(data['runs']).where((r) => !payments || r['status'] == 'approved' || r['status'] == 'exported').toList();
        return [
          ApHero(title: payments ? l.paymentsTitle : l.payslipsTitle, size: 32),
          const SizedBox(height: AP.s3),
          if (runs.isEmpty)
            ApMessage(title: l.noRuns, icon: TI.payroll)
          else ...[
            // The newest month lists its people; older months are one row each, as on the board.
            ApSectionTitle(monthText(context, runs.first['period'])),
            _People(companyId: companyId, run: runs.first, payments: payments),
            for (final r in runs.skip(1)) ...[
              ApSectionTitle(monthText(context, r['period'])),
              CardList([
                ApRow(
                  title: payments ? l.paymentsTitle : l.payslipCount(r['employees'] as int? ?? 0),
                  subtitle: l.totalOf(money(r['net'])),
                  icon: payments ? TI.bank : TI.documents,
                  onTap: () => context.go('/books/payroll/runs/${r['id']}/${payments ? 'payments' : 'payslips'}'),
                ),
              ]),
            ],
          ],
        ];
      },
    );
  }
}

/// One month's people: who was paid what, with the payslip or the payment status.
class _People extends ConsumerWidget {
  const _People({required this.companyId, required this.run, required this.payments});
  final String companyId;
  final Json run;
  final bool payments;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final id = run['id'];
    final open = '/books/payroll/runs/$id/${payments ? 'payments' : 'payslips'}';
    final data = ref.watch(remoteProvider('/payroll/$companyId/runs/$id/${payments ? 'payments' : 'payslips'}')).value;
    final rows = rowsOf(data?[payments ? 'employees' : 'payslips']);
    // Not loaded yet, or nothing to list: one row that opens the month.
    if (rows.isEmpty) {
      return CardList([
        ApRow(
          title: payments ? l.paymentsTitle : l.payslipCount(run['employees'] as int? ?? 0),
          subtitle: l.totalOf(money(run['net'])),
          icon: payments ? TI.bank : TI.documents,
          onTap: () => context.go(open),
        ),
      ]);
    }
    return CardList([
      for (final r in rows)
        ApRow(
          title: '${r['name']}',
          subtitle: payments ? null : l.netOf(money(r['net'])),
          icon: payments ? TI.customers : TI.documents,
          trailing: payments
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Money(r['net'], bold: true),
                    const SizedBox(height: 2),
                    switch (r['status']) {
                      'verified' => ApBadge(l.checkedPaid, kind: BadgeKind.pos),
                      'reported' => ApBadge(l.recordedPaid, kind: BadgeKind.info),
                      'failed' => ApBadge(l.paymentFailed, kind: BadgeKind.neg),
                      _ => ApBadge(l.statusUnpaid, kind: BadgeKind.warn),
                    },
                  ],
                )
              : Icon(TI.download, size: 19, color: AP.t3),
          onTap: () => context.go(open),
        ),
    ]);
  }
}

/// The owner types in how much they have put aside for gratuity; the app only keeps the figure.
class _SetAside extends ConsumerStatefulWidget {
  const _SetAside(this.companyId, this.current);
  final String companyId;
  final Object? current;
  @override
  ConsumerState<_SetAside> createState() => _SetAsideState();
}

class _SetAsideState extends ConsumerState<_SetAside> {
  late final _amount = TextEditingController(text: widget.current is num ? ((widget.current! as num) / 100).toStringAsFixed(2) : '');
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    final typed = cleanPrice(_amount.text);
    if (typed == null) return setState(() => _error = l.numbersOnly);
    setState(() {
      _busy = true;
      _error = null;
    });
    final done = await attempt(context, () => ref.read(workspaceProvider).post('/payroll/${widget.companyId}/gratuity', {'amount': typed}));
    if (!mounted) return;
    if (done) {
      ref.invalidate(remoteProvider);
      return Navigator.of(context).pop();
    }
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SheetForm(
      children: [
        Text(l.setAsideNote, style: _note),
        ApField(label: '${l.setAsideLabel} (AED)', controller: _amount, keyboard: const TextInputType.numberWithOptions(decimal: true), error: _error),
        ApButton(l.save, loading: _busy, onPressed: _save),
      ],
    );
  }
}

class _CorrectionReason extends StatefulWidget {
  const _CorrectionReason();
  @override
  State<_CorrectionReason> createState() => _CorrectionReasonState();
}

class _CorrectionReasonState extends State<_CorrectionReason> {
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
        ApTextField(controller: _text, maxLines: 3, maxLength: 500, decoration: InputDecoration(labelText: l.whatToCorrect, counterText: '')),
        if (_error != null) FormError(_error!),
        ApButton(l.markCorrection, onPressed: () => _text.text.trim().isEmpty ? setState(() => _error = l.whatToCorrect) : Navigator.pop(context, _text.text.trim())),
      ],
    );
  }
}
