import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/chrome.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import '../shell/nav.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'invoice_screens.dart';
import 'forms.dart';
import 'money.dart';

/// One Books page about the chosen company, from one GET.
class BooksPage extends StatelessWidget {
  const BooksPage({
    super.key,
    required this.title,
    required this.path,
    required this.build_,
  });
  final String title;
  final String Function(String companyId) path;
  final List<Widget> Function(BuildContext context, Json data, String companyId)
  build_;

  @override
  Widget build(BuildContext context) => CompanyPage(
    title: title,
    body: (company) => Remote(
      path(company.id),
      builder: (data, refresh) => ApScroll(
        maxWidth: 860,
        onRefresh: refresh,
        children: build_(context, data, company.id),
      ),
    ),
  );
}

/// Under the figures on a phone: the three things people add, and the latest invoices.
class _QuickBooks extends ConsumerWidget {
  const _QuickBooks(this.companyId);
  final String companyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final data = ref.watch(remoteProvider('/books/$companyId/invoices')).value;
    if (data == null) return const SizedBox.shrink();
    final invoices = rowsOf(data['invoices']).take(3).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (data['canDraft'] == true) ...[
          const SizedBox(height: AP.s3),
          Row(
            children: [
              Expanded(child: ApButton(l.newInvoice, icon: TI.plus, onPressed: () => context.go('/books/invoices/new'))),
              const SizedBox(width: AP.s2),
              Expanded(child: ApButton(l.addBill, kind: BtnKind.secondary, onPressed: () => context.go('/books/bills/new'))),
            ],
          ),
          const SizedBox(height: AP.s2),
          ApButton(l.addExpense, kind: BtnKind.secondary, onPressed: () => context.go('/books/expenses/new')),
        ],
        if (invoices.isNotEmpty) ...[
          ApSectionTitle(l.navInvoices, action: l.seeAll, onAction: () => context.go('/books/invoices')),
          CardList([
            for (final i in invoices)
              ApRow(
                title: '${i['customer']}',
                subtitle: joined(['${i['number']}', dayText(context, i['issueDate'])]),
                icon: TI.invoices,
                trailing: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [Money(i['total']), const SizedBox(height: 4), invoiceBadge(l, i['status'])],
                ),
                onTap: () => context.go('/books/invoices/${i['id']}'),
              ),
          ]),
        ],
      ],
    );
  }
}

/// Cash, what is owed both ways, and this year's profit.
class BooksOverviewScreen extends StatelessWidget {
  const BooksOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BooksPage(
      title: l.navBooks,
      path: (id) => '/books/$id',
      build_: (context, data, companyId) {
        final cash = rowsOf(
          data['bank'],
        ).fold<int>(0, (sum, a) => sum + (a['balance'] as num? ?? 0).round());
        final profit = data['profit'] as Map?;
        return [
          if (ScreenSize.of(context) == ScreenSize.phone)
            Consumer(
              builder: (context, ref, _) => ApHero(
                script: l.handBooks,
                title: l.navBooks,
                sub: ref.watch(currentCompanyProvider)?.name,
              ),
            ),
          if (ScreenSize.of(context) == ScreenSize.phone)
            ApStats([
              (l.cashAndBank, Money(cash, size: 24, weight: FontWeight.w300)),
              (
                l.owedToYou,
                Money(
                  (data['receivable'] as Map?)?['total'] ?? 0,
                  size: 24,
                  weight: FontWeight.w300,
                ),
              ),
              (
                l.youOwe,
                Money(
                  (data['payable'] as Map?)?['total'] ?? 0,
                  size: 24,
                  weight: FontWeight.w300,
                ),
              ),
              if (profit != null)
                (
                  l.profitThisYear,
                  Money(profit['net'], size: 24, weight: FontWeight.w300),
                ),
            ])
          else
            TotalsCard([
              (l.cashAndBank, cash),
              (l.owedToYou, (data['receivable'] as Map?)?['total'] ?? 0),
              (l.youOwe, (data['payable'] as Map?)?['total'] ?? 0),
              if (profit != null) (l.profitThisYear, profit['net']),
            ]),
          if (ScreenSize.of(context) == ScreenSize.phone) _QuickBooks(companyId),
          if (ScreenSize.of(context) == ScreenSize.tablet)
            const AreaMenu('/books'),
        ];
      },
    );
  }
}

