import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import '../company/company_widgets.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';

/// The chosen company's phone, address and team contacts. Only the owner can edit.
class CompanyContact extends ConsumerWidget {
  const CompanyContact({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final company = ref.watch(currentCompanyProvider);
    if (company == null) return const SizedBox.shrink();
    final path = '/settings?companyId=${company.id}';
    final settings = ref.watch(remoteProvider(path));
    final data = settings.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApSectionTitle(l.companyDetails),
        const CompanySwitcher(),
        const SizedBox(height: AP.s3),
        if (data != null)
          _Form(path, data, key: ValueKey(company.id))
        else if (settings.hasError && !settings.isLoading)
          ApCard(
            child: ApRow(title: l.serverTitle, subtitle: l.retry, icon: TI.refresh, onTap: () => ref.invalidate(remoteProvider(path))),
          )
        else
          const LinearProgressIndicator(minHeight: 2),
        if (rowsOf(data?['team']).isNotEmpty) ...[
          ApSectionTitle(l.teamContacts),
          CardList([for (final c in rowsOf(data?['team'])) ApRow(title: '${c['email']}', subtitle: '${c['role']}', icon: TI.people)]),
        ],
      ],
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form(this.path, this.data, {super.key});
  final String path;
  final Json data;
  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  late final Json _profile = widget.data['profile'] as Json? ?? const {};
  late final _mobile = TextEditingController(text: _profile['mobile'] as String? ?? '');
  late final _address = TextEditingController(text: _profile['address'] as String? ?? '');
  bool _busy = false;

  @override
  void dispose() {
    _mobile.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final l = context.l10n;
    setState(() => _busy = true);
    final saved = await attempt(context, () async {
      // Read the logo again just before saving: saving sends it back, and must not undo a newer one.
      final fresh = await ref.read(workspaceProvider).get(widget.path);
      await ref.read(workspaceProvider).post(widget.path, {
        'action': 'profile',
        'profile': {'mobile': _mobile.text, 'address': _address.text, 'logo': (fresh['profile'] as Map?)?['logo']},
      });
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (saved) toast(context, l.saved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final canEdit = widget.data['canEdit'] == true;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApTextField(
          controller: _mobile,
          enabled: canEdit,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(labelText: l.mobileNumber, hintText: '+971501234567'),
        ),
        const SizedBox(height: AP.s3),
        ApTextField(controller: _address, enabled: canEdit, minLines: 2, maxLines: 4, decoration: InputDecoration(labelText: l.address)),
        if (canEdit) ...[
          const SizedBox(height: AP.s3),
          ApButton(l.save, icon: TI.check, kind: BtnKind.secondary, loading: _busy, onPressed: _save),
        ],
      ],
    );
  }
}
