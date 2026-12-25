import 'sales_actions.dart' show fileSaverProvider, fileSharerProvider;
import '../../design/adaptive/date_sheet.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/chrome.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/search_list.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import '../company/firm_access.dart';
import '../shell/nav.dart';
import '../shell/section_add.dart' show PlaceGrid;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'bank_reconcile.dart';
import 'invoice_screens.dart';
import 'report_detail.dart';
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

/// The rest of the books, one tap further in.
List<String> _morePlaces(FirmAccess? firm) => [
  for (final path in const ['/books/bank', '/books/vat', '/books/payments-received', '/books/payments-made', '/books/credit-notes', '/books/vendor-credits', '/books/journals', '/books/profit-loss', '/books/reports', '/books/ledger', '/books/chart'])
    if (pathOpen(firm, path)) path,
];

void _more(BuildContext context, List<String> places) {
  final l = context.l10n;
  showApSheet<void>(
    context,
    title: l.booksMore,
    compact: true,
    builder: (sheet) => CardList([
      for (final path in places)
        ApRow(
          title: pageAt(path).label(l),
          icon: pageAt(path).icon,
          onTap: () {
            Navigator.of(sheet).pop();
            context.go(path);
          },
        ),
    ]),
  );
}

/// The four figures of the books and VAT so far, on one card.
class _Figures extends ConsumerWidget {
  const _Figures(this.companyId, {required this.cash, required this.receivable, required this.payable, this.profit});
  final String companyId;
  final Object? cash, receivable, payable, profit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final headline = ref.watch(remoteProvider('/books/$companyId/reports/overview')).value?['headline'];
    final extra = {for (final h in rowsOf(headline)) '${h['key']}': h};
    final invoices = extra['overdueInvoices'];
    final bills = extra['overdueBills'];
    final vat = extra['vatThisQuarter'];
    Widget? late(Json? h, String Function(int) words) {
      if (h == null) return null;
      final n = h['count'] as int? ?? 0;
      return Text(
        n == 0 ? words(0) : joined([words(n), money(h['minor'])]),
        style: TextStyle(fontSize: 12, color: n == 0 ? AP.t3 : AP.neg),
      );
    }