class BankScreen extends StatelessWidget {
  const BankScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BooksPage(
      title: l.navBank,
      path: (id) => '/books/$id',
      build_: (context, data, _) {
        final accounts = rowsOf(data['bank']);
        if (accounts.isEmpty)
          return [ApMessage(title: l.noAccounts, icon: TI.bank)];
        final phone = ScreenSize.of(context) == ScreenSize.phone;
        return [
          if (phone) ...[
            ApHero(script: l.handBank, title: l.navBank),
            const SizedBox(height: AP.s3),
            Column(children: [
              for (final a in accounts)
                ApRecord(
                  title: '${a['name']}',
                  fields: [
                    (l.recAccount, Text('${a['code']}')),
                    (l.recBalance, Money(a['balance'], bold: true)),
                  ],
                  onTap: () => context.go('/books/bank/${a['code']}'),
                ),
            ]),
          ] else
            CardList([
              for (final a in accounts)
                ApRow(
                  title: '${a['name']}',
                  subtitle: '${a['code']}',
                  icon: TI.bank,
                  trailing: Money(a['balance'], bold: true),
                  onTap: () => context.go('/books/bank/${a['code']}'),
                ),
            ]),
        ];
      },
    );
  }
}

class StatementScreen extends StatelessWidget {
  const StatementScreen(this.code, {super.key});
  final String code;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BooksPage(
      title: l.statementTitle,
      path: (id) => '/books/$id/bank/${Uri.encodeComponent(code)}',
      build_: (context, data, _) {
        final entries = rowsOf(data['entries']);
        return [
          if (ScreenSize.of(context) == ScreenSize.phone)
            Padding(
              padding: const EdgeInsets.only(top: AP.s2),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Money(data['balance'], size: 40, weight: FontWeight.w300),
                const SizedBox(height: 4),
                Consumer(
                  builder: (context, ref, _) {
                    // The account's name comes with the overview.
                    final company = ref.watch(currentCompanyProvider)?.id;
                    final bank = rowsOf(ref.watch(remoteProvider('/books/$company')).value?['bank']);
                    final name = bank.where((a) => '${a['code']}' == code).firstOrNull?['name'];
                    return Text(joined([name ?? l.balanceLabel, code]), style: const TextStyle(fontSize: 14.5, color: AP.t2));
                  },
                ),
              ]),
            )
          else
            TotalsCard([(l.balanceLabel, data['balance'])]),
          const SizedBox(height: AP.s3),
          if (entries.isEmpty)
            ApMessage(title: l.noEntries, icon: TI.bank)
          else
            for (final (month, group) in _byMonth(context, entries)) ...[
              ApSectionTitle(month),
              CardList([
                for (final e in group)
                  ApRow(
                    title: '${e['party']}'.isEmpty
                        ? '${e['ref']}'
                        : '${e['party']}',
                    subtitle: joined([dayText(context, e['date']), e['ref']]),
                    icon: (e['in'] as num? ?? 0) > 0 ? TI.download : TI.upload,
                    trailing: (e['in'] as num? ?? 0) > 0
                        ? Money(e['in'], bold: true, color: AP.pos)
                        : Money(-(e['out'] as num? ?? 0), bold: true),
                  ),
              ]),
            ],
        ];
      },
    );
  }
}

