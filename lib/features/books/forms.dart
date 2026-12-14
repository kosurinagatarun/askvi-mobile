import 'dart:convert';
import 'package:flutter/material.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/adaptive/date_sheet.dart';
import '../../core/api_client.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../vi/vi_chat.dart' show newViId;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'money.dart';

String isoDay(DateTime d) => d.toIso8601String().substring(0, 10);

/// Fils as the plain number typed into a field.
String plainAmount(num fils) => '${fils ~/ 100}.${(fils.toInt() % 100).toString().padLeft(2, '0')}';

/// The same thing sent again keeps its key, so the books record it once.
/// Changed details get a new key.
class OnceKey {
  String? _body;
  String _key = '';
  String of(Object body) {
    final text = jsonEncode(body);
    if (text != _body) {
      _body = text;
      _key = 'app-${newViId()}';
    }
    return _key;
  }
}

/// The accounting period money is posted into.
Future<String> openPeriodId(Workspace workspace, String companyId, String noPeriod) async {
  final data = await workspace.get(sharedBooks(companyId, 'journals'));
  final id = (data['openPeriod'] as Map?)?['id'];
  if (id is String && id.isNotEmpty) return id;
  throw ApiException(ApiError.rejected, code: noPeriod);
}

/// Anything that changes the books is confirmed first.
Future<bool> confirmFirst(BuildContext context, {required String title, required String body, required String action, String? cancel, bool danger = false, IconData? icon}) async {
  final l = context.l10n;
  Widget content(BuildContext c) => Padding(
    padding: const EdgeInsets.fromLTRB(AP.s5, AP.s2, AP.s5, AP.s6),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: danger ? AP.negBg : AP.tint, borderRadius: BorderRadius.circular(22)),
            child: Icon(icon ?? (danger ? TI.trash : TI.help), size: 28, color: danger ? AP.neg : AP.mid),
          ),
        ),
        const SizedBox(height: AP.s4),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w300, letterSpacing: -.5, height: 1.12)),
        const SizedBox(height: AP.s2),
        Text(body, textAlign: TextAlign.center, style: const TextStyle(color: AP.t2, fontSize: 14.5, height: 1.45)),
        const SizedBox(height: AP.s5),
        ApButton(action, kind: danger ? BtnKind.danger : BtnKind.primary, onPressed: () => Navigator.pop(c, true)),
        const SizedBox(height: AP.s2),
        ApButton(cancel ?? l.cancel, kind: BtnKind.ghost, onPressed: () => Navigator.pop(c, false)),
      ],
    ),
  );
  final yes = ScreenSize.of(context) == ScreenSize.phone
      ? await showModalBottomSheet<bool>(
          context: context,
          useRootNavigator: true,
          barrierColor: const Color(0x61151515),
          isScrollControlled: true,
          showDragHandle: true,
          backgroundColor: const Color(0xFFF4F4F1),
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AP.rMomentXl))),
          builder: (c) => SafeArea(child: SingleChildScrollView(child: content(c))),
        )
      : await showDialog<bool>(
          context: context,
          builder: (c) => Dialog(
            backgroundColor: const Color(0xFFF4F4F1),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AP.rMomentXl)),
            child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 420), child: Padding(padding: const EdgeInsets.only(top: AP.s4), child: content(c))),
          ),
        );
  return yes == true;
}

class DateField extends StatelessWidget {
  const DateField({super.key, required this.label, required this.value, required this.onChanged});
  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () async {
      final picked = await showApDatePicker(
        context: context,
        initialDate: value,
        firstDate: DateTime(value.year - 5),
        lastDate: DateTime(value.year + 5),
      );
      if (picked != null) onChanged(picked);
    },
    child: labelAbove(
      InputDecoration(labelText: label, suffixIcon: const Icon(TI.calendar, size: 20)),
      (d) => InputDecorator(decoration: d, child: Text(dayText(context, isoDay(value)))),
    ),
  );
}

/// A labelled list of choices, value to what it is called.
class PickField<T> extends StatelessWidget {
  const PickField({super.key, required this.label, required this.value, required this.options, required this.onChanged});
  final String label;
  final T? value;
  final Map<T, String> options;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => labelAbove(
    InputDecoration(labelText: label, contentPadding: const EdgeInsets.symmetric(horizontal: 12)),
    (d) => InputDecorator(
    decoration: d,
    isEmpty: value == null,
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: options.containsKey(value) ? value : null,
        // Full height, so it can be tapped.
        isDense: false,
        isExpanded: true,
        icon: const Icon(TI.selector, size: 18),
        items: [
          for (final MapEntry(:key, value: name) in options.entries)
            DropdownMenuItem(value: key, child: Text(name, overflow: TextOverflow.ellipsis)),
        ],
        onChanged: (next) {
          if (next != null) onChanged(next);
        },
      ),
    ),
  ));
}

/// Fields of a short form in a sheet, spaced and lifted above the keyboard.
class SheetForm extends StatelessWidget {
  const SheetForm({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, child) in children.indexed) ...[if (i > 0) const SizedBox(height: AP.s3), child],
      ],
    ),
  );
}

/// Why a form was not sent.
class FormError extends StatelessWidget {
  const FormError(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) => Semantics(liveRegion: true, child: Text(text, style: const TextStyle(color: AP.neg)));
}

/// Asks, then takes a saved record off its list. Returns whether it did.
Future<bool> removeRecord(BuildContext context, {required String name, required Future<void> Function() remove}) async {
  final l = context.l10n;
  final yes = await confirmFirst(context, title: l.removeNamedTitle(name), body: l.removeRecordBody(name), action: l.removeLabel, danger: true);
  if (!yes || !context.mounted) return false;
  return attempt(context, remove);
}
