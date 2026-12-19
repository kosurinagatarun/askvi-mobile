import 'dart:async';
import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../auth/google.dart' show signInBrowserProvider;
import '../company/companies.dart';
import '../company/intake.dart' show PickedDocument;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'forms.dart';
import 'imports_history.dart';
import 'ledger_views.dart' show accountKindName;
import 'money.dart';
import 'sales_actions.dart' show fileSaverProvider;

/// The row that opens Import data (Books overview, and Books settings).
class ImportsEntryRow extends StatelessWidget {
  const ImportsEntryRow({super.key, required this.companyId});
  final String companyId;
  @override
  Widget build(BuildContext context) => ApRow(
    title: context.l10n.impTitle,
    subtitle: context.l10n.impEntryNote,
    icon: TI.upload,
    onTap: () => openImports(context),
  );
}

/// Opens Import data over the current screen (it has no route of its own).
Future<void> openImports(BuildContext context) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ImportsScreen()));

/// Picks a CSV or Excel export from the old system.
final importPickerProvider = Provider<Future<PickedDocument?> Function()>(
  (ref) => () async {
    final f = await FilePicker.pickFile(type: FileType.custom, allowedExtensions: ['csv', 'xlsx', 'txt']);
    return f == null ? null : PickedDocument(f.name, await f.readAsBytes());
  },
);

/// The files the website's Import data takes, in its order.
const importFileKinds = ['accounts', 'trialBalance', 'customers', 'vendors', 'items', 'openInvoices', 'openBills', 'customerCredits'];

(String, String) importFileText(AppLocalizations l, String kind) => switch (kind) {
  'accounts' => (l.impFileAccounts, l.impFileAccountsHint),
  'trialBalance' => (l.impFileTb, l.impFileTbHint),
  'customers' => (l.impFileCustomers, l.impFileCustomersHint),
  'vendors' => (l.impFileVendors, l.impFileVendorsHint),
  'items' => (l.impFileItems, l.impFileItemsHint),
  'openInvoices' => (l.impFileInvoices, l.impFileInvoicesHint),
  'openBills' => (l.impFileBills, l.impFileBillsHint),
  _ => (l.impFileCredits, l.impFileCreditsHint),
};

String importSourceName(AppLocalizations l, String? source) => switch (source) {
  'quickbooks' => l.impSourceQbo,
  'zoho' => l.impSourceZoho,
  _ => l.impSourceOther,
};

/// Books → Import data: the website's import from QuickBooks, Zoho Books or files, step by step.
class ImportsScreen extends ConsumerStatefulWidget {
  const ImportsScreen({super.key});
  @override
  ConsumerState<ImportsScreen> createState() => _ImportsScreenState();
}

class _ImportsScreenState extends ConsumerState<ImportsScreen> {
  bool _busy = false;
  String? _note;
  Timer? _poll;

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  String _path(String companyId) => '/imports/$companyId';

  /// One step on the server; the answer is the new state.
  Future<Json?> _act(String companyId, Json body, {Duration? wait}) async {
    if (_busy) return null;
    setState(() => _busy = true);
    Json? answer;
    await attempt(context, () async => answer = await ref.read(workspaceProvider).post(_path(companyId), body, wait: wait));
    if (!mounted) return null;
    setState(() {
      _busy = false;
      if (answer?['note'] is String) _note = answer!['note'] as String;
    });
    if (answer != null) ref.invalidate(remoteProvider(_path(companyId)));
    return answer;
  }

  Future<void> _upload(String companyId, String kind) async {
    final file = await ref.read(importPickerProvider)();
    if (file == null || !mounted) return;
    setState(() => _busy = true);
    await attempt(context, () => ref.read(workspaceProvider).file('${_path(companyId)}/file?kind=$kind', file));
    if (!mounted) return;
    setState(() => _busy = false);
    ref.invalidate(remoteProvider(_path(companyId)));
  }