/// Entries under the month they happened in, newest first as they arrive.
List<(String, List<Json>)> _byMonth(BuildContext context, List<Json> entries) {
  final format = MaterialLocalizations.of(context);
  final groups = <String, List<Json>>{};
  for (final e in entries) {
    final at = DateTime.tryParse('${e['date']}');
    groups.putIfAbsent(at == null ? '' : format.formatMonthYear(at), () => []).add(e);
  }
  return [for (final g in groups.entries) (g.key, g.value)];
}

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return BooksPage(
      title: l.navReports,
      path: (id) => '/books/$id',
      build_: (context, data, _) {
        final profit = data['profit'] as Map?;
        final sheet = data['balance'] as Map?;
        List<Widget> ageing(String title, Object? value) {
          final a = value as Map?;
          if (a == null) return const [];
          return [
            ApSectionTitle(title),
            TotalsCard([
              (l.notYetDue, a['current']),
              (l.late30, a['days30']),
              (l.late60, a['days60']),
              (l.late90, a['days90']),
              (l.lateOlder, a['older']),
              (l.totalAmount, a['total']),
            ]),
          ];
        }

        final phone = ScreenSize.of(context) == ScreenSize.phone;
        return [
          if (phone) ...[
            ApHero(
              script: l.handReports,
              title: l.navReports,
              sub:
                  '${dayText(context, data['from'])} – ${dayText(context, data['to'])}',
            ),
            const SizedBox(height: AP.s3),
            if (profit != null)
              ApStats([
                (
                  l.incomeLabel,
                  Money(profit['income'], size: 22, weight: FontWeight.w300),
                ),
                (
                  l.expensesLabel,
                  Money(profit['expense'], size: 22, weight: FontWeight.w300),
                ),
                (
                  l.profitLabel,
                  Money(profit['net'], size: 22, weight: FontWeight.w300),
                ),
                if (((profit['income'] as num?) ?? 0) > 0)
                  (
                    l.marginLabel,
                    Text(
                      '${(((profit['net'] as num? ?? 0) / (profit['income'] as num)) * 100).round()}%',
                    ),
                  ),
              ]),
          ],
          if (phone) ...[
            ApSectionTitle(l.openAReport),
            CardList([
              for (final (title, note, icon, rows) in [
                (l.profitAndLoss, l.profitAndLossNote, TI.reports, profit == null ? null : [(l.incomeLabel, profit['income']), (l.expensesLabel, profit['expense']), (l.profitLabel, profit['net'])]),
                (l.balanceSheet, l.balanceSheetNote, TI.books, sheet == null ? null : [(l.assetsLabel, sheet['assets']), (l.liabilitiesLabel, sheet['liabilities']), (l.equityLabel, sheet['equity'])]),
                (l.owedToYou, l.receivablesNote, TI.invoices, _ages(l, data['receivable'])),
                (l.youOwe, l.payablesNote, TI.bills, _ages(l, data['payable'])),
              ])
                ApRow(
                  title: title,
                  subtitle: note,
                  icon: icon,
                  trailing: const Icon(TI.chevronForward, size: 18, color: AP.t3),
                  onTap: () => showApSheet<void>(
                    context,
                    title: title,
                    builder: (_) => rows == null ? Text(l.nothingPosted, style: const TextStyle(color: AP.t2)) : TotalsCard(rows),
                  ),
                ),
            ]),
          ] else ...[
            ApSectionTitle(
              joined([
                l.profitAndLoss,
                '${dayText(context, data['from'])} – ${dayText(context, data['to'])}',
              ]),
            ),
            if (profit == null)
              Text(l.nothingPosted, style: const TextStyle(color: AP.t2))
            else
              TotalsCard([
                (l.incomeLabel, profit['income']),
                (l.expensesLabel, profit['expense']),
                (l.profitLabel, profit['net']),
              ]),
            if (sheet != null) ...[
            ApSectionTitle(l.balanceSheet),
            TotalsCard([
              (l.assetsLabel, sheet['assets']),
              (l.liabilitiesLabel, sheet['liabilities']),
              (l.equityLabel, sheet['equity']),
            ]),
            if (sheet['balances'] == false)
              Text(l.sheetNotBalanced, style: const TextStyle(color: AP.neg)),
          ],
          ...ageing(l.owedToYou, data['receivable']),
          ...ageing(l.youOwe, data['payable']),
          ],
          if (sheet?['balances'] == false && phone)
            Text(l.sheetNotBalanced, style: const TextStyle(color: AP.neg)),
        ];
      },
    );
  }
}

/// This quarter and the three before it, as (first day, last day).
List<(String, String)> recentQuarters(DateTime today) => [
  for (var back = 0; back < 4; back++)
    () {
      final month = ((today.month - 1) ~/ 3) * 3 + 1 - back * 3;
      String day(DateTime d) => d.toIso8601String().substring(0, 10);
      return (
        day(DateTime.utc(today.year, month)),
        day(DateTime.utc(today.year, month + 3, 0)),
      );
    }(),
];

List<(String, Object?)>? _ages(AppLocalizations l, Object? value) {
  final a = value as Map?;
  if (a == null) return null;
  return [(l.notYetDue, a['current']), (l.late30, a['days30']), (l.late60, a['days60']), (l.late90, a['days90']), (l.lateOlder, a['older']), (l.totalAmount, a['total'])];
}

