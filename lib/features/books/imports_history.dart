import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/api_client.dart' show ApiError, ApiException;
import '../workspace/parts.dart';
import '../../core/env.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/workspace.dart';
import 'forms.dart';
import 'money.dart';

/// Full QuickBooks history, as the website's QuickBooksHistoryImport: every entry from a start date, driven
/// step by step (prepare → opening → each month → currencies → check) through the website's own history
/// route, so progress shows and a dropped connection can simply be run again (nothing is imported twice).
class QuickBooksHistoryCard extends ConsumerStatefulWidget {
  const QuickBooksHistoryCard({super.key, required this.companyId});
  final String companyId;
  @override
  ConsumerState<QuickBooksHistoryCard> createState() => _QuickBooksHistoryCardState();
}

class _QuickBooksHistoryCardState extends ConsumerState<QuickBooksHistoryCard> {
  DateTime _start = DateTime(DateTime.now().year);
  Json? _preview;
  bool _fresh = false;
  bool _busy = false;
  String _step = '';
  double _pct = 0;
  String? _error;
  final _totals = {'posted': 0, 'replayed': 0, 'changed': 0, 'failed': 0};
  bool _counted = false;
  final List<String> _problems = [];
  final List<Json> _checks = [];

  String get _route => '${Env.apiBase}/api/accounting/connect/quickbooks/history';

  Future<Json> _call(Json body) async {
    final answer = await ref.read(workspaceProvider).post(_route, {'companyId': widget.companyId, ...body}, wait: const Duration(seconds: 180));
    if (answer['ok'] == false) throw ApiException(ApiError.rejected, code: '${answer['error'] ?? answer['message'] ?? ''}');
    return answer;
  }

  String _message(Object e) => e is ApiException && (e.code ?? '').isNotEmpty ? e.code! : context.l10n.impHistNoAnswer;