  Future<void> _template(String companyId, String kind) async {
    Json? answer;
    final ok = await attempt(context, () async => answer = await ref.read(workspaceProvider).post(_path(companyId), {'op': 'template', 'kind': kind}));
    final file = answer?['file'] as Map?;
    if (!ok || file == null || !mounted) return;
    final saved = await ref.read(fileSaverProvider)('${file['fileName']}', base64Decode('${file['data']}'));
    if (saved && mounted) toast(context, context.l10n.rptFileSaved);
  }

  /// The provider's sign-in in an in-app browser tab; it comes back to the app when done.
  Future<void> _connect(String companyId, String provider) async {
    final l = context.l10n;
    final answer = await _act(companyId, {'op': 'connect', 'provider': provider});
    final url = answer?['url'] as String?;
    if (url == null || !mounted) return;
    String? back;
    try {
      back = await ref.read(signInBrowserProvider)(url, '${answer!['returnScheme'] ?? 'ae.askvi.app'}');
    } on PlatformException {
      back = null; // closed by the person
    }
    if (!mounted) return;
    final outcome = back == null ? null : Uri.tryParse(back)?.queryParameters['connect'];
    setState(() => _note = switch (outcome) {
      'connected' => l.impConnectOk,
      'denied' => l.impConnectDenied,
      null => null,
      'unavailable' => l.impNotSwitchedOn(importSourceName(l, provider)),
      _ => l.impConnectFailed,
    });
    ref.invalidate(remoteProvider(_path(companyId)));
  }

  void _follow(String companyId, Json data) {
    final running = (data['job'] as Map?)?['state'] == 'running';
    if (!running) {
      _poll?.cancel();
      _poll = null;
      return;
    }
    _poll ??= Timer.periodic(const Duration(seconds: 2), (_) {
      if (mounted) ref.invalidate(remoteProvider(_path(companyId)));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CompanyPage(
      title: l.impTitle,
      body: (company) => Remote(
        _path(company.id),
        builder: (data, refresh) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _follow(company.id, data));
          return ApScroll(maxWidth: 760, onRefresh: refresh, children: _sections(context, company, data));
        },
      ),
    );
  }

