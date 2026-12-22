import 'package:flutter/material.dart';

import '../../design/tokens.dart';

/// Presentation only: how a table in one of Vi's answers is shown.
///
///  cards    documents, employees, compliance records -> one card per row
///  compact  quotations, invoices, financial reports  -> tight table, wrapped text
///  table    anything else                            -> the normal table
///
/// The same rules are written in TypeScript in askvi-voice/src/lib/vi-agent/table-shape.ts;
/// keep the two lists in step.
enum ViTableLayout { cards, compact, table }

/// One piece of an answer: prose (markdown) or a table.
class ViBlock {
  const ViBlock.text(this.text) : table = null;
  const ViBlock.table(ViTableData this.table) : text = null;
  final String? text;
  final ViTableData? table;
}

class ViTableData {
  const ViTableData(this.heads, this.rows);
  final List<String> heads;
  final List<List<String>> rows;
}

class ViTableShape {
  const ViTableShape(
    this.layout,
    this.titleCol,
    this.statusCol,
    this.moneyCols,
  );
  final ViTableLayout layout;
  final int titleCol;
  final int statusCol;
  final List<int> moneyCols;
}

final _separator = RegExp(r'^\s*\|?\s*:?-{3,}:?\s*(\|\s*:?-{3,}:?\s*)*\|?\s*$');
final _link = RegExp(r'\[([^\]]*)\]\(([^)]*)\)');

List<String> _cells(String line) {
  var s = line.trim();
  if (s.startsWith('|')) s = s.substring(1);
  if (s.endsWith('|') && !s.endsWith(r'\|')) s = s.substring(0, s.length - 1);
  return s
      .split(RegExp(r'(?<!\\)\|'))
      .map((c) => c.replaceAll(r'\|', '|').trim())
      .toList();
}

/// Splits an answer into prose and GitHub-style tables. Text without a table
/// comes back as one text block, untouched.
List<ViBlock> splitViBlocks(String text) {
  final lines = text.split('\n');
  final out = <ViBlock>[];
  final prose = <String>[];
  void flush() {
    if (prose.isEmpty) return;
    final joined = prose.join('\n');
    if (joined.trim().isNotEmpty) out.add(ViBlock.text(joined));
    prose.clear();
  }

  var i = 0;
  while (i < lines.length) {
    final isHead =
        lines[i].contains('|') &&
        i + 1 < lines.length &&
        _separator.hasMatch(lines[i + 1]) &&
        lines[i + 1].contains('-');
    if (!isHead) {
      prose.add(lines[i++]);
      continue;
    }
    final heads = _cells(lines[i]);
    final rows = <List<String>>[];
    var j = i + 2;
    while (j < lines.length &&
        lines[j].trim().isNotEmpty &&
        lines[j].contains('|')) {
      final row = _cells(lines[j++]);
      rows.add([
        for (var c = 0; c < heads.length; c++) c < row.length ? row[c] : '',
      ]);
    }
    flush();
    out.add(ViBlock.table(ViTableData(heads, rows)));
    i = j;
  }
  flush();
  return out;
}

/// A cell without markdown marks.
String plainCell(String text) => text
    .replaceAllMapped(_link, (m) => m[1] ?? '')
    .replaceAll(RegExp(r'\*\*|__|`'), '')
    .trim();

String? _firstHref(Iterable<String> cells) {
  for (final cell in cells) {
    final m = _link.firstMatch(cell);
    if (m != null && (m[2] ?? '').isNotEmpty) return m[2];
  }
  return null;
}

final _cardWords = RegExp(
  r'\b(documents?|doc|employees?|staff|passport|visa|emirates\s*id|eid|labou?r\s*card|licen[cs]e|expir\w*|compliance|obligations?|filings?|renewals?|designation|nationality|authority|requirements?|certificates?)\b',
  caseSensitive: false,
);
final _financeWords = RegExp(
  r'\b(invoices?|quot\w*|estimates?|bills?|amount|total|subtotal|balance|debit|credit|vat|tax|price|qty|quantity|unit|revenue|expenses?|income|profit|cost|account|aed|paid|outstanding)\b',
  caseSensitive: false,
);
final _titleWords = RegExp(
  r'\b(name|employee|document|obligation|requirement|licen[cs]e|certificate|item|staff)\b',
  caseSensitive: false,
);
final _statusWords = RegExp(r'^(status|state)$', caseSensitive: false);
final _moneyCell = RegExp(
  r'^(?:AED|USD|EUR|GBP|SAR|INR)?\s?[−-]?\(?[\d,]+(?:\.\d+)?\)?(?:\s?(?:AED|%))?$',
);
final _moneyHeader = RegExp(
  r'\b(amount|total|subtotal|balance|debit|credit|vat|tax|price|revenue|expenses?|income|profit|cost|paid|outstanding|aed)\b',
  caseSensitive: false,
);
final _digit = RegExp(r'\d');
final _shortWhole = RegExp(r'^\d{1,3}$');