  Future<void> _check() async {
    final l = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
      _preview = null;
      _step = l.impHistReading;
    });
    try {
      final p = await _call({'op': 'dry_run', 'start': isoDay(_start)});
      _preview = p;
      _fresh = false;
    } catch (e) {
      _error = _message(e);
    }
    if (mounted) {
      setState(() {
        _busy = false;
        _step = '';
      });
    }
  }

  void _add(Object? results, Object? failures) {
    if (results is Map) {
      for (final k in _totals.keys) {
        _totals[k] = _totals[k]! + ((results[k] as num?) ?? 0).toInt();
      }
      _counted = true;
    }
    if (failures is List) _problems.addAll(failures.map((f) => '$f'));
    if (_problems.length > 40) _problems.removeRange(40, _problems.length);
  }

  Future<void> _run() async {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();
    setState(() {
      _busy = true;
      _error = null;
      _problems.clear();
      _checks.clear();
      _totals.updateAll((_, _) => 0);
      _pct = 0.02;
      _step = l.impHistAccounts;
    });
    final start = isoDay(_start);
    try {
      final prep = await _call({'op': 'prepare', 'start': start, 'fresh': _fresh});
      if (!mounted) return;
      setState(() {
        _pct = 0.08;
        _step = l.impHistOpening;
      });
      final open = await _call({'op': 'opening', 'start': start});
      _add(open['results'], open['failures']);
      final months = rowsOf(prep['months']);
      for (final (i, m) in months.indexed) {
        if (!mounted) return;
        final day = DateTime.tryParse('${m['start']}');
        final name = day == null ? '${m['start']}' : DateFormat.yMMMM(locale).format(day);
        setState(() => _step = l.impHistMonth(name, i + 1, months.length));
        final r = await _call({'op': 'month', 'start': m['start'], 'end': m['end']});
        _add(r['results'], r['failures']);
        if (mounted) setState(() => _pct = 0.10 + 0.80 * (i + 1) / months.length);
      }
      if (!mounted) return;
      setState(() => _step = l.impHistFx);
      // Foreign-currency accounts keep their amounts in that currency; a failure here leaves AED figures as they are.
      try {
        final fx = await _call({'op': 'fx'});
        for (final a in rowsOf(fx['accounts'])) {
          final gaps = (a['uncovered'] as List? ?? const []).length;
          if (gaps > 0) _problems.add(l.impHistFxGap('${a['name']}', gaps, '${a['currency']}'));
        }
      } catch (e) {
        _problems.add(l.impHistFxFailed(_message(e)));
      }
      if (!mounted) return;
      setState(() => _step = l.impHistComparing);
      final before = _start.subtract(const Duration(days: 1));
      for (final end in [isoDay(before), isoDay(DateTime.now())]) {
        _checks.add(await _call({'op': 'check', 'end': end}));
      }
      if (mounted) {
        setState(() {
          _pct = 1;
          _step = '';
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = '${_message(e)} ${l.impHistKept}');
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = _preview;
    final book = p?['askviBook'] as Map?;
    final needsFresh = book?['freshBookNeeded'] == true;
    final byType = ((p?['byType'] as Map?) ?? const {}).entries.toList()..sort((a, b) => ((b.value as num?) ?? 0).compareTo((a.value as num?) ?? 0));
    final hint = const TextStyle(color: AP.t3, fontSize: 12.5);
    return ApCard(
      padding: const EdgeInsets.all(AP.s4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(l.impHistTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: AP.s1),
        Text(l.impHistNote, style: hint),
        const SizedBox(height: AP.s3),
        DateField(label: l.impHistStart, value: _start, onChanged: (d) => _busy ? null : setState(() {
          _start = d;
          _preview = null;
        })),
        const SizedBox(height: AP.s2),
        ApButton(l.impHistCheck, icon: TI.search, kind: BtnKind.secondary, loading: _busy && p == null, onPressed: _busy ? null : _check),
        if (p != null) ...[
          const SizedBox(height: AP.s3),
          Text(l.impHistPreview((p['transactions'] as num? ?? 0).toInt(), dayText(context, isoDay(_start)), ((p['accounts'] as Map?)?['create'] as num? ?? 0).toInt())),
          if (byType.isNotEmpty) Text(byType.map((e) => '${e.value} ${'${e.key}'.toLowerCase()}').join(', '), style: hint),
          if (needsFresh)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _fresh,
              title: Text(l.impHistFresh((book?['journals'] as num? ?? 0).toInt()), style: const TextStyle(fontSize: 13.5)),
              onChanged: _busy ? null : (v) => setState(() => _fresh = v == true),
            ),
          const SizedBox(height: AP.s2),
          ApButton(_busy ? l.impRunning : l.impHistRun, icon: TI.upload, loading: _busy, onPressed: _busy || (needsFresh && !_fresh) ? null : _run),
        ],
        if (_busy || _pct > 0) ...[
          const SizedBox(height: AP.s3),
          ClipRRect(borderRadius: BorderRadius.circular(3), child: LinearProgressIndicator(value: _pct == 0 ? null : _pct, minHeight: 6)),
          const SizedBox(height: AP.s1),
          Text(
            [
              if (_step.isNotEmpty) _step else if (_pct >= 1) l.impHistDone,
              if (_counted) l.impHistCounts(_totals['posted']!, _totals['replayed']!, _totals['changed']!, _totals['failed']!),
            ].join(' '),
            style: hint,
          ),
        ],
        for (final c in _checks) ...[
          const SizedBox(height: AP.s1),
          Text(
            rowsOf(c['differences']).isEmpty
                ? l.impHistMatch(dayText(context, c['asOf']), (c['accounts'] as num? ?? 0).toInt())
                : l.impHistDiffer(dayText(context, c['asOf']), rowsOf(c['differences']).length, (c['accounts'] as num? ?? 0).toInt()),
            style: TextStyle(color: rowsOf(c['differences']).isEmpty ? AP.pos : AP.neg),
          ),
          for (final d in rowsOf(c['differences']).take(8))
            Text(l.impHistDiffLine('${d['name']}', money(d['quickbooks']), money(d['askvi'])), style: hint),
        ],
        if (_problems.isNotEmpty) ...[
          const SizedBox(height: AP.s2),
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(l.impHistProblems(_problems.length), style: const TextStyle(fontSize: 13.5)),
            children: [for (final x in _problems) Align(alignment: AlignmentDirectional.centerStart, child: Text(x, style: hint))],
          ),
        ],
        if (_error != null) ...[const SizedBox(height: AP.s2), Text(_error!, style: const TextStyle(color: AP.neg))],
      ]),
    );
  }
}