class VatScreen extends ConsumerStatefulWidget {
  const VatScreen({super.key});
  @override
  ConsumerState<VatScreen> createState() => _VatScreenState();
}

class _VatScreenState extends ConsumerState<VatScreen> {
  final _quarters = recentQuarters(DateTime.now());
  int _chosen = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (start, end) = _quarters[_chosen];
    return BooksPage(
      title: l.navVat,
      path: (id) => sharedBooks(id, 'vat201?start=$start&end=$end'),
      build_: (context, data, companyId) {
        final report = (data['report'] as Map?) ?? const {};
        Object? row(String box, String field) =>
            (report[box] as Map?)?[field] ?? 0;
        return [
          const SizedBox(height: AP.s3),
          if (ScreenSize.of(context) == ScreenSize.phone) ...[
            ApHero(
              script: l.handVat,
              title: l.navVat,
              sub:
                  '${dayText(context, _quarters[_chosen].$1)} – ${dayText(context, _quarters[_chosen].$2)}',
            ),
            _VatRegistration(companyId: companyId, past: false),
            const SizedBox(height: AP.s3),
            Wrap(
              spacing: AP.s2,
              runSpacing: AP.s2,
              children: [
                for (var i = 0; i < _quarters.length; i++)
                  ChoiceChip(
                    label: Text(
                      '${dayText(context, _quarters[i].$1)} – ${dayText(context, _quarters[i].$2)}',
                    ),
                    selected: i == _chosen,
                    onSelected: (_) => setState(() => _chosen = i),
                  ),
              ],
            ),
            const SizedBox(height: AP.s3),
            ApStats([
              (
                l.vatOnSales,
                Money(
                  report['box12DueMinor'] ?? 0,
                  size: 22,
                  weight: FontWeight.w300,
                ),
              ),
              (
                l.vatToRecover,
                Money(
                  report['box13RecoverableMinor'] ?? 0,
                  size: 22,
                  weight: FontWeight.w300,
                ),
              ),
              (
                l.vatPayable,
                Money(
                  report['box14PayableMinor'] ?? 0,
                  size: 22,
                  weight: FontWeight.w300,
                ),
              ),
            ]),
          ] else ...[
            Wrap(
              spacing: AP.s2,
              runSpacing: AP.s2,
              children: [
                for (var i = 0; i < _quarters.length; i++)
                  ChoiceChip(
                    label: Text('${dayText(context, _quarters[i].$1)} – ${dayText(context, _quarters[i].$2)}'),
                    selected: i == _chosen,
                    onSelected: (_) => setState(() => _chosen = i),
                  ),
              ],
            ),
            const SizedBox(height: AP.s3),
            TotalsCard([
              (l.vatOnSales, report['box12DueMinor'] ?? 0),
              (l.vatToRecover, report['box13RecoverableMinor'] ?? 0),
              (l.vatPayable, report['box14PayableMinor'] ?? 0),
            ]),
          ],
          _VatRegistration(companyId: companyId, past: true),
          ApSectionTitle(l.vatSupplies),
          TotalsCard([
            (l.totalSupplies, row('box8Total', 'amountMinor')),
            (l.vatZero, row('box3ZeroRated', 'amountMinor')),
            (l.vatExempt, row('box4Exempt', 'amountMinor')),
            (l.totalPurchases, row('box11Total', 'amountMinor')),
          ]),
          const SizedBox(height: AP.s3),
          Text(
            l.vatFileOnWebsite,
            style: const TextStyle(color: AP.t2, fontSize: 13),
          ),
        ];
      },
    );
  }
}

/// What is on record about this company's VAT: the number, the next return, and the ones already filed.
class _VatRegistration extends ConsumerWidget {
  const _VatRegistration({required this.companyId, required this.past});
  final String companyId;