  List<Widget> _sections(BuildContext context, Company company, Json data) {
    final l = context.l10n;
    final id = company.id;
    final source = data['source'] as String?;
    final job = data['job'] as Map?;
    final running = job?['state'] == 'running';
    final providers = (data['providers'] as Map?) ?? const {};
    final files = (data['files'] as Map?) ?? const {};
    final accounts = rowsOf(data['accounts']);
    final openPeriod = data['openPeriod'] as Map?;
    final tb = data['trialBalance'] as Map?;
    final docs = (data['openDocs'] as Map?) ?? const {};
    final credits = (data['credits'] as Map?) ?? const {};
    final hint = TextStyle(color: AP.t3, fontSize: 12.5);
    return [
      Text(l.impIntro(company.name), style: const TextStyle(color: AP.t2)),
      const SizedBox(height: AP.s2),
      Text(l.impWhat, style: hint),
      // 1 · Where are you coming from?
      ApSectionTitle(l.impStepSource),
      CardList([
        for (final s in ['quickbooks', 'zoho', 'other'])
          ApRow(
            title: importSourceName(l, s),
            subtitle: s == 'other' ? l.impSourceOtherNote : l.impSourceFilesNote,
            icon: source == s ? TI.checkCircle : TI.books,
            onTap: running ? null : () => _act(id, {'op': 'source', 'source': s}),
          ),
      ]),
      if (_note != null) ...[const SizedBox(height: AP.s2), Text(_note!, style: const TextStyle(color: AP.t2))],
      if (source == 'quickbooks' || source == 'zoho') ..._connection(context, id, source!, (providers[source] as Map?) ?? const {}, running),
      if (source == 'quickbooks' && (providers['quickbooks'] as Map?)?['connected'] == true) ...[
        const SizedBox(height: AP.s3),
        QuickBooksHistoryCard(companyId: id),
      ],
      if (source != null) ...[
        const SizedBox(height: AP.s3),
        ApCard(
          padding: const EdgeInsets.all(AP.s4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.impHowTitle(importSourceName(l, source)), style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: AP.s2),
            for (final (n, step) in _how(l, source).indexed) Text('${n + 1}. $step', style: const TextStyle(color: AP.t2)),
            const SizedBox(height: AP.s2),
            Text(l.impHowNote, style: hint),
          ]),
        ),
        // 2 · Upload what you have
        ApSectionTitle(l.impStepFiles),
        CardList([
          for (final kind in importFileKinds) _fileRow(context, id, kind, files[kind] as Map?, running),
        ]),
        if (((data['itemErrors'] as Map?)?['count'] as num? ?? 0) > 0)
          Padding(padding: const EdgeInsets.only(top: AP.s2), child: Text(_skipped(l.impSkippedItems((data['itemErrors'] as Map)['count'] as int), (data['itemErrors'] as Map)['first']), style: const TextStyle(color: AP.neg, fontSize: 12.5))),
        if (((data['contactErrors'] as Map?)?['count'] as num? ?? 0) > 0)
          Padding(padding: const EdgeInsets.only(top: AP.s2), child: Text(_skipped(l.impSkippedContacts((data['contactErrors'] as Map)['count'] as int), (data['contactErrors'] as Map)['first']), style: const TextStyle(color: AP.neg, fontSize: 12.5))),
      ],
      // 3 · Check how each account is classified
      if (accounts.isNotEmpty) ...[
        ApSectionTitle(l.impStepAccounts),
        if ((data['missingKind'] as num? ?? 0) > 0)
          Padding(padding: const EdgeInsets.only(bottom: AP.s2), child: Text(l.impChooseTypes((data['missingKind'] as num).toInt()), style: const TextStyle(color: AP.neg))),
        CardList([
          for (final a in accounts)
            ApRow(
              title: '${a['name']}',
              subtitle: joined([
                '${a['sourceType']}'.isNotEmpty ? a['sourceType'] : (a['guessed'] == true ? l.impNotInChart : null),
                a['control'] == 'receivable'
                    ? l.impUsesReceivable
                    : a['control'] == 'payable'
                    ? l.impUsesPayable
                    : a['bank'] == true
                    ? l.impBecomesBank
                    : ('${a['kind']}'.isEmpty ? l.impChooseType : accountKindName(l, a['kind'])),
              ]),
              icon: TI.books,
              amber: '${a['kind']}'.isEmpty && a['control'] == null,
              trailing: a['control'] == null && a['bank'] != true ? const Icon(TI.selector, size: 18, color: AP.t3) : null,
              onTap: a['control'] == null && a['bank'] != true && !running ? () => _pickKind(id, a) : null,
            ),
        ]),
      ],
      // 4 · Opening balances
      if (tb != null || (credits['count'] as num? ?? 0) > 0) ...[
        ApSectionTitle(l.impStepOpening),
        ApCard(
          padding: const EdgeInsets.all(AP.s4),
          child: SheetForm(children: [
            DateField(
              label: l.impBalancesAsAt,
              value: DateTime.tryParse('${data['asOf']}') ?? DateTime.now(),
              onChanged: (d) => _act(id, {'op': 'options', 'asOf': isoDay(d)}, wait: const Duration(seconds: 120)),
            ),
            Text(openPeriod == null ? l.impNoPeriod : l.impPeriodNote(dayText(context, openPeriod['start']), dayText(context, openPeriod['end'])), style: TextStyle(color: openPeriod == null ? AP.neg : AP.t3, fontSize: 12.5)),
            if (tb != null)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                value: data['includePnl'] == true,
                title: Text(l.impIncludePnl),
                subtitle: Text(l.impIncludePnlNote, style: hint),
                onChanged: running ? null : (v) => _act(id, {'op': 'options', 'includePnl': v == true}),
              ),
            if ((credits['count'] as num? ?? 0) > 0)
              Text(
                ((docs['invoices'] as Map?)?['count'] as num? ?? 0) > 0
                    ? l.impCreditsNote((credits['count'] as num).toInt(), (credits['customers'] as num? ?? 0).toInt(), money(credits['total']))
                    : l.impCreditsNeedInvoices(money(credits['total'])),
                style: TextStyle(color: ((docs['invoices'] as Map?)?['count'] as num? ?? 0) > 0 ? AP.t3 : AP.neg, fontSize: 12.5),
              ),
            if (((docs['invoices'] as Map?)?['count'] as num? ?? 0) + ((docs['bills'] as Map?)?['count'] as num? ?? 0) > 0)
              Text(
                l.impDocsNote(
                  ((docs['invoices'] as Map?)?['count'] as num? ?? 0).toInt(),
                  money((docs['invoices'] as Map?)?['total']),
                  ((docs['bills'] as Map?)?['count'] as num? ?? 0).toInt(),
                  money((docs['bills'] as Map?)?['total']),
                ),
                style: hint,
              ),
            if (tb != null)
              Text(
                '${l.impTbTotals(money(tb['debit']), money(tb['credit']))} · ${tb['debit'] == tb['credit'] ? l.impBalanced : l.impDifference(money(((tb['debit'] as num) - (tb['credit'] as num)).abs()))}',
                style: hint,
              ),
          ]),
        ),
      ],
      // Import
      if (data['hasAnything'] == true) ...[
        const SizedBox(height: AP.s4),
        ApButton(running ? l.impRunning : l.impRun, icon: TI.upload, loading: _busy || running, onPressed: data['canImport'] == true ? () => _act(id, {'op': 'run'}) : null),
        if (running) ...[const SizedBox(height: AP.s2), Text('${job?['progress'] ?? ''}', style: const TextStyle(color: AP.t2))],
      ],
      if (job?['state'] == 'failed') ...[const SizedBox(height: AP.s2), Text('${job?['error'] ?? l.impFailed}', style: const TextStyle(color: AP.neg))],
      if (job?['result'] is Map) ..._result(context, job!['result'] as Map, files, docs, credits),
      if (source != null && !running) ...[
        const SizedBox(height: AP.s3),
        ApButton(l.impStartOver, icon: TI.refresh, kind: BtnKind.ghost, onPressed: () => _act(id, {'op': 'reset'})),
      ],
    ];
  }

  String _skipped(String head, Object? first) {
    final names = rowsOf(first).map((x) => '${x['name']} (${x['error']})').join('; ');
    return names.isEmpty ? head : '$head: $names';
  }

  List<String> _how(AppLocalizations l, String source) => switch (source) {
    'quickbooks' => [l.impHowQbo1, l.impHowQbo2, l.impHowQbo3],
    'zoho' => [l.impHowZoho1, l.impHowZoho2, l.impHowZoho3],
    _ => [l.impHowOther1, l.impHowOther2],
  };

  List<Widget> _connection(BuildContext context, String id, String source, Map st, bool running) {
    final l = context.l10n;
    final name = importSourceName(l, source);
    return [
      const SizedBox(height: AP.s3),
      ApCard(
        padding: const EdgeInsets.all(AP.s4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.impConnectTitle(name), style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: AP.s2),
          if (st['configured'] != true)
            Text(l.impNotSwitchedOn(name), style: const TextStyle(color: AP.t3, fontSize: 12.5))
          else if (st['connected'] == true) ...[
            Text(st['name'] == null ? l.impConnected : l.impConnectedTo('${st['name']}'), style: const TextStyle(color: AP.pos)),
            const SizedBox(height: AP.s2),
            ApButton(l.impLoadFrom(name), icon: TI.download, loading: _busy, onPressed: running ? null : () => _act(id, {'op': 'load', 'provider': source}, wait: const Duration(seconds: 120))),
            const SizedBox(height: AP.s2),
            ApButton(l.impDisconnect, kind: BtnKind.ghost, onPressed: running ? null : () => _act(id, {'op': 'disconnect', 'provider': source})),
          ] else ...[
            ApButton(l.impConnectButton(name), icon: TI.link, loading: _busy, onPressed: () => _connect(id, source)),
            const SizedBox(height: AP.s2),
            Text(l.impConnectNote, style: const TextStyle(color: AP.t3, fontSize: 12.5)),
          ],
        ]),
      ),
    ];
  }

  Widget _fileRow(BuildContext context, String id, String kind, Map? file, bool running) {
    final l = context.l10n;
    final (label, hint) = importFileText(l, kind);
    final problems = (file?['problems'] as List? ?? const []).map((p) => '$p').toList();
    return ApRow(
      title: label,
      subtitle: file == null ? hint : joined(['${file['name']}', l.impRows((file['count'] as num? ?? 0).toInt()), ...problems.take(2)]),
      icon: file == null ? TI.upload : (problems.isEmpty ? TI.checkCircle : TI.error),
      amber: problems.isNotEmpty,
      trailing: const Icon(TI.selector, size: 18, color: AP.t3),
      onTap: running
          ? null
          : () async {
              final choice = await showApSheet<String>(
                context,
                title: label,
                builder: (c) => SheetMenu([
                  ApRow(title: file == null ? l.impChooseFile : l.impReplaceFile, subtitle: hint, icon: TI.upload, onTap: () => Navigator.pop(c, 'file')),
                  ApRow(title: l.impSample, icon: TI.download, onTap: () => Navigator.pop(c, 'template')),
                  if (file != null) ApRow(title: l.impRemoveFile, icon: TI.trash, danger: true, onTap: () => Navigator.pop(c, 'clear')),
                ]),
              );
              if (!mounted) return;
              if (choice == 'file') await _upload(id, kind);
              if (choice == 'template') await _template(id, kind);
              if (choice == 'clear') await _act(id, {'op': 'clear', 'kind': kind});
            },
    );
  }

  Future<void> _pickKind(String id, Json a) async {
    final l = context.l10n;
    final picked = await showApSheet<String>(
      context,
      title: '${a['name']}',
      builder: (c) => SheetMenu([
        for (final k in ['asset', 'liability', 'equity', 'income', 'expense'])
          ApRow(title: accountKindName(l, k), icon: a['kind'] == k ? TI.check : TI.books, onTap: () => Navigator.pop(c, k)),
      ]),
    );
    if (picked != null && mounted) await _act(id, {'op': 'kind', 'key': a['key'], 'kind': picked});
  }

  List<Widget> _result(BuildContext context, Map r, Map files, Map docs, Map credits) {
    final l = context.l10n;
    int n(String k) => (r[k] as num? ?? 0).toInt();
    int len(String k) => (r[k] as List? ?? const []).length;
    final failed = [for (final k in ['accountsFailed', 'contactsFailed', 'itemsFailed', 'docsFailed', 'creditsFailed']) ...(r[k] as List? ?? const []).map((x) => '$x')];
    final opening = switch ('${r['opening']}') {
      'posted' => l.impResOpeningPosted(n('openingLines')),
      'already_posted' => '${r['openingMessage'] ?? ''}'.isNotEmpty ? '${r['openingMessage']}' : l.impResOpeningAlready,
      'failed' => l.impResOpeningFailed('${r['openingMessage'] ?? ''}'),
      _ => l.impResOpeningSkipped,
    };
    final docCount = ((docs['invoices'] as Map?)?['count'] as num? ?? 0) + ((docs['bills'] as Map?)?['count'] as num? ?? 0);
    return [
      ApSectionTitle(l.impDone),
      ApCard(
        padding: const EdgeInsets.all(AP.s4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.impResAccounts(n('accountsCreated'), n('accountsReused'), len('accountsFailed'))),
          Text(l.impResContacts(n('contactsCreated'), len('contactsFailed'))),
          if (files['items'] != null) Text(l.impResItems(n('itemsCreated'), n('itemsReused'), len('itemsFailed'))),
          if (docCount > 0) Text(l.impResDocs(n('docsPosted'), money(int.tryParse('${r['docsTotalMinor']}') ?? 0), n('docsReused'), len('docsFailed'))),
          if ((credits['count'] as num? ?? 0) > 0) Text(l.impResCredits(n('creditsPosted'), money(int.tryParse('${r['creditsTotalMinor']}') ?? 0), n('creditsReused'))),
          Text(opening),
          if (failed.isNotEmpty) ...[
            const SizedBox(height: AP.s2),
            Text(l.impNotAdded, style: const TextStyle(fontWeight: FontWeight.w600)),
            for (final f in failed.take(40)) Text(f, style: const TextStyle(color: AP.t3, fontSize: 12.5)),
          ],
        ]),
      ),
    ];
  }
}
