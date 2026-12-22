import 'package:flutter/material.dart';
import '../tokens.dart';
import '../widgets.dart';

class ApColumn {
  const ApColumn(this.label, {this.flex = 1, this.numeric = false});
  final String label;
  final int flex;
  final bool numeric;
}

/// A real table where there is room; stacked rows on a narrow screen.
/// The first column is the row's title.
class ApTable extends StatelessWidget {
  const ApTable({super.key, required this.columns, required this.rows});
  final List<ApColumn> columns;
  final List<List<Widget>> rows;

  static const tableFrom = 600.0;

  @override
  Widget build(BuildContext context) => ApCard(
    child: LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= tableFrom;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (wide) _line([for (final c in columns) Text(c.label, style: TextStyle(fontSize: 12, color: AP.t2))]),
            for (var r = 0; r < rows.length; r++) ...[
              if (wide || r > 0) Divider(height: 1, color: AP.line2),
              wide ? _line(rows[r]) : _stack(rows[r]),
            ],
          ],
        );
      },
    ),
  );

  Widget _line(List<Widget> cells) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: AP.s3),
    child: Row(
      children: [
        for (var i = 0; i < columns.length; i++)
          Expanded(
            flex: columns[i].flex,
            child: Align(
              alignment: columns[i].numeric ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
              child: cells[i],
            ),
          ),
      ],
    ),
  );

  Widget _stack(List<Widget> cells) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: AP.s3),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DefaultTextStyle.merge(
          style: const TextStyle(fontWeight: FontWeight.w600),
          child: cells.first,
        ),
        for (var i = 1; i < columns.length; i++)
          Padding(
            padding: const EdgeInsets.only(top: AP.s1),
            // Side by side where it fits; the value moves under its name where it does not.
            child: SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AP.s3,
                children: [
                  Text(columns[i].label, style: TextStyle(fontSize: 12, color: AP.t2)),
                  cells[i],
                ],
              ),
            ),
          ),
      ],
    ),
  );
}