  /// False: the number and next return, under the title. True: the returns already filed, at the end.
  final bool past;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final vat = ref.watch(remoteProvider('/companies/$companyId')).value?['vat'] as Map?;
    if (vat == null) return const SizedBox.shrink();
    final returns = rowsOf(vat['returns']);
    final next = returns.where((r) => r['status'] != 'filed' && r['status'] != 'cancelled' && r['status'] != 'not_required').lastOrNull;
    final filed = returns.where((r) => r['status'] == 'filed').toList();
    final month = DateFormat.MMM(Localizations.localeOf(context).languageCode);
    String period(Json r) {
      final a = DateTime.tryParse('${r['periodStart']}'), b = DateTime.tryParse('${r['periodEnd']}');
      return a == null || b == null ? '' : l.periodRange(month.format(a), '${month.format(b)} ${b.year}');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!past && (vat['trn'] != null || next != null)) ...[
          const SizedBox(height: AP.s3),
          ApCard(
            padding: const EdgeInsets.all(AP.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (vat['trn'] != null) Text('${l.trnLabel} ${vat['trn']}', style: const TextStyle(fontWeight: FontWeight.w500)),
                if (next != null) ...[
                  const SizedBox(height: 4),
                  Wrap(spacing: AP.s2, crossAxisAlignment: WrapCrossAlignment.center, children: [
                    Text('${l.nextReturn}: ${period(next)}', style: const TextStyle(color: AP.t2, fontSize: 13)),
                    if (next['dueDate'] != null)
                      ApBadge('${l.dueOn} ${dayText(context, next['dueDate'])}', kind: (next['days'] as num? ?? 99) < 0 ? BadgeKind.neg : BadgeKind.warn),
                    if (next['days'] is num && (next['days'] as num) >= 0) Text(l.daysLeft(next['days'] as int), style: const TextStyle(color: AP.t2, fontSize: 13)),
                  ]),
                ],
              ],
            ),
          ),
        ],
        if (past && filed.isNotEmpty) ...[
          ApSectionTitle(l.pastReturns),
          CardList([
            for (final r in filed)
              Consumer(
                builder: (context, ref, _) {
                  // The amount is the figure the books give for that period.
                  final report = ref.watch(remoteProvider(sharedBooks(companyId, 'vat201?start=${r['periodStart']}&end=${r['periodEnd']}'))).value?['report'] as Map?;
                  return ApRow(
                    title: period(r),
                    subtitle: r['filedOn'] == null ? null : '${l.filedOn} ${dayText(context, r['filedOn'])}',
                    icon: TI.vat,
                    trailing: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (report != null) Money(report['box14PayableMinor'] ?? 0, bold: true),
                        const SizedBox(height: 2),
                        ApBadge(l.filedLabel, kind: BadgeKind.pos),
                      ],
                    ),
                  );
                },
              ),
          ]),
        ],
      ],
    );
  }
}

class CustomersScreen extends ConsumerWidget {
  const CustomersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return BooksPage(
      title: l.navCustomers,
      path: (id) => sharedBooks(id, 'contacts?role=customer&limit=200'),
      build_: (context, data, companyId) {
        final rows = rowsOf(
          data['contacts'],
        ).where((c) => c['status'] != 'archived').toList();
        return [
          ApButton(
            l.addCustomer,
            icon: TI.plus,
            onPressed: () async {
              final added = await showApSheet<bool>(
                context,
                title: l.addCustomer,
                builder: (_) => _NewCustomer(companyId),
              );
              if (added == true) ref.invalidate(remoteProvider);
            },
          ),
          const SizedBox(height: AP.s4),
          if (rows.isEmpty)
            ApMessage(title: l.noCustomers, icon: TI.customers)
          else
            Consumer(
              builder: (context, ref, _) {
                final invoices = rowsOf(ref.watch(remoteProvider('/books/$companyId/invoices')).value?['invoices']);
                // The list stops at 200, so past that a total could be short: show none.
                final complete = invoices.length < 200;
                return CardList([
                  for (final c in rows)
                    _customerRow(context, ref, companyId, c, complete ? invoices : const []),
                ]);
              },
            ),
        ];
      },
    );
  }
}

