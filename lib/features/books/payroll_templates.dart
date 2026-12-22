import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/states.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'books_screens.dart';
import 'forms.dart' show confirmFirst, PickField, SheetForm;

TextStyle get _note => TextStyle(color: AP.t2, fontSize: 13);

/// The website's "Bank file templates" (Payroll settings): the company's own column layouts for its bank or exchange house.
class PayrollTemplatesScreen extends ConsumerWidget {
  const PayrollTemplatesScreen({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, String companyId, Json t) async {
    final l = context.l10n;
    final sure = await confirmFirst(context, title: l.payTDelete('${t['name']}'), body: l.payTDeleteBody, action: l.payTDelete('${t['name']}'), icon: TI.trash, danger: true);
    if (!sure || !context.mounted) return;
    await attempt(context, () => ref.read(workspaceProvider).post('/payroll/$companyId/templates', {'action': 'delete', 'templateId': t['id']}));
    ref.invalidate(remoteProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return BooksPage(
      title: l.payTTitle,
      path: (id) => '/payroll/$id/templates',
      build_: (context, data, companyId) {
        final templates = rowsOf(data['templates']);
        final fields = {for (final f in rowsOf(data['fields'])) '${f['id']}': '${f['label']}'};
        return [
          Text(l.payTHelp, style: _note),
          const SizedBox(height: AP.s3),
          if (templates.isEmpty)
            ApMessage(title: l.payTEmpty, icon: TI.documents)
          else
            CardList([
              for (final t in templates)
                ApRow(
                  title: '${t['name']}',
                  subtitle: [for (final c in rowsOf(t['columns'])) '${c['header']}'].join(', '),
                  icon: TI.documents,
                  trailing: data['canEdit'] == true
                      ? IconButton(tooltip: l.payTDelete('${t['name']}'), icon: Icon(TI.trash, size: 18, color: AP.t2), onPressed: () => _delete(context, ref, companyId, t))
                      : null,
                ),
            ]),
          if (data['canEdit'] == true) ...[
            const SizedBox(height: AP.s4),
            ApButton(
              l.payTAdd,
              icon: TI.plus,
              onPressed: () async {
                final saved = await showApForm<bool>(context, title: l.payTAdd, builder: (_) => _TemplateForm(companyId: companyId, data: data, fields: fields));
                if (saved == true && context.mounted) {
                  toast(context, l.payTSaved);
                  ref.invalidate(remoteProvider);
                }
              },
            ),
          ],
        ];
      },
    );
  }
}

class _TemplateForm extends ConsumerStatefulWidget {
  const _TemplateForm({required this.companyId, required this.data, required this.fields});
  final String companyId;
  final Json data;
  final Map<String, String> fields;
  @override
  ConsumerState<_TemplateForm> createState() => _TemplateFormState();
}

class _TemplateFormState extends ConsumerState<_TemplateForm> {
  final _name = TextEditingController();
  String _separator = 'comma';
  bool _header = true;
  bool _wpsOnly = true;
  late final List<(String, TextEditingController)> _columns = [
    for (final f in widget.data['starter'] as List? ?? const ['employeeNo', 'name', 'routingCode', 'account', 'net', 'currency']) ('$f', TextEditingController()),
  ];
  bool _busy = false;

  int get _max => widget.data['maxColumns'] as int? ?? 15;

  @override
  void dispose() {
    _name.dispose();
    for (final (_, c) in _columns) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    // The server checks it with the website's rules (name, separator, 1 to 15 columns, net salary included) and says what is wrong.
    final done = await attempt(
      context,
      () => ref.read(workspaceProvider).post('/payroll/${widget.companyId}/templates', {
        'action': 'save',
        'name': _name.text.trim(),
        'delimiter': _separator,
        'includeHeader': _header,
        'wpsOnly': _wpsOnly,
        'columns': [
          for (final (field, heading) in _columns)
            if (field.isNotEmpty) {'field': field, 'header': heading.text.trim()},
        ],
      }),
    );
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final options = {'': l.payTNotUsed, ...widget.fields};
    return SheetForm(
      children: [
        ApTextField(controller: _name, maxLength: 60, decoration: InputDecoration(labelText: l.payTName, helperText: l.payTNameHint)),
        PickField<String>(
          label: l.payTSeparator,
          value: _separator,
          options: {for (final s in rowsOf(widget.data['separators'])) '${s['id']}': '${s['label']}'},
          onChanged: (v) => setState(() => _separator = v),
        ),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.payTHeader), value: _header, onChanged: (v) => setState(() => _header = v)),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.payTWpsOnly), value: _wpsOnly, onChanged: (v) => setState(() => _wpsOnly = v)),
        for (var i = 0; i < _columns.length; i++) ...[
          PickField<String>(
            label: l.payTColumn(i + 1),
            value: _columns[i].$1,
            options: options,
            onChanged: (v) => setState(() => _columns[i] = (v, _columns[i].$2)),
          ),
          ApTextField(controller: _columns[i].$2, maxLength: 60, decoration: InputDecoration(labelText: l.payTHeading)),
        ],
        if (_columns.length < _max)
          ApButton(l.payTAddColumn, icon: TI.plus, kind: BtnKind.ghost, onPressed: () => setState(() => _columns.add(('', TextEditingController())))),
      ],
      foot: FormFoot(main: ApButton(l.payTSave, loading: _busy, onPressed: _save)),
    );
  }
}