ViTableShape classifyViTable(ViTableData data) {
  final heads = data.heads.map(plainCell).toList();
  final cardScore = heads.where(_cardWords.hasMatch).length;
  final financeScore = heads.where(_financeWords.hasMatch).length;
  final money = <int>[];
  for (var col = 0; col < heads.length; col++) {
    final cells = data.rows
        .map((r) => plainCell(r[col]))
        .where((c) => c.isNotEmpty)
        .toList();
    final numeric =
        cells.isNotEmpty &&
        cells
                    .where(
                      (c) =>
                          _digit.hasMatch(c) &&
                          _moneyCell.hasMatch(c) &&
                          !_shortWhole.hasMatch(c),
                    )
                    .length /
                cells.length >=
            0.6;
    if (_moneyHeader.hasMatch(heads[col]) || numeric) money.add(col);
  }
  final title = heads.indexWhere(_titleWords.hasMatch);
  final titleCol = title >= 0 ? title : 0;
  final statusCol = heads.indexWhere(_statusWords.hasMatch);
  if (heads.length >= 2 &&
      data.rows.isNotEmpty &&
      cardScore > 0 &&
      cardScore > financeScore) {
    return ViTableShape(ViTableLayout.cards, titleCol, statusCol, money);
  }
  if (financeScore > 0 || money.isNotEmpty) {
    return ViTableShape(ViTableLayout.compact, titleCol, statusCol, money);
  }
  return ViTableShape(ViTableLayout.table, titleCol, statusCol, money);
}

enum _Tone { pos, warn, neg, info, mute }

const _status = <String, _Tone>{
  'paid': _Tone.pos,
  'received': _Tone.pos,
  'done': _Tone.pos,
  'filed': _Tone.pos,
  'active': _Tone.pos,
  'approved': _Tone.pos,
  'valid': _Tone.pos,
  'completed': _Tone.pos,
  'accepted': _Tone.pos,
  'issued': _Tone.info,
  'posted': _Tone.info,
  'sent': _Tone.info,
  'part paid': _Tone.info,
  'partly paid': _Tone.info,
  'partially paid': _Tone.info,
  'upcoming': _Tone.info,
  'scheduled': _Tone.info,
  'in progress': _Tone.info,
  'assigned': _Tone.info,
  'submitted': _Tone.info,
  'new': _Tone.info,
  'unpaid': _Tone.warn,
  'due': _Tone.warn,
  'due soon': _Tone.warn,
  'open': _Tone.warn,
  'pending': _Tone.warn,
  'expiring': _Tone.warn,
  'expiring soon': _Tone.warn,
  'action needed': _Tone.warn,
  'missing': _Tone.warn,
  'overdue': _Tone.neg,
  'due today': _Tone.neg,
  'expires today': _Tone.neg,
  'expired': _Tone.neg,
  'late': _Tone.neg,
  'rejected': _Tone.neg,
  'failed': _Tone.neg,
  'due later': _Tone.mute,
  'cancelled': _Tone.mute,
  'draft': _Tone.mute,
  'not tracked': _Tone.mute,
  'closed': _Tone.mute,
};

(Color, Color) _toneColors(_Tone tone) => switch (tone) {
  _Tone.pos => (AP.posBg, AP.pos),
  _Tone.warn => (AP.warnBg, AP.warn),
  _Tone.neg => (AP.negBg, AP.neg),
  _Tone.info => (AP.infoBg, AP.info),
  _Tone.mute => (AP.surf3, AP.t2),
};

class _Badge extends StatelessWidget {
  const _Badge(this.text, this.tone);
  final String text;
  final _Tone tone;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = _toneColors(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AP.rXs),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          height: 1.2,
        ),
      ),
    );
  }
}

/// A table of an answer as native widgets.
class ViTableView extends StatelessWidget {
  const ViTableView({super.key, required this.data, this.onOpen});
  final ViTableData data;

  /// Called with the first link in a row when its card or row is tapped.
  final void Function(String href)? onOpen;

  @override
  Widget build(BuildContext context) {
    final shape = classifyViTable(data);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AP.s2),
      child: LayoutBuilder(
        builder: (context, box) {
          // On a phone a list never slides sideways: four or more columns, or too many to fit, become
          // one card per row (owner, 2026-12-22).
          final cols = data.heads.length;
          final phone = MediaQuery.sizeOf(context).width < 600;
          final cards = shape.layout == ViTableLayout.cards || (phone && data.rows.isNotEmpty && (cols >= 4 || cols * 76.0 > box.maxWidth));
          return cards ? _Cards(data, shape, onOpen) : _Grid(data, shape, onOpen);
        },
      ),
    );
  }
}

