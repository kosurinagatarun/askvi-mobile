import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/intake.dart' show PickedDocument;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'forms.dart';
import 'money.dart';

/// Picks a CSV statement downloaded from the bank.
final statementPickerProvider = Provider<Future<PickedDocument?> Function()>(
  (ref) => () async {
    final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['csv', 'txt']);
    return f == null ? null : PickedDocument(f.name, await f.readAsBytes());
  },
);

/// A statement balance as typed: "-1,250.50" is fine. Null when it is not an amount.
int? statementFils(String typed) {
  final t = typed.trim();
  final negative = t.startsWith('-') || t.startsWith('−');
  final price = cleanPrice(negative ? t.substring(1) : t);
  if (price == null) return null;
  final fils = filsOf(price);
  return negative ? -fils : fils;
}

/// The website's reconciliation check: what the statement should say, given the books and what is matched.
({int ledger, int difference, int open, int unmatchedLedger}) reconcileCheck({required List<Json> lines, required List<Json> movements, required String end, required int statement}) {
  final dates = [for (final l in lines) '${l['date']}']..sort();
  final first = dates.isEmpty ? end : dates.first;
  int amount(Json x) => (x['amount'] as num? ?? 0).toInt();
  final ledger = movements.where((m) => '${m['date']}'.compareTo(end) <= 0).fold(0, (s, m) => s + amount(m));
  final unmatchedLedger = movements
      .where((m) => m['matched'] != true && '${m['date']}'.compareTo(first) >= 0 && '${m['date']}'.compareTo(end) <= 0)
      .fold(0, (s, m) => s + amount(m));
  final upToEnd = lines.where((x) => '${x['date']}'.compareTo(end) <= 0);
  final unmatchedStatement = upToEnd.where((x) => x['status'] != 'matched').fold(0, (s, x) => s + amount(x));
  final open = upToEnd.where((x) => x['status'] == 'open').length;
  return (ledger: ledger, difference: statement - (ledger - unmatchedLedger + unmatchedStatement), open: open, unmatchedLedger: unmatchedLedger);
}

/// Import a statement, match each line to the books, and finish when the balances agree.
class ReconcileView extends ConsumerStatefulWidget {
  const ReconcileView(this.code, {super.key});
  final String code;
  @override
  ConsumerState<ReconcileView> createState() => _ReconcileViewState();
}

class _ReconcileViewState extends ConsumerState<ReconcileView> {
  final _balance = TextEditingController();
  DateTime _end = DateTime.now();
  bool _busy = false;

  @override
  void dispose() {
    _balance.dispose();
    super.dispose();
  }

  String _path(String companyId) => '/books/$companyId/bank/${Uri.encodeComponent(widget.code)}/reconcile';

  /// Every change goes through the website banking route, with the same checks.
  Future<bool> _bank(String companyId, Json body) async {
    if (_busy) return false;
    setState(() => _busy = true);
    final ok = await attempt(context, () => ref.read(workspaceProvider).post(sharedBooks(companyId, 'banking'), {'account': widget.code, ...body}));
    if (mounted) {
      setState(() => _busy = false);
      if (ok) ref.invalidate(remoteProvider(_path(companyId)));
    }
    return ok;
  }