    final cells = [
      (l.cashAndBank, cash, null),
      if (profit != null) (l.profitThisYear, profit, null),
      (l.owedToYou, receivable, late(invoices, l.rptOverdueInvoices)),
      (l.youOwe, payable, late(bills, l.rptOverdueBills)),
    ];
    Widget cell((String, Object?, Widget?) c) => Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(c.$1, style: TextStyle(fontSize: 12.5, color: AP.t3)),
          const SizedBox(height: 4),
          FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Money(c.$2, size: 18, weight: FontWeight.w600)),
          if (c.$3 case final note?) ...[const SizedBox(height: 3), note],
        ],
      ),
    );
    return OutlineCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < cells.length; i += 2) ...[
            if (i > 0) Divider(height: 1, color: AP.line),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: cell(cells[i])),
                  if (i + 1 < cells.length) ...[VerticalDivider(width: 1, color: AP.line), Expanded(child: cell(cells[i + 1]))],
                ],
              ),
            ),
          ],
          if (vat?['minor'] != null) ...[
            Divider(height: 1, color: AP.line),
            InkWell(
              onTap: () => context.go('/books/vat'),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  child: Row(
                    children: [
                      Expanded(flex: 3, child: Text(l.rptVatThisQuarter, style: const TextStyle(fontSize: 13.5))),
                      const SizedBox(width: AP.s2),
                      Expanded(flex: 2, child: FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerEnd, child: Money(vat!['minor'], weight: FontWeight.w600))),
                      const SizedBox(width: 6),
                      Icon(TI.chevronForward, size: 18, color: AP.t3),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The latest invoices, under the places on a phone.
class _RecentInvoices extends ConsumerWidget {
  const _RecentInvoices(this.companyId);
  final String companyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final invoices = rowsOf(ref.watch(remoteProvider('/books/$companyId/invoices')).value?['invoices']).take(3).toList();
    if (invoices.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApSectionTitle(l.recentInvoices, action: l.seeAll, onAction: () => context.go('/books/invoices')),
        OutlineCard(
          child: Column(
            children: [
              for (final (n, i) in invoices.indexed) ...[
                if (n > 0) Divider(height: 1, color: AP.line),
                ApRow(
                  title: '${i['customer']}',
                  subtitle: joined(['${i['number']}', dayText(context, i['issueDate'])]),
                  trailing: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [Money(i['total']), const SizedBox(height: 4), invoiceBadge(l, i['status'])],
                  ),
                  onTap: () => context.go('/books/invoices/${i['id']}'),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Cash, what is owed both ways, and this year's profit.
class BooksOverviewScreen extends ConsumerWidget {
  const BooksOverviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final firm = firmOf(ref);
    final totals = seesTotals(firm);
    final more = _morePlaces(firm);
    return BooksPage(
      title: l.navBooks,
      path: (id) => '/books/$id',
      build_: (context, data, companyId) {
        final cash = rowsOf(
          data['bank'],
        ).fold<int>(0, (sum, a) => sum + (a['balance'] as num? ?? 0).round());
        final profit = data['profit'] as Map?;
        final phone = ScreenSize.of(context) == ScreenSize.phone;
        return [
          // Totals worked out from part of the books would be wrong, so they are not shown at all.
          if (!totals)
            const SizedBox.shrink()
          else if (phone)
            _Figures(companyId, cash: cash, receivable: (data['receivable'] as Map?)?['total'] ?? 0, payable: (data['payable'] as Map?)?['total'] ?? 0, profit: profit?['net'])
          else
            TotalsCard([
              (l.cashAndBank, cash),
              (l.owedToYou, (data['receivable'] as Map?)?['total'] ?? 0),
              (l.youOwe, (data['payable'] as Map?)?['total'] ?? 0),
              if (profit != null) (l.profitThisYear, profit['net']),
            ]),
          if (!phone && totals) _OverviewExtras(companyId),
          if (phone) ...[
            const SizedBox(height: AP.s2),
            PlaceGrid([for (final p in navAreas.firstWhere((a) => a.path == '/books').pages) if (p.path != '/books/profit-loss' && pathOpen(firm, p.path)) (p.icon, p.label(l), p.path)]),
            const SizedBox(height: AP.s2),
            if (more.isNotEmpty) OutlineCard(child: ApRow(title: l.booksMore, onTap: () => _more(context, more))),
            if (pathOpen(firm, '/books/invoices')) _RecentInvoices(companyId),
            // Room for the + over the end of the page.
            const SizedBox(height: 56),
          ],
          if (ScreenSize.of(context) == ScreenSize.tablet || (!totals && !phone))
            const AreaMenu('/books'),
        ];
      },
    );
  }
}

/// What the website overview also shows: overdue invoices and bills, and VAT so far this quarter.
class _OverviewExtras extends ConsumerWidget {
  const _OverviewExtras(this.companyId);
  final String companyId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final data = ref.watch(remoteProvider('/books/$companyId/reports/overview')).value;
    if (data == null) return const SizedBox.shrink();
    final figures = {for (final h in rowsOf(data['headline'])) '${h['key']}': h};
    final invoices = figures['overdueInvoices'];
    final bills = figures['overdueBills'];
    final vat = figures['vatThisQuarter'];
    final phone = ScreenSize.of(context) == ScreenSize.phone;
    final rows = <(String, Object?)>[
      if (invoices != null) (l.rptOverdueInvoices(invoices['count'] as int? ?? 0), invoices['minor']),
      if (bills != null) (l.rptOverdueBills(bills['count'] as int? ?? 0), bills['minor']),
      if (vat?['minor'] != null) (l.rptVatThisQuarter, vat!['minor']),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: AP.s3),
      child: phone
          ? ApStats([for (final (label, value) in rows) (label, Money(value, size: 24, weight: FontWeight.w600))])
          : TotalsCard(rows),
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
      build_: (context, data, companyId) {
        final accounts = rowsOf(data['bank']);
        final canEdit = data['canDraft'] == true || data['canPost'] == true;
        final add = Consumer(
          builder: (context, ref, _) => ApButton(
            l.bnkAddAccount,
            icon: TI.plus,
            kind: BtnKind.secondary,
            onPressed: () async {
              if (await addBankAccount(context, companyId)) ref.invalidate(remoteProvider);
            },
          ),
        );
        if (accounts.isEmpty) {
          return [ApMessage(title: l.noAccounts, icon: TI.bank), if (canEdit) add];
        }
        final phone = ScreenSize.of(context) == ScreenSize.phone;
        return [
          if (phone) ...[
            ApHero(script: l.handBank, title: l.navBank),
            const SizedBox(height: AP.s3),
            Text(l.bnkBookBalances, style: TextStyle(color: AP.t2)),
            const SizedBox(height: AP.s3),
            Column(children: [
              for (final a in accounts)
                ApRecord(
                  title: '${a['name']}',
                  fields: [
                    (l.recAccount, Text('${a['code']}')),
                    (l.recBalance, AccountMoney(a, partlyLabel: l.ledgerPartly)),
                  ],
                  onTap: () => context.go('/books/bank/${a['code']}'),
                ),
            ]),
          ] else
            CardList([
              for (final a in accounts)
                ApRow(
                  title: '${a['name']}',
                  subtitle: joined([a['code'], if ('${a['currency'] ?? 'AED'}' != 'AED') a['currency']]),
                  icon: TI.bank,
                  trailing: AccountMoney(a, partlyLabel: l.ledgerPartly),
                  onTap: () => context.go('/books/bank/${a['code']}'),
                ),
            ]),
          const SizedBox(height: AP.s3),
          Text(l.bnkNoFeeds, style: TextStyle(color: AP.t3, fontSize: 13)),
          if (canEdit) ...[const SizedBox(height: AP.s3), add],
        ];
      },
    );
  }
}

/// "AED 18,388.69 in the books", and how much of it has no EUR amount yet (older entries), as the website says it.
String _aedInBooks(AppLocalizations l, Json data) {
  final foreign = data['foreign'] as Map;
  final base = l.ledgerAedInBooks(money(data['balance']));
  return foreign['partly'] == true ? '$base · ${l.ledgerPartlyNote(money(foreign['unknownAed']), '${data['currency']}')}' : base;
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
      build_: (context, data, companyId) {
        final entries = rowsOf(data['entries']);
        final actions = Consumer(
          builder: (context, ref, _) => Padding(
            padding: const EdgeInsets.only(top: AP.s3),
            child: Row(
              children: [
                Expanded(child: ApButton(l.bnkReconcileButton, icon: TI.checkCircle, onPressed: () => context.go('/books/bank/${Uri.encodeComponent(code)}/reconcile'))),
                const SizedBox(width: AP.s3),
                Expanded(
                  child: ApButton(
                    l.renameLabel,
                    icon: TI.pencil,
                    kind: BtnKind.secondary,
                    onPressed: () async {
                      if (await renameBankAccount(context, ref, companyId, code)) ref.invalidate(remoteProvider);
                    },
                  ),
                ),
              ],
            ),
          ),
        );
        return [
          if (ScreenSize.of(context) == ScreenSize.phone)
            Padding(
              padding: const EdgeInsets.only(top: AP.s2),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (data['foreign'] is Map) ...[
                  // A EUR or USD account: its own currency first, the AED the books carry under it.
                  Text('${(data['foreign'] as Map)['text']}', style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w600)),
                  Text(_aedInBooks(l, data), style: TextStyle(fontSize: 13, color: AP.t3)),
                ] else
                  Money(data['balance'], size: 40, weight: FontWeight.w600),
                const SizedBox(height: 4),
                Consumer(
                  builder: (context, ref, _) {
                    // The account's name comes with the overview.
                    final company = ref.watch(currentCompanyProvider)?.id;
                    final bank = rowsOf(ref.watch(remoteProvider('/books/$company')).value?['bank']);
                    final name = bank.where((a) => '${a['code']}' == code).firstOrNull?['name'];
                    return Text(joined([name ?? l.balanceLabel, code]), style: TextStyle(fontSize: 14.5, color: AP.t2));
                  },
                ),
              ]),
            )
          else
            TotalsCard([
              if (data['foreign'] is Map) (l.balanceLabel, Text('${(data['foreign'] as Map)['text']}', style: const TextStyle(fontWeight: FontWeight.w700))),
              (data['foreign'] is Map ? l.ledgerInBooksAed : l.balanceLabel, data['balance']),
            ]),
          if (data['foreign'] is Map && (data['foreign'] as Map)['partly'] == true)
            Padding(padding: const EdgeInsets.only(top: AP.s2), child: Text(_aedInBooks(l, data), style: TextStyle(fontSize: 13, color: AP.t3))),
          actions,
          const SizedBox(height: AP.s3),
          if (entries.isEmpty)
            ApMessage(title: l.noEntries, icon: TI.bank)
          else
            SearchList(
              rows: entries,
              text: (e) => '${e['party']} ${e['ref']} ${dayText(context, e['date'])} ${amountWords(e['in'])} ${amountWords(e['out'])}',
              filters: [
                (l.listMoneyIn, (e) => (e['in'] as num? ?? 0) > 0),
                (l.listMoneyOut, (e) => (e['in'] as num? ?? 0) <= 0),
              ],
              builder: (shown) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (month, group) in _byMonth(context, shown)) ...[
                    ApSectionTitle(month),
                    CardList([
                      for (final e in group)
                        ApRow(
                          title: '${e['party']}'.isEmpty ? '${e['ref']}' : '${e['party']}',
                          subtitle: joined([dayText(context, e['date']), e['ref']]),
                          icon: (e['in'] as num? ?? 0) > 0 ? TI.download : TI.upload,
                          trailing: (e['in'] as num? ?? 0) > 0
                              ? Money(e['in'], bold: true, color: AP.pos)
                              : Money(-(e['out'] as num? ?? 0), bold: true),
                        ),
                    ]),
                  ],
                ],
              ),
            ),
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
                  Money(profit['income'], size: 22, weight: FontWeight.w600),
                ),
                (
                  l.expensesLabel,
                  Money(profit['expense'], size: 22, weight: FontWeight.w600),
                ),
                (
                  l.profitLabel,
                  Money(profit['net'], size: 22, weight: FontWeight.w600),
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
          ApSectionTitle(l.openAReport),
          CardList([
            for (final (kind, title, note, icon) in reportKinds(l))
              ApRow(title: title, subtitle: note, icon: icon, onTap: () => context.go('/books/reports/$kind')),
            ApRow(title: l.navLedger, subtitle: l.rptLedgerNote, icon: TI.books, onTap: () => context.go('/books/ledger')),
            ApRow(title: l.navChart, subtitle: l.rptChartNote, icon: TI.overview, onTap: () => context.go('/books/chart')),
          ]),
          if (!phone) ...[
            ApSectionTitle(
              joined([
                l.profitAndLoss,
                '${dayText(context, data['from'])} – ${dayText(context, data['to'])}',
              ]),
            ),
            if (profit == null)
              Text(l.nothingPosted, style: TextStyle(color: AP.t2))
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
            if (sheet['balances'] == false) ...[
              const SizedBox(height: AP.s2),
              UnbalancedHelp(difference: ((sheet['assets'] as num? ?? 0) - (sheet['liabilities'] as num? ?? 0) - (sheet['equity'] as num? ?? 0)).toInt()),
            ],
          ],
          ...ageing(l.owedToYou, data['receivable']),
          ...ageing(l.youOwe, data['payable']),
          ],
          if (sheet?['balances'] == false && phone) ...[
            const SizedBox(height: AP.s2),
            UnbalancedHelp(difference: ((sheet!['assets'] as num? ?? 0) - (sheet['liabilities'] as num? ?? 0) - (sheet['equity'] as num? ?? 0)).toInt()),
          ],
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


class VatScreen extends ConsumerStatefulWidget {
  const VatScreen({super.key});
  @override
  ConsumerState<VatScreen> createState() => _VatScreenState();
}

class _VatScreenState extends ConsumerState<VatScreen> {
  final _quarters = recentQuarters(DateTime.now());
  int _chosen = 0;
  /// A period of the person's own choosing (the website's Custom range).
  (String, String)? _custom;
  bool _busy = false;

  (String, String) get _period => _custom ?? _quarters[_chosen];

  String _path(String companyId) => '/books/$companyId/vat?start=${_period.$1}&end=${_period.$2}';

  Future<void> _pickCustom() async {
    final now = DateTime.now();
    final from = await showApDatePicker(context: context, initialDate: DateTime(now.year, now.month - 2), firstDate: DateTime(now.year - 6), lastDate: now);
    if (from == null || !mounted) return;
    final to = await showApDatePicker(context: context, initialDate: now.isBefore(from) ? from : now, firstDate: from, lastDate: DateTime(now.year + 1, 12, 31));
    if (to == null) return;
    setState(() => _custom = (isoDay(from), isoDay(to)));
  }

  Future<void> _file(String companyId, String format, {bool share = false}) async {
    if (_busy) return;
    setState(() => _busy = true);
    var saved = false;
    final ok = await attempt(context, () async {
      final answer = await ref.read(workspaceProvider).get('${_path(companyId)}&format=$format');
      final file = answer['file'] as Map?;
      if (file == null) return;
      saved = await ref.read(share ? fileSharerProvider : fileSaverProvider)('${file['fileName']}', base64Decode('${file['data']}'));
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok && saved && !share) toast(context, format == 'pdf' ? context.l10n.pdfSaved : context.l10n.rptFileSaved);
  }

  Future<void> _markFiled(String companyId, Json filing, String period) async {
    final l = context.l10n;
    final yes = await confirmFirst(context, title: l.vatMarkFiledTitle(period), body: l.vatMarkFiledBody, action: l.vatMarkFiled, icon: TI.checkCircle);
    if (!yes || !mounted) return;
    setState(() => _busy = true);
    final ok = await attempt(context, () => ref.read(workspaceProvider).post('/books/$companyId/vat', {'filingId': filing['id']}));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      toast(context, l.vatMarkedFiled);
      ref.invalidate(remoteProvider);
    }
  }

  Widget _chips(BuildContext context) {
    final l = context.l10n;
    return Wrap(
      spacing: AP.s2,
      runSpacing: AP.s2,
      children: [
        for (var i = 0; i < _quarters.length; i++)
          ChoiceChip(
            label: Text('${dayText(context, _quarters[i].$1)} – ${dayText(context, _quarters[i].$2)}'),
            selected: _custom == null && i == _chosen,
            onSelected: (_) => setState(() {
              _custom = null;
              _chosen = i;
            }),
          ),
        ChoiceChip(
          label: Text(_custom == null ? l.rptPeriodCustom : '${dayText(context, _custom!.$1)} – ${dayText(context, _custom!.$2)}'),
          selected: _custom != null,
          onSelected: (_) => _pickCustom(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final (start, end) = _period;
    return BooksPage(
      title: l.navVat,
      path: _path,
      build_: (context, data, companyId) {
        final report = (data['report'] as Map?) ?? const {};
        Object? row(String box, String field) => (report[box] as Map?)?[field] ?? 0;
        final phone = ScreenSize.of(context) == ScreenSize.phone;
        // Every box of the VAT 201 return, as the website worksheet: amount, VAT and adjustments.
        Widget box(String number, String label, Object? value, {Object? vat, bool strong = false}) => ApRow(
          title: label,
          subtitle: vat == null ? '${l.vatBox} $number' : '${l.vatBox} $number · ${l.vatLabel} ${money(vat)}',
          trailing: Money(value, bold: strong),
        );
        final boxes = <Widget>[
          for (final b in rowsOf(report['box1']))
            box('${b['box']}', l.vatBoxStandardIn('${b['emirate']}'), (b['row'] as Map?)?['amountMinor'], vat: (b['row'] as Map?)?['vatMinor']),
          if ((report['unassignedCount'] as num? ?? 0) > 0)
            box('1', l.vatBoxStandardNoEmirate, row('box1Unassigned', 'amountMinor'), vat: row('box1Unassigned', 'vatMinor')),
          box('4', l.vatZero, row('box3ZeroRated', 'amountMinor')),
          box('5', l.vatExempt, row('box4Exempt', 'amountMinor')),
          box('8', l.vatBoxTotalOutputs, row('box8Total', 'amountMinor'), vat: row('box8Total', 'vatMinor'), strong: true),
          box('9', l.vatBoxExpenses, row('box9Expenses', 'amountMinor'), vat: row('box9Expenses', 'vatMinor')),
          box('11', l.vatBoxTotalInputs, row('box11Total', 'amountMinor'), vat: row('box11Total', 'vatMinor'), strong: true),
          box('12', l.vatOnSales, report['box12DueMinor'] ?? 0),
          box('13', l.vatToRecover, report['box13RecoverableMinor'] ?? 0),
          box('14', l.vatPayable, report['box14PayableMinor'] ?? 0, strong: true),
        ];
        final filings = rowsOf(data['filings']);
        final month = DateFormat.MMM(Localizations.localeOf(context).languageCode);
        String period(Json r) {
          final a = DateTime.tryParse('${r['periodStart']}'), b = DateTime.tryParse('${r['periodEnd']}');
          return a == null || b == null ? '' : l.periodRange(month.format(a), '${month.format(b)} ${b.year}');
        }
        return [
          const SizedBox(height: AP.s3),
          if (phone) ...[
            ApHero(script: l.handVat, title: l.navVat, sub: '${dayText(context, start)} – ${dayText(context, end)}'),
            _VatRegistration(companyId: companyId, past: false),
            const SizedBox(height: AP.s3),
          ],
          _chips(context),
          const SizedBox(height: AP.s3),
          if (phone)
            ApStats([
              (l.vatOnSales, Money(report['box12DueMinor'] ?? 0, size: 22, weight: FontWeight.w600)),
              (l.vatToRecover, Money(report['box13RecoverableMinor'] ?? 0, size: 22, weight: FontWeight.w600)),
              (l.vatPayable, Money(report['box14PayableMinor'] ?? 0, size: 22, weight: FontWeight.w600)),
            ])
          else
            TotalsCard([
              (l.vatOnSales, report['box12DueMinor'] ?? 0),
              (l.vatToRecover, report['box13RecoverableMinor'] ?? 0),
              (l.vatPayable, report['box14PayableMinor'] ?? 0),
            ]),
          ApSectionTitle(l.vatReturnTitle),
          CardList(boxes),
          if ((report['unassignedCount'] as num? ?? 0) > 0)
            Padding(
              padding: const EdgeInsets.only(top: AP.s2),
              child: Text(l.vatUnassignedNote((report['unassignedCount'] as num).toInt()), style: TextStyle(color: AP.neg, fontSize: 12.5)),
            ),
          const SizedBox(height: AP.s2),
          Text(l.vatWorkingPaper((report['documentCount'] as num? ?? 0).toInt()), style: TextStyle(color: AP.t3, fontSize: 12.5)),
          const SizedBox(height: AP.s3),
          Row(children: [
            Expanded(child: ApButton(l.savePdfLabel, icon: TI.download, kind: BtnKind.secondary, loading: _busy, onPressed: () => _file(companyId, 'pdf'))),
            const SizedBox(width: AP.s3),
            Expanded(child: ApButton(l.shareLabel, icon: TI.share, kind: BtnKind.secondary, onPressed: _busy ? null : () => _file(companyId, 'pdf', share: true))),
          ]),
          const SizedBox(height: AP.s2),
          Row(children: [
            Expanded(child: ApButton(l.rptExportCsv, icon: TI.download, kind: BtnKind.ghost, onPressed: _busy ? null : () => _file(companyId, 'csv'))),
            const SizedBox(width: AP.s3),
            Expanded(child: ApButton(l.rptExportExcel, icon: TI.download, kind: BtnKind.ghost, onPressed: _busy ? null : () => _file(companyId, 'xlsx'))),
          ]),
          // The returns on record: filed ones, and Mark as filed for the open ones (owner, as on the website).
          if (filings.isNotEmpty) ...[
            ApSectionTitle(l.vatReturnsOnRecord),
            CardList([
              for (final f in filings)
                ApRow(
                  title: period(f),
                  subtitle: f['status'] == 'filed'
                      ? (f['filedOn'] == null ? l.filedLabel : '${l.filedOn} ${dayText(context, f['filedOn'])}')
                      : (f['dueDate'] == null ? null : '${l.dueOn} ${dayText(context, f['dueDate'])}'),
                  icon: TI.vat,
                  trailing: f['status'] == 'filed'
                      ? ApBadge(l.filedLabel, kind: BadgeKind.pos)
                      : (data['canMarkFiled'] == true && f['status'] != 'cancelled' && f['status'] != 'not_required')
                      ? TextButton(onPressed: _busy ? null : () => _markFiled(companyId, f, period(f)), child: Text(l.vatMarkFiled))
                      : null,
                ),
            ]),
          ],
          if (!phone) _VatRegistration(companyId: companyId, past: false),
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
                    Text('${l.nextReturn}: ${period(next)}', style: TextStyle(color: AP.t2, fontSize: 13)),
                    if (next['dueDate'] != null)
                      ApBadge('${l.dueOn} ${dayText(context, next['dueDate'])}', kind: (next['days'] as num? ?? 99) < 0 ? BadgeKind.neg : BadgeKind.warn),
                    if (next['days'] is num && (next['days'] as num) >= 0) Text(l.daysLeft(next['days'] as int), style: TextStyle(color: AP.t2, fontSize: 13)),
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

Future<bool?> showCustomerForm(BuildContext context, String companyId, {ValueChanged<Json>? onSaved}) =>
    showApForm<bool>(context, title: context.l10n.addCustomer, builder: (_) => _NewCustomer(companyId, onSaved: onSaved));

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
              final added = await showCustomerForm(context, companyId);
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
                final owing = {
                  for (final i in invoices)
                    if (const ['unpaid', 'part_paid', 'overdue'].contains(i['status'])) '${i['customer']}',
                };
                return SearchList(
                  rows: rows,
                  capped: rowsOf(data['contacts']).length >= 200,
                  text: (c) => '${c['legalName']} ${c['email'] ?? ''} ${c['phone'] ?? ''} ${c['trn'] ?? ''}',
                  filters: [if (complete) (l.listOwesYou, (c) => owing.contains('${c['legalName']}'))],
                  builder: (shown) => CardList([
                    for (final c in shown) _customerRow(context, ref, companyId, c, complete ? invoices : const []),
                  ]),
                );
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
      final changed = await showApForm<bool>(context, title: l.editCustomer, builder: (_) => _NewCustomer(companyId, existing: c));
      if (changed == true) ref.invalidate(remoteProvider);
    },
  );
}

class _NewCustomer extends ConsumerStatefulWidget {
  const _NewCustomer(this.companyId, {this.existing, this.onSaved});

  /// The customer as saved, with the id the server gave it.
  final ValueChanged<Json>? onSaved;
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
    Json? saved;
    final done = await attempt(context, () async {
      final workspace = ref.read(workspaceProvider);
      saved = await (old == null
          ? workspace.post(sharedBooks(widget.companyId, 'contacts'), body)
          : workspace.patch(
              sharedBooks(widget.companyId, 'contacts/${old['id']}'),
              body,
            ));
    });
    if (!mounted) return;
    if (done) {
      final record = saved?['contact'];
      widget.onSaved?.call({...contact, 'id': record is Map ? record['id'] : null});
    }
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SheetForm(
      foot: FormFoot(
        main: ApButton(widget.existing == null ? l.save : l.saveChanges, loading: _busy, onPressed: _save),
        second: widget.existing == null ? null : ApButton(l.removeLabel, kind: BtnKind.secondary, onPressed: _busy ? null : _remove),
      ),
      children: [
        ApField(label: l.customerName, controller: _name, autofocus: widget.existing == null),
        ApField(label: l.addressLabel, controller: _address, error: _missing ? l.nameAndAddress : null),
        ApField(label: l.emailOptional, controller: _email, keyboard: TextInputType.emailAddress),
        ApField(label: l.phoneOptional, controller: _phone, keyboard: TextInputType.phone),
        ApField(label: l.trnOptional, controller: _trn, keyboard: TextInputType.number),
      ],
    );
  }
}