class _Cards extends StatelessWidget {
  const _Cards(this.data, this.shape, this.onOpen);
  final ViTableData data;
  final ViTableShape shape;
  final void Function(String href)? onOpen;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final row in data.rows)
          Padding(
            padding: const EdgeInsets.only(bottom: AP.s2),
            child: _card(row),
          ),
      ],
    );
  }

  Widget _card(List<String> row) {
    final href = _firstHref(row);
    final title = plainCell(row[shape.titleCol]);
    final status = shape.statusCol >= 0 ? plainCell(row[shape.statusCol]) : '';
    final fields = <(String, String)>[
      for (var c = 0; c < row.length; c++)
        if (c != shape.titleCol &&
            c != shape.statusCol &&
            plainCell(row[c]).isNotEmpty)
          (plainCell(data.heads[c]), plainCell(row[c])),
    ];
    return Semantics(
      container: true,
      child: Material(
        color: AP.surf2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AP.rSm),
          side: BorderSide(color: AP.line),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AP.rSm),
          onTap: href == null || onOpen == null ? null : () => onOpen!(href),
          child: Padding(
            padding: const EdgeInsets.all(AP.s3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(
                          color: AP.t1,
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ),
                    if (status.isNotEmpty) ...[
                      const SizedBox(width: AP.s2),
                      _value(status, badgeOnly: true),
                    ],
                  ],
                ),
                if (fields.isNotEmpty) ...[
                  const SizedBox(height: AP.s2),
                  Divider(height: 1, color: AP.line2),
                  const SizedBox(height: AP.s2),
                  for (final (label, value) in fields)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 4,
                            child: Text(
                              label,
                              style: TextStyle(
                                color: AP.t3,
                                fontSize: 12.5,
                                height: 1.35,
                              ),
                            ),
                          ),
                          const SizedBox(width: AP.s3),
                          Expanded(
                            flex: 6,
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: _value(value),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _value(String text, {bool badgeOnly = false}) {
    final tone = _status[text.toLowerCase()];
    if (tone != null) return _Badge(text, tone);
    return Text(
      text,
      textAlign: TextAlign.end,
      style: TextStyle(color: AP.t1, fontSize: 13, height: 1.35),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid(this.data, this.shape, this.onOpen);
  final ViTableData data;
  final ViTableShape shape;
  final void Function(String href)? onOpen;

  @override
  Widget build(BuildContext context) {
    final compact = shape.layout == ViTableLayout.compact;
    final cols = data.heads.length;
    final pad = compact
        ? const EdgeInsets.symmetric(horizontal: 8, vertical: 7)
        : const EdgeInsets.symmetric(horizontal: 10, vertical: 9);
    final size = compact ? 12.5 : 13.5;
    Widget cell(String raw, int col, {bool head = false}) {
      final text = plainCell(raw);
      final money = shape.moneyCols.contains(col);
      final tone = head ? null : _status[text.toLowerCase()];
      final negative =
          money && !head && RegExp(r'^[(−-]|AED\s?[−-]').hasMatch(text);
      return Padding(
        padding: pad,
        child: tone != null
            ? Align(
                alignment: AlignmentDirectional.centerStart,
                child: _Badge(text, tone),
              )
            : Text(
                text,
                textAlign: money ? TextAlign.end : TextAlign.start,
                softWrap: !(money && !head),
                style: TextStyle(
                  color: head ? AP.t2 : (negative ? AP.neg : AP.t1),
                  fontSize: head ? size - 1 : size,
                  fontWeight: head || (col == 0 && !money) || money
                      ? FontWeight.w600
                      : FontWeight.w400,
                  height: 1.35,
                  fontFeatures: money
                      ? const [FontFeature.tabularFigures()]
                      : null,
                ),
              ),
      );
    }

    Widget table(double? width) {
      final rows = [
        TableRow(
          decoration: BoxDecoration(color: AP.surf),
          children: [
            for (var c = 0; c < cols; c++) cell(data.heads[c], c, head: true),
          ],
        ),
        for (final row in data.rows)
          TableRow(
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AP.line2)),
            ),
            children: [for (var c = 0; c < cols; c++) cell(row[c], c)],
          ),
      ];
      return Table(
        columnWidths: {
          for (var c = 0; c < cols; c++)
            c: shape.moneyCols.contains(c)
                ? const IntrinsicColumnWidth()
                : const FlexColumnWidth(),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.top,
        children: rows,
      );
    }

    return LayoutBuilder(
      builder: (context, box) {
        // Wrap text first; scroll sideways only when the columns cannot fit at all.
        final need = cols * 76.0;
        final scroll = box.maxWidth.isFinite && need > box.maxWidth;
        final body = scroll
            ? SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(width: need, child: table(need)),
              )
            : table(null);
        return Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AP.surf2,
            borderRadius: BorderRadius.circular(AP.rSm),
            border: Border.all(color: AP.line),
          ),
          child: body,
        );
      },
    );
  }
}
