import 'package:flutter/material.dart';
import '../icons.dart';
import '../tokens.dart';
import 'sheet.dart';

/// A calendar in the app's own pop-up, in place of Flutter's built-in picker.
Future<DateTime?> showApDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) => showApSheet<DateTime>(
  context,
  title: MaterialLocalizations.of(context).datePickerHelpText,
  window: true,
  builder: (_) => _Calendar(initial: initialDate, first: firstDate, last: lastDate),
);

class _Calendar extends StatefulWidget {
  const _Calendar({required this.initial, required this.first, required this.last});
  final DateTime initial, first, last;
  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  late DateTime _month = DateTime(widget.initial.year, widget.initial.month);

  bool _ok(DateTime d) => !d.isBefore(DateUtils.dateOnly(widget.first)) && !d.isAfter(DateUtils.dateOnly(widget.last));

  void _move(int by) => setState(() => _month = DateTime(_month.year, _month.month + by));

  @override
  Widget build(BuildContext context) {
    final m = MaterialLocalizations.of(context);
    final first = m.firstDayOfWeekIndex;
    final blanks = (DateUtils.firstDayOffset(_month.year, _month.month, m) );
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final cells = <Widget>[
      for (var i = 0; i < 7; i++)
        Center(child: Text(m.narrowWeekdays[(first + i) % 7], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AP.t3))),
      for (var i = 0; i < blanks; i++) const SizedBox.shrink(),
      for (var d = 1; d <= days; d++) _day(DateTime(_month.year, _month.month, d)),
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(tooltip: m.previousMonthTooltip, onPressed: () => _move(-1), icon: const Icon(TI.chevronBack)),
            Expanded(child: Center(child: Text(m.formatMonthYear(_month), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)))),
            IconButton(tooltip: m.nextMonthTooltip, onPressed: () => _move(1), icon: const Icon(TI.chevronForward)),
          ],
        ),
        const SizedBox(height: AP.s2),
        GridView.count(crossAxisCount: 7, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), childAspectRatio: 1.15, children: cells),
      ],
    );
  }

  Widget _day(DateTime d) {
    final chosen = DateUtils.isSameDay(d, widget.initial);
    final today = DateUtils.isSameDay(d, DateTime.now());
    final ok = _ok(d);
    return Padding(
      padding: const EdgeInsets.all(2),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: ok ? () => Navigator.of(context).pop(d) : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: chosen ? AP.mid : null,
            border: today && !chosen ? Border.all(color: AP.mid) : null,
          ),
          child: Center(
            child: Text(
              '${d.day}',
              style: TextStyle(fontSize: 14, fontWeight: chosen ? FontWeight.w700 : FontWeight.w500, color: chosen ? Colors.white : (ok ? AP.t1 : AP.t4)),
            ),
          ),
        ),
      ),
    );
  }
}