  Future<void> _import(String companyId) async {
    final l = context.l10n;
    final file = await ref.read(statementPickerProvider)();
    if (file == null || !mounted) return;
    Json? parsed;
    setState(() => _busy = true);
    await attempt(context, () async => parsed = await ref.read(workspaceProvider).file(_path(companyId), file));
    if (!mounted) return;
    setState(() => _busy = false);
    final answer = parsed;
    if (answer == null) return;
    final rows = rowsOf(answer['rows']);
    final problems = (answer['problems'] as List? ?? const []).map((p) => '$p').toList();
    final go = await showApSheet<bool>(
      context,
      title: l.bnkImportTitle,
      builder: (c) => SheetForm(children: [
        Text(rows.isEmpty ? l.bnkNoLines : l.bnkLinesFound(rows.length), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        if (rows.isNotEmpty) Text(l.periodRange(dayText(context, rows.first['date']), dayText(context, rows.last['date'])), style: const TextStyle(color: AP.t2)),
        for (final p in problems) Text(p, style: const TextStyle(color: AP.neg, fontSize: 13)),
        Text(l.bnkImportNote, style: const TextStyle(color: AP.t3, fontSize: 13)),
        if (rows.isNotEmpty) ApButton(l.bnkImportLines(rows.length), onPressed: () => Navigator.pop(c, true)),
        ApButton(l.cancel, kind: BtnKind.ghost, onPressed: () => Navigator.pop(c, false)),
      ]),
    );
    if (go != true || !mounted) return;
    setState(() => _busy = true);
    Json? result;
    final ok = await attempt(context, () async => result = await ref.read(workspaceProvider).post(sharedBooks(companyId, 'banking'), {'account': widget.code, 'op': 'import', 'rows': rows}));
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      final added = (result?['added'] as num? ?? 0).toInt();
      final skipped = (result?['skipped'] as num? ?? 0).toInt();
      toast(context, skipped > 0 ? l.bnkAddedSkipped(added, skipped) : l.bnkAdded(added));
      ref.invalidate(remoteProvider(_path(companyId)));
    }
  }