Widget _customerRow(BuildContext context, WidgetRef ref, String companyId, Json c, List<Json> invoices) {
  final l = context.l10n;
  var owed = 0;
  var late = false;
  for (final i in invoices) {
    if ('${i['customer']}' != '${c['legalName']}' || !const ['unpaid', 'part_paid', 'overdue'].contains(i['status'])) continue;
    owed += (i['remaining'] as num? ?? i['total'] as num? ?? 0).toInt();
    late = late || i['status'] == 'overdue';
  }
  final reach = ['${c['email'] ?? ''}', '${c['phone'] ?? ''}'].where((v) => v.isNotEmpty);
  return ApRow(
    title: '${c['legalName']}',
    subtitle: reach.isEmpty ? null : reach.first,
    icon: TI.company,
    trailing: owed == 0
        ? null
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Money(owed, bold: true),
              const SizedBox(height: 4),
              late ? ApBadge(l.statusOverdue, kind: BadgeKind.neg) : ApBadge(l.owesLabel, kind: BadgeKind.warn),
            ],
          ),
    onTap: () async {
      final changed = await showApSheet<bool>(context, title: l.editCustomer, builder: (_) => _NewCustomer(companyId, existing: c));
      if (changed == true) ref.invalidate(remoteProvider);
    },
  );
}

class _NewCustomer extends ConsumerStatefulWidget {
  const _NewCustomer(this.companyId, {this.existing});
  final String companyId;
  final Json? existing;
  @override
  ConsumerState<_NewCustomer> createState() => _NewCustomerState();
}

class _NewCustomerState extends ConsumerState<_NewCustomer> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _trn = TextEditingController();
  final _address = TextEditingController();
  bool _busy = false;
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    String saved(String key) => '${widget.existing?[key] ?? ''}';
    _name.text = saved('legalName');
    _email.text = saved('email');
    _phone.text = saved('phone');
    _trn.text = saved('trn');
    _address.text = saved('addressLine');
  }

  Future<void> _remove() async {
    final id = widget.existing!['id'];
    final gone = await removeRecord(
      context,
      name: '${widget.existing!['legalName']}',
      remove: () => ref
          .read(workspaceProvider)
          .post(
            sharedBooks(widget.companyId, 'contacts/$id/archive'),
            const {},
          ),
    );
    if (gone && mounted) Navigator.of(context).pop(true);
  }

  @override
  void dispose() {
    for (final field in [_name, _email, _phone, _trn, _address]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    if (_name.text.trim().length < 2 || _address.text.trim().length < 2)
      return setState(() => _missing = true);
    setState(() => _busy = true);
    // What this form does not show is sent back as it was.
    final old = widget.existing;
    final contact = <String, dynamic>{
      for (final (key, fallback) in const [
        ('contactPerson', ''),
        ('country', 'AE'),
        ('paymentTerms', 'Net 30 days'),
        ('roles', 'customer'),
        ('openingBalance', '0.00'),
        ('currency', 'AED'),
      ])
        key: old?[key] ?? fallback,
      'defaultExpenseCategory': old?['defaultExpenseCategory'],
      'legalName': _name.text.trim(),
      'email': _email.text.trim(),
      'phone': _phone.text.trim(),
      'addressLine': _address.text.trim(),
      'trn': _trn.text.trim(),
    };
    final body = {'apiVersion': 'v1', 'contact': contact};
    final done = await attempt(context, () {
      final workspace = ref.read(workspaceProvider);
      return old == null
          ? workspace.post(sharedBooks(widget.companyId, 'contacts'), body)
          : workspace.patch(
              sharedBooks(widget.companyId, 'contacts/${old['id']}'),
              body,
            );
    });
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ApField(label: l.customerName, controller: _name, autofocus: true),
          const SizedBox(height: AP.s3),
          ApField(
            label: l.addressLabel,
            controller: _address,
            error: _missing ? l.nameAndAddress : null,
          ),
          const SizedBox(height: AP.s3),
          ApField(
            label: l.emailOptional,
            controller: _email,
            keyboard: TextInputType.emailAddress,
          ),
          const SizedBox(height: AP.s3),
          ApField(
            label: l.phoneOptional,
            controller: _phone,
            keyboard: TextInputType.phone,
          ),
          const SizedBox(height: AP.s3),
          ApField(
            label: l.trnOptional,
            controller: _trn,
            keyboard: TextInputType.number,
          ),
          const SizedBox(height: AP.s4),
          ApButton(
            widget.existing == null ? l.save : l.saveChanges,
            loading: _busy,
            onPressed: _save,
          ),
          if (widget.existing != null) ...[
            const SizedBox(height: AP.s2),
            ApButton(
              l.removeLabel,
              icon: TI.trash,
              kind: BtnKind.ghost,
              onPressed: _remove,
            ),
          ],
        ],
      ),
    );
  }
}
