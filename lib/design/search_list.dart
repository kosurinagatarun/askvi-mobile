import 'package:flutter/material.dart';
import '../l10n/l10n.dart';
import 'adaptive/states.dart';
import 'icons.dart';
import 'tokens.dart';
import 'widgets.dart';

/// A list with a search field and, where rows have a status, filters ("All", "Unpaid", "Paid").
/// It looks through what is loaded; [capped] says there may be older ones that are not.
class SearchList extends StatefulWidget {
  const SearchList({super.key, required this.rows, required this.text, required this.builder, this.filters = const [], this.capped = false});
  final List<Map<String, dynamic>> rows;

  /// The words a row is found by.
  final String Function(Map<String, dynamic> row) text;
  final List<(String, bool Function(Map<String, dynamic> row))> filters;
  final Widget Function(List<Map<String, dynamic>> shown) builder;
  final bool capped;

  @override
  State<SearchList> createState() => _SearchListState();
}

/// Money as a person may type it: 1250.00 and 1,250.00.
String amountWords(Object? fils) {
  final value = fils is num ? fils.toInt() : int.tryParse('$fils');
  if (value == null) return '';
  final plain = '${value.abs() ~/ 100}.${(value.abs() % 100).toString().padLeft(2, '0')}';
  return '$plain ${plain.replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+\.)'), (m) => '${m[1]},')}';
}

class _SearchListState extends State<SearchList> {
  final _search = TextEditingController();
  int _filter = 0;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() => setState(() {
    _search.clear();
    _filter = 0;
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final words = _search.text.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final shown = [
      for (final row in widget.rows)
        if (_filter == 0 || _filter > widget.filters.length || widget.filters[_filter - 1].$2(row))
          if (words.isEmpty || words.every(widget.text(row).toLowerCase().contains)) row,
    ];
    final labels = [l.listAll, for (final (label, _) in widget.filters) label];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApTextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: l.navSearch,
            prefixIcon: const Icon(TI.search, size: 20),
            suffixIcon: _search.text.isEmpty ? null : IconButton(tooltip: l.clear, icon: const Icon(TI.close, size: 18), onPressed: () => setState(_search.clear)),
          ),
        ),
        if (widget.filters.isNotEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                for (final (i, label) in labels.indexed) ...[
                  if (i > 0) const SizedBox(width: AP.s2),
                  _FilterPill(label, selected: _filter == i, onTap: () => setState(() => _filter = i)),
                ],
              ],
            ),
          ),
        SizedBox(height: widget.filters.isEmpty ? AP.s3 : 6),
        if (shown.isEmpty)
          Padding(padding: const EdgeInsets.only(top: AP.s4), child: ApMessage(title: l.listNoMatch, icon: TI.search, action: l.listShowAll, onAction: _clear))
        else
          widget.builder(shown),
        if (widget.capped)
          Padding(padding: const EdgeInsets.only(top: AP.s3), child: Text(l.listCapped(widget.rows.length), textAlign: TextAlign.center, style: TextStyle(color: AP.t3, fontSize: 12.5))),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill(this.label, {required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      // A finger-sized target around a small pill.
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        child: Align(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: selected ? AP.mid : AP.surf2,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: selected ? AP.mid : AP.line3),
            ),
            child: Text(label, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: selected ? AP.onBlue : AP.t2)),
          ),
        ),
      ),
    ),
  );
}
