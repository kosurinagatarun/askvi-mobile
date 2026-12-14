import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'companies.dart';
import 'intake.dart';

/// Fix the company's details (same as the website's Edit details), and delete it while nothing was added.
class EditCompanyScreen extends ConsumerWidget {
  const EditCompanyScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return CompanyPage(
      title: l.editDetails,
      body: (company) => Remote(
        '/companies/${company.id}',
        builder: (data, refresh) => _EditForm(companyId: company.id, company: data['company'] as Json? ?? const {}),
      ),
    );
  }
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm({required this.companyId, required this.company});
  final String companyId;
  final Json company;
  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  late final Map<String, TextEditingController> _fields;
  bool _busy = false;

  static const _keyOf = {
    'legalName': 'name',
    'jurisdiction': 'jurisdiction',
    'legalForm': 'legalForm',
    'licenceNumber': 'licenceNumber',
    'registrationNumber': 'registrationNumber',
    'incorporationDate': 'incorporationDate',
    'licenceExpiry': 'licenceExpiry',
  };

  @override
  void initState() {
    super.initState();
    _fields = {for (final k in companyFields) k: TextEditingController(text: '${widget.company[_keyOf[k]] ?? ''}'.replaceAll('null', ''))};
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l10n;
    setState(() => _busy = true);
    final values = {for (final e in _fields.entries) e.key: e.value.text.trim()};
    final done = await attempt(context, () => ref.read(workspaceProvider).post('/companies/${widget.companyId}/confirm', {...values, 'rejectedActivities': <String>[]}));
    if (!mounted) return;
    setState(() => _busy = false);
    if (!done) return;
    ref.invalidate(companiesProvider);
    ref.invalidate(remoteProvider('/companies/${widget.companyId}'));
    toast(context, l.companySaved);
    context.go('/company');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final labels = {
      'legalName': l.fieldLegalName,
      'jurisdiction': l.fieldPlace,
      'legalForm': l.fieldLegalForm,
      'licenceNumber': l.fieldLicenceNumber,
      'registrationNumber': l.fieldRegistrationNumber,
      'incorporationDate': l.fieldIssueDate,
      'licenceExpiry': l.fieldExpiry,
    };
    return ApScroll(
      maxWidth: 640,
      children: [
        for (final key in companyFields) ...[
          const SizedBox(height: AP.s3),
          ApField(
            key: ValueKey(key),
            label: labels[key]!,
            controller: _fields[key]!,
            hint: key == 'incorporationDate' || key == 'licenceExpiry' ? 'YYYY-MM-DD' : null,
            keyboard: key == 'incorporationDate' || key == 'licenceExpiry' ? TextInputType.datetime : null,
          ),
        ],
        const SizedBox(height: AP.s5),
        ApButton(l.save, icon: TI.check, loading: _busy, onPressed: _save),
        const SizedBox(height: AP.s8),
        _DeleteCompany(companyId: widget.companyId, name: '${widget.company['name'] ?? ''}'),
        const SizedBox(height: AP.s8),
      ],
    );
  }
}

class _DeleteCompany extends ConsumerWidget {
  const _DeleteCompany({required this.companyId, required this.name});
  final String companyId;
  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final check = ref.watch(remoteProvider('/companies/$companyId/delete')).value;
    if (check == null || check['isOwner'] != true) return const SizedBox.shrink();
    final blockers = (check['blockers'] as List? ?? const []).map((b) => '$b').toList();
    return ApCard(
      padding: const EdgeInsets.all(AP.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.deleteCompany, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: AP.s2),
          if (check['canDelete'] == true) ...[
            Text(l.deleteCompanyIntro, style: const TextStyle(color: AP.t2, height: 1.45)),
            const SizedBox(height: AP.s3),
            ApButton(l.deleteCompany, icon: TI.trash, kind: BtnKind.danger, onPressed: () => _delete(context, ref)),
          ] else
            Text(l.deleteCompanyBlocked(blockers.join(', ')), style: const TextStyle(color: AP.t2, height: 1.45)),
        ],
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final typed = TextEditingController();
    final yes = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(l.deleteCompany),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.deleteCompanyConfirm(name), style: const TextStyle(height: 1.45)),
            const SizedBox(height: AP.s3),
            TextField(controller: typed, autofocus: true, decoration: InputDecoration(hintText: name), onChanged: (_) => setState(() {})),
          ]),
          actions: [
            TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.cancel)),
            TextButton(
              onPressed: typed.text.trim().toLowerCase() == name.trim().toLowerCase() ? () => Navigator.of(c).pop(true) : null,
              child: Text(l.deleteCompany, style: const TextStyle(color: AP.neg)),
            ),
          ],
        ),
      ),
    );
    if (yes != true || !context.mounted) return;
    final done = await attempt(context, () => ref.read(workspaceProvider).post('/companies/$companyId/delete', {'confirmName': typed.text.trim()}));
    if (!done || !context.mounted) return;
    ref.invalidate(companiesProvider);
    toast(context, l.companyDeleted);
    context.go('/home');
  }
}
