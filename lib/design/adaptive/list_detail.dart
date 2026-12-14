import 'package:flutter/material.dart';
import '../tokens.dart';
import 'states.dart';
import '../icons.dart';

/// List and detail side by side where there is room; otherwise the detail opens on top.
class ApListDetail<T> extends StatefulWidget {
  const ApListDetail({
    super.key,
    required this.items,
    required this.idOf,
    required this.titleOf,
    required this.rowBuilder,
    required this.detailBuilder,
    required this.pickHint,
  });
  final List<T> items;
  final String Function(T) idOf;
  final String Function(T) titleOf;
  final Widget Function(BuildContext, T, bool selected) rowBuilder;
  final Widget Function(BuildContext, T) detailBuilder;
  final String pickHint;

  static const twoPaneFrom = 720.0;

  @override
  State<ApListDetail<T>> createState() => _State<T>();
}

class _State<T> extends State<ApListDetail<T>> {
  String? _selected; // the id, so a refresh keeps the choice

  void _open(T item, bool twoPane) {
    setState(() => _selected = widget.idOf(item));
    if (twoPane) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (c) => Scaffold(
          appBar: AppBar(
            title: Text(widget.titleOf(item), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
          ),
          body: widget.detailBuilder(c, item),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final twoPane = box.maxWidth >= ApListDetail.twoPaneFrom;
      final current = widget.items.where((i) => widget.idOf(i) == _selected).firstOrNull;
      final list = ListView.separated(
        itemCount: widget.items.length,
        separatorBuilder: (_, _) => const Divider(height: 1, color: AP.line2),
        itemBuilder: (c, i) {
          final item = widget.items[i];
          final on = twoPane && widget.idOf(item) == _selected;
          return Material(
            color: on ? AP.tint : AP.surf,
            child: InkWell(onTap: () => _open(item, twoPane), child: widget.rowBuilder(c, item, on)),
          );
        },
      );
      if (!twoPane) return list;
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: 340, child: list),
          const VerticalDivider(width: 1, color: AP.line),
          Expanded(
            child: current == null
                ? ApMessage(icon: TI.pick, title: widget.pickHint)
                : widget.detailBuilder(context, current),
          ),
        ],
      );
    },
  );
}