  Future<void> _line(String companyId, Json line, List<Json> movements, bool canEdit) async {
    final l = context.l10n;
    if (!canEdit) return;
    final status = '${line['status']}';
    // Entries on this account for the same amount, not matched to another line.
    final same = movements.where((m) => m['matched'] != true && m['amount'] == line['amount'] && m['journalId'] != line['suggestedJournalId']).toList();
    final choice = await showApSheet<String>(
      context,
      title: '${line['description']}'.isEmpty ? money(line['amount']) : '${line['description']}',
      builder: (c) => SheetMenu([
        if (status == 'open' && line['suggestedJournalId'] != null)
          ApRow(title: l.bnkMatchTo('${line['suggestedLabel'] ?? ''}'), icon: TI.link, onTap: () => Navigator.pop(c, 'match:${line['suggestedJournalId']}')),
        if (status == 'open')
          for (final m in same.take(8))
            ApRow(title: l.bnkMatchTo('${m['label']}'), subtitle: dayText(context, m['date']), icon: TI.link, onTap: () => Navigator.pop(c, 'match:${m['journalId']}')),
        if (status == 'open' && (line['amount'] as num? ?? 0) < 0)
          ApRow(title: l.addExpense, subtitle: l.bnkRecordFirst, icon: TI.expenses, onTap: () => Navigator.pop(c, 'expense')),
        if (status == 'open' && (line['amount'] as num? ?? 0) > 0)
          ApRow(title: l.bnkRecordPayment, subtitle: l.bnkRecordFirst, icon: TI.invoices, onTap: () => Navigator.pop(c, 'invoices')),
        if (status == 'open') ApRow(title: l.bnkIgnore, subtitle: l.bnkIgnoreNote, icon: TI.eye, onTap: () => Navigator.pop(c, 'ignore')),
        if (status != 'open') ApRow(title: l.bnkUndo, icon: TI.history, onTap: () => Navigator.pop(c, 'unmatch')),
      ]),
    );
    if (choice == null || !mounted) return;
    if (choice == 'expense') return context.go('/books/expenses/new');
    if (choice == 'invoices') return context.go('/books/invoices');
    if (choice.startsWith('match:')) {
      await _bank(companyId, {'op': 'match', 'lineId': line['id'], 'journalId': choice.substring(6)});
    } else {
      await _bank(companyId, {'op': choice, 'lineId': line['id']});
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CompanyPage(
      title: l.navReconcile,
      body: (company) => Remote(
        _path(company.id),
        builder: (data, refresh) {
          final canEdit = data['canEdit'] == true;
          final lines = rowsOf(data['lines']);
          final movements = rowsOf(data['movements']);
          final last = rowsOf(data['reconciliations']).firstOrNull;
          final account = (data['account'] as Map?) ?? const {};
          final open = lines.where((x) => x['status'] == 'open').length;
          final end = isoDay(_end);
          final statement = statementFils(_balance.text);
          final check = reconcileCheck(lines: lines, movements: movements, end: end, statement: statement ?? 0);
          final ready = statement != null && _balance.text.trim().isNotEmpty && check.open == 0 && check.difference == 0 && lines.isNotEmpty;
          return ApScroll(
            maxWidth: 860,
            onRefresh: refresh,
            children: [
              ApCard(
                child: ApRow(
                  title: '${account['name'] ?? widget.code}',
                  subtitle: joined([widget.code, last == null ? l.bnkNotReconciled : l.bnkReconciledTo(dayText(context, last['statementEnd']))]),
                  // A EUR or USD account: its balance in that currency (the figures below are the AED the books carry).
                  trailing: account['foreign'] is Map ? Text('${(account['foreign'] as Map)['text']}', textDirection: TextDirection.ltr, style: const TextStyle(fontWeight: FontWeight.w700)) : null,
                  icon: TI.bank,
                ),
              ),
              const SizedBox(height: AP.s3),
              Text(l.bnkIntro, style: const TextStyle(color: AP.t2)),
              const SizedBox(height: AP.s3),
              if (canEdit) ApButton(l.bnkImportCsv, icon: TI.upload, loading: _busy, onPressed: () => _import(company.id)),
              if (lines.isEmpty) ...[
                const SizedBox(height: AP.s4),
                ApMessage(title: l.bnkNoStatement, body: l.bnkNoStatementBody, icon: TI.bank),
              ] else ...[
                const SizedBox(height: AP.s3),
                ApStats([
                  (l.bnkBooksBalance, Money(check.ledger, size: 22, weight: FontWeight.w300)),
                  (l.bnkToMatch, Text('$open')),
                ]),
                ApSectionTitle(l.bnkStatementLines(lines.length)),
                CardList([
                  for (final x in lines.reversed)
                    ApRow(
                      title: '${x['description']}'.isEmpty ? ('${x['reference']}'.isEmpty ? '—' : '${x['reference']}') : '${x['description']}',
                      subtitle: joined([
                        dayText(context, x['date']),
                        switch ('${x['status']}') {
                          'matched' => l.bnkMatched('${x['matchedLabel'] ?? ''}'),
                          'ignored' => l.bnkIgnored,
                          _ => x['suggestedJournalId'] != null ? l.bnkSuggested('${x['suggestedLabel'] ?? ''}') : l.bnkNoMatch,
                        },
                      ]),
                      icon: x['status'] == 'matched' ? TI.checkCircle : (x['status'] == 'ignored' ? TI.eye : TI.link),
                      amber: x['status'] == 'open',
                      trailing: Money(x['amount'], bold: true, color: (x['amount'] as num? ?? 0) > 0 ? AP.pos : null),
                      onTap: canEdit ? () => _line(company.id, x, movements, canEdit) : null,
                    ),
                ]),
                if (lines.any((x) => x['status'] == 'open' && x['suggestedJournalId'] == null))
                  Padding(padding: const EdgeInsets.only(top: AP.s2), child: Text(l.bnkNoMatchNote, style: const TextStyle(fontSize: 12.5, color: AP.t3))),
                ApSectionTitle(l.bnkFinish),
                ApCard(
                  padding: const EdgeInsets.all(AP.s4),
                  child: SheetForm(children: [
                    DateField(label: l.bnkStatementEnd, value: _end, onChanged: (d) => setState(() => _end = d)),
                    ApTextField(
                      controller: _balance,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                      decoration: InputDecoration(labelText: l.bnkClosingBalance, errorText: _balance.text.trim().isNotEmpty && statement == null ? l.bnkAmountInvalid : null),
                      onChanged: (_) => setState(() {}),
                    ),
                    Text('${l.bnkBooksOnDate} ${money(check.ledger)}', style: const TextStyle(color: AP.t2)),
                    if (statement == null || _balance.text.trim().isEmpty)
                      Text(l.bnkEnterBalance, style: const TextStyle(color: AP.t3))
                    else ...[
                      Text('${l.bnkDifference} ${money(check.difference)}', style: TextStyle(fontWeight: FontWeight.w600, color: check.difference == 0 ? AP.pos : AP.neg)),
                      if (check.unmatchedLedger != 0) Text(l.bnkBooksNotOnStatement(money(check.unmatchedLedger.abs())), style: const TextStyle(color: AP.t3, fontSize: 13)),
                      if (check.open > 0) Text(l.bnkLinesOpen(check.open), style: const TextStyle(color: AP.t3, fontSize: 13)),
                      if (check.difference != 0) Text(l.bnkNotAgree, style: const TextStyle(color: AP.t3, fontSize: 13)),
                    ],
                    if (canEdit)
                      ApButton(
                        l.bnkFinishButton,
                        loading: _busy,
                        onPressed: !ready
                            ? null
                            : () async {
                                final ok = await _bank(company.id, {'op': 'finish', 'statementEnd': end, 'statementBalanceMinor': '$statement'});
                                if (ok && context.mounted) toast(context, l.bnkReconciledTo(dayText(context, end)));
                              },
                      ),
                  ]),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Add a bank or cash account by the name the owner knows it by, or rename one. The code is given by the books.
class BankAccountForm extends ConsumerStatefulWidget {
  const BankAccountForm({super.key, required this.companyId, this.existing});
  final String companyId;
  /// The account from the accounting API (id, code, name) when renaming.
  final Json? existing;
  @override
  ConsumerState<BankAccountForm> createState() => _BankAccountFormState();
}

class _BankAccountFormState extends ConsumerState<BankAccountForm> {
  late final _name = TextEditingController(text: widget.existing == null ? '' : '${widget.existing!['name']}');
  /// A new account can be kept in EUR, USD, ...; its currency cannot change once it has entries.
  String _currency = 'AED';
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
    Json? answer;
    final ok = await attempt(context, () async {
      answer = old == null
          ? await ref.read(workspaceProvider).post(sharedBooks(widget.companyId, 'accounts'), {'name': name, 'kind': 'asset', if (_currency != 'AED') 'currency': _currency})
          : await ref.read(workspaceProvider).post(sharedBooks(widget.companyId, 'accounts/manage'), {'action': 'rename', 'accountId': old['id'], 'name': name});
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      final saved = answer?['account'] as Map?;
      toast(context, l.lgrAccountSaved(joined([saved?['code'], saved?['name'] ?? name])));
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SheetForm(children: [
      Text(widget.existing == null ? l.bnkAddNote : l.lgrRenameNote, style: const TextStyle(color: AP.t2)),
      ApField(label: l.lgrAccountName, controller: _name, hint: l.bnkNameHint, autofocus: true, onSubmitted: (_) => _save()),
      if (widget.existing == null) ...[
        PickField<String>(label: l.bnkCurrency, value: _currency, options: {for (final c in bookCurrencies) c: c}, onChanged: (v) => setState(() => _currency = v)),
        Text(l.bnkCurrencyNote, style: const TextStyle(color: AP.t3, fontSize: 12.5)),
      ],
      if (_error case final e?) FormError(e),
      ApButton(widget.existing == null ? l.bnkAddAccount : l.save, loading: _busy, onPressed: _save),
    ]);
  }
}

/// Opens the add form; true when an account was added.
Future<bool> addBankAccount(BuildContext context, String companyId) async =>
    await showApSheet<bool>(context, title: context.l10n.bnkAddAccount, builder: (_) => BankAccountForm(companyId: companyId)) == true;

/// Renames the bank account with this code, if the books hold it as their own.
Future<bool> renameBankAccount(BuildContext context, WidgetRef ref, String companyId, String code) async {
  Json? account;
  await attempt(context, () async {
    final listed = await ref.read(workspaceProvider).get(sharedBooks(companyId, 'accounts'));
    if (listed['source'] != 'ledger') return;
    account = rowsOf(listed['accounts']).where((a) => '${a['code']}' == code).firstOrNull;
  });
  if (!context.mounted) return false;
  if (account == null) {
    toast(context, context.l10n.bnkCannotRename);
    return false;
  }
  return await showApSheet<bool>(context, title: context.l10n.renameLabel, builder: (_) => BankAccountForm(companyId: companyId, existing: account)) == true;
}
