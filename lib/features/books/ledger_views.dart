import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'forms.dart';
import 'money.dart';
import 'report_detail.dart';

String accountKindName(AppLocalizations l, Object? kind) => switch ('$kind') {
  'asset' => l.assetsLabel,
  'liability' => l.liabilitiesLabel,
  'equity' => l.equityLabel,
  'income' => l.incomeLabel,
  _ => l.expensesLabel,
};

/// One account's posted entries with a running balance, as the website General Ledger.
class LedgerView extends ConsumerStatefulWidget {
  const LedgerView({super.key, this.account});
  final String? account;
  @override
  ConsumerState<LedgerView> createState() => _LedgerViewState();
}

class _LedgerViewState extends ConsumerState<LedgerView> {
  ReportPeriod _period = ReportPeriod.ytd;
  late String _account = widget.account ?? '1000';

  Future<void> _pickAccount(List<Json> accounts) async {
    final l = context.l10n;
    final picked = await showApSheet<String>(
      context,
      title: l.lgrChooseAccount,
      builder: (c) => SheetMenu([
        for (final a in accounts)
          ApRow(
            title: '${a['name']}',
            subtitle: joined([a['code'], accountKindName(l, a['kind'])]),
            icon: a['code'] == _account ? TI.check : null,
            onTap: () => Navigator.pop(c, '${a['code']}'),
          ),
      ]),
    );
    if (picked != null) setState(() => _account = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CompanyPage(
      title: l.navLedger,
      body: (company) => Remote(
        '/books/${company.id}/ledger?account=${Uri.encodeComponent(_account)}&${_period.query()}',
        builder: (data, refresh) {
          final account = (data['account'] as Map?) ?? const {};
          final entries = rowsOf(data['entries']);
          return ApScroll(
            maxWidth: 860,
            onRefresh: refresh,
            children: [
              ApCard(
                child: ApRow(
                  title: '${account['name'] ?? _account}',
                  subtitle: joined([account['code'], accountKindName(l, account['kind'])]),
                  icon: TI.books,
                  trailing: Icon(TI.selector, size: 18, color: AP.t3),
                  onTap: () => _pickAccount(rowsOf(data['accounts'])),
                ),
              ),
              const SizedBox(height: AP.s3),
              ReportPeriodPicker(value: _period, asAt: false, data: data, onChanged: (p) => setState(() => _period = p)),
              const SizedBox(height: AP.s3),
              if (data['available'] != true)
                ApMessage(title: l.nothingPosted, icon: TI.books)
              else ...[
                ApStats([
                  (l.lgrOpening, Money(data['opening'], size: 22, weight: FontWeight.w600)),
                  (l.lgrClosing, Money(data['closing'], size: 22, weight: FontWeight.w600)),
                ]),
                ApSectionTitle(l.lgrEntries(entries.length)),
                if (entries.isEmpty)
                  Text(l.lgrNoEntries, style: TextStyle(color: AP.t2))
                else
                  CardList([
                    for (final e in entries)
                      ApRow(
                        title: '${e['party']}'.isEmpty ? '${e['ref']}' : '${e['party']}',
                        subtitle: joined([dayText(context, e['date']), e['ref'], lgrSource(l, e['source']), if (e['reversal'] == true) l.lgrReversal, '${l.balanceLabel} ${money(e['running'])}']),
                        trailing: (e['debit'] as num? ?? 0) > 0
                            ? Text('${l.debitLabel} ${money(e['debit'])}', textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w600))
                            : Text('${l.creditLabel} ${money(e['credit'])}', textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                  ]),
              ],
            ],
          );
        },
      ),
    );
  }
}

String lgrSource(AppLocalizations l, Object? source) => switch ('$source') {
  'invoice' => l.lgrSrcInvoice,
  'bill' => l.lgrSrcBill,
  'expense' => l.lgrSrcExpense,
  'payment' => l.lgrSrcPayment,
  'credit_note' => l.lgrSrcCreditNote,
  'journal' || 'manual' => l.lgrSrcJournal,
  _ => '',
};

/// The chart of accounts with balances; add, rename and switch accounts off like the website.
class ChartView extends ConsumerStatefulWidget {
  const ChartView({super.key});
  @override
  ConsumerState<ChartView> createState() => _ChartViewState();
}

class _ChartViewState extends ConsumerState<ChartView> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _add(String companyId, List<dynamic> kinds) async {
    final done = await showApSheet<bool>(context, title: context.l10n.lgrAddAccount, builder: (_) => _AccountForm(companyId: companyId));
    if (done == true) ref.invalidate(remoteProvider);
  }

  Future<void> _actions(String companyId, Json a, bool canEdit) async {
    final l = context.l10n;
    final choice = await showApSheet<String>(
      context,
      title: '${a['code']} · ${a['name']}',
      builder: (c) => SheetMenu([
        ApRow(title: l.navLedger, icon: TI.books, onTap: () => Navigator.pop(c, 'ledger')),
        if (canEdit && a['canRename'] == true) ApRow(title: l.renameLabel, icon: TI.pencil, onTap: () => Navigator.pop(c, 'rename')),
        if (canEdit && a['canSwitchOff'] == true)
          ApRow(title: a['active'] == false ? l.lgrSwitchOn : l.lgrSwitchOff, icon: a['active'] == false ? TI.checkCircle : TI.lock, danger: a['active'] != false, onTap: () => Navigator.pop(c, 'active')),
      ]),
    );
    if (!mounted || choice == null) return;
    if (choice == 'ledger') return context.go('/books/ledger?account=${a['code']}');
    if (choice == 'rename') {
      final done = await showApSheet<bool>(context, title: l.renameLabel, builder: (_) => _AccountForm(companyId: companyId, existing: a));
      if (done == true) ref.invalidate(remoteProvider);
      return;
    }
    final on = a['active'] == false;
    if (!on) {
      final yes = await confirmFirst(context, title: l.lgrSwitchOffTitle('${a['name']}'), body: l.lgrSwitchOffBody, action: l.lgrSwitchOff, danger: true);
      if (!yes || !mounted) return;
    }
    final ok = await attempt(context, () => ref.read(workspaceProvider).post(sharedBooks(companyId, 'accounts/manage'), {'action': 'set_active', 'accountId': a['id'], 'active': on}));
    if (ok && mounted) {
      toast(context, l.lgrAccountUpdated('${a['code']}'));
      ref.invalidate(remoteProvider);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CompanyPage(
      title: l.navChart,
      body: (company) => Remote(
        '/books/${company.id}/ledger/accounts',
        builder: (data, refresh) {
          final canEdit = data['canEdit'] == true;
          final identity = (data['identity'] as Map?) ?? const {};
          final totals = (data['totals'] as Map?) ?? const {};
          final q = _query.toLowerCase();
          final accounts = rowsOf(data['accounts']).where((a) => q.isEmpty || '${a['code']} ${a['name']}'.toLowerCase().contains(q)).toList();
          return ApScroll(
            maxWidth: 860,
            onRefresh: refresh,
            children: [
              ApStats([
                (l.assetsLabel, Money(identity['assets'], size: 22, weight: FontWeight.w600)),
                (l.liabilitiesLabel, Money(identity['liabilities'], size: 22, weight: FontWeight.w600)),
                (l.equityLabel, Money(identity['equity'], size: 22, weight: FontWeight.w600)),
                (l.lgrEarningsThisYear, Money(identity['earnings'], size: 22, weight: FontWeight.w600)),
              ]),
              const SizedBox(height: AP.s2),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: ApBadge(identity['balanced'] == false ? l.lgrOutOfBalance : l.lgrBooksBalance, kind: identity['balanced'] == false ? BadgeKind.neg : BadgeKind.pos),
              ),
              const SizedBox(height: AP.s3),
              if (canEdit) ApButton(l.lgrAddAccount, icon: TI.plus, onPressed: () => _add(company.id, data['kinds'] as List? ?? const [])),
              const SizedBox(height: AP.s3),
              ApTextField(
                controller: _search,
                decoration: InputDecoration(hintText: l.lgrSearch, prefixIcon: const Icon(TI.search, size: 18)),
                onChanged: (v) => setState(() => _query = v.trim()),
              ),
              for (final kind in (data['kinds'] as List? ?? const ['asset', 'liability', 'equity', 'income', 'expense'])) ...[
                if (accounts.any((a) => a['kind'] == kind)) ...[
                  ApSectionTitle(joined([accountKindName(l, kind), money(totals[kind])])),
                  CardList([
                    for (final a in accounts.where((a) => a['kind'] == kind))
                      ApRow(
                        title: '${a['name']}',
                        subtitle: joined([a['code'], a['detail'], if ('${a['currency'] ?? 'AED'}' != 'AED') a['currency'], if (a['active'] == false) l.lgrSwitchedOff]),
                        // A EUR or USD account: its own currency first, the AED balance beside it, as on the website.
                        trailing: AccountMoney(a, partlyLabel: l.ledgerPartly),
                        onTap: () => _actions(company.id, a, canEdit),
                      ),
                  ]),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

const _kinds = ['asset', 'liability', 'equity', 'income', 'expense'];

/// Add an account (name and type), or rename one. The code is given by the books.
class _AccountForm extends ConsumerStatefulWidget {
  const _AccountForm({required this.companyId, this.existing});
  final String companyId;
  final Json? existing;
  @override
  ConsumerState<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends ConsumerState<_AccountForm> {
  late final _name = TextEditingController(text: widget.existing == null ? '' : '${widget.existing!['name']}');
  String _kind = 'expense';
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final l = context.l10n;
    final name = _name.text.trim();
    if (name.length < 2) return setState(() => _error = l.lgrNameNeeded);
    setState(() {
      _busy = true;
      _error = null;
    });
    final old = widget.existing;
    Json? saved;
    final ok = await attempt(context, () async {
      final answer = await ref.read(workspaceProvider).post(
        sharedBooks(widget.companyId, 'accounts/manage'),
        old == null ? {'action': 'create', 'kind': _kind, 'name': name} : {'action': 'rename', 'accountId': old['id'], 'name': name},
      );
      saved = (answer['account'] as Map?)?.cast<String, dynamic>();
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      toast(context, l.lgrAccountSaved(joined([saved?['code'], saved?['name'] ?? name])));
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SheetForm(children: [
      if (widget.existing == null) Text(l.lgrAddNote, style: TextStyle(color: AP.t2)) else Text(l.lgrRenameNote, style: TextStyle(color: AP.t2)),
      ApField(label: l.lgrAccountName, controller: _name, autofocus: true, onSubmitted: (_) => _save()),
      if (widget.existing == null)
        PickField<String>(label: l.lgrAccountType, value: _kind, options: {for (final k in _kinds) k: accountKindName(l, k)}, onChanged: (k) => setState(() => _kind = k)),
      ],
      foot: FormFoot(main: ApButton(widget.existing == null ? l.lgrAddAccount : l.save, loading: _busy, onPressed: _save), error: _error),
);
  }
}

/// Reads ?account= from the address, so reports can open one account's ledger.
String? ledgerAccountFrom(BuildContext context) {
  try {
    return GoRouterState.of(context).uri.queryParameters['account'];
  } catch (_) {
    return null;
  }
}
