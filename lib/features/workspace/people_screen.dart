import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import 'labels.dart';
import 'parts.dart';
import 'workspace.dart';

/// The roles the server accepts, in the order offered.
const _roles = ['shareholder', 'partner', 'investor', 'manager', 'director', 'ubo', 'signatory', 'employee'];

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CompanyPage(
      title: l.navPeople,
      body: (company) => Remote(
        '/companies/${company.id}',
        builder: (data, refresh) {
          // One row per person with all their roles; only the owner can change them.
          final people = data['parties'] is List
              ? rowsOf(data['parties'])
              : [
                  for (final p in rowsOf(data['people'])) {...p, 'roles': [p['role']]},
                ];
          final canEdit = data['canEdit'] == true && data['parties'] is List;
          Future<void> edit([Json? person]) async {
            final saved = await showApSheet<bool>(
              context,
              title: person == null ? l.addPerson : l.editPerson,
              builder: (_) => _PersonForm(companyId: company.id, person: person),
            );
            if (saved == true) await refresh();
          }

          return ApScroll(
            maxWidth: 860,
            onRefresh: refresh,
            children: [
              if (canEdit) ...[ApButton(l.addPerson, icon: TI.plus, onPressed: edit), const SizedBox(height: AP.s4)],
              if (people.isEmpty)
                ApMessage(title: l.noPeople, body: l.noPeopleBody, icon: TI.people)
              else
                Column(children: [
                  for (final p in people)
                    ApRecord(
                      title: '${p['name']}',
                      fields: [
                        (l.recRoles, Text(joined([for (final role in p['roles'] as List? ?? const []) roleLabel(l, role)]))),
                        if (p['ownership'] is num) (l.recOwnership, Text('${p['ownership']}%')),
                        if ('${p['jobTitle'] ?? ''}'.isNotEmpty) (l.jobTitle, Text('${p['jobTitle']}')),
                      ],
                      onTap: canEdit ? () => edit(p) : null,
                    ),
                ]),
            ],
          );
        },
      ),
    );
  }
}

class _PersonForm extends ConsumerStatefulWidget {
  const _PersonForm({required this.companyId, this.person});
  final String companyId;
  final Json? person;
  @override
  ConsumerState<_PersonForm> createState() => _PersonFormState();
}

class _PersonFormState extends ConsumerState<_PersonForm> {
  late final _name = TextEditingController(text: widget.person?['name'] as String? ?? '');
  late final _ownership = TextEditingController(text: '${widget.person?['ownership'] ?? ''}');
  late final _job = TextEditingController(text: widget.person?['jobTitle'] as String? ?? '');
  late String _kind = widget.person?['kind'] as String? ?? 'individual';
  late final Set<String> _chosen = {...(widget.person?['roles'] as List? ?? const []).whereType<String>()};
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _ownership.dispose();
    _job.dispose();
    super.dispose();
  }

  bool get _owns => _chosen.contains('shareholder') || _chosen.contains('partner');

  Future<void> _save() async {
    final l = context.l10n;
    if (_name.text.trim().length < 2 || _chosen.isEmpty) return toast(context, l.nameAndRole);
    final share = _ownership.text.trim();
    final percent = double.tryParse(share);
    if (_owns && share.isNotEmpty && (percent == null || percent < 0 || percent > 100)) return toast(context, l.ownershipRange);
    setState(() => _busy = true);
    final saved = await attempt(context, () async {
      await ref.read(workspaceProvider).post('/companies/${widget.companyId}/people', {
        'id': ?widget.person?['id'],
        'name': _name.text.trim(),
        'kind': _kind,
        'roles': _chosen.toList(),
        'ownership': _owns && share.isNotEmpty ? percent : null,
        'jobTitle': _chosen.contains('employee') ? _job.text.trim() : null,
      });
    });
    if (!mounted) return;
    if (saved) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final company = _kind == 'corporate';
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ApField(label: l.personName, controller: _name),
          const SizedBox(height: AP.s3),
          // The kind of record cannot change once saved.
          if (widget.person == null) ...[
            SegmentedButton<String>(
              segments: [
                ButtonSegment(value: 'individual', label: Text(l.kindPerson)),
                ButtonSegment(value: 'corporate', label: Text(l.kindCompanyOwner)),
              ],
              selected: {_kind},
              onSelectionChanged: (v) => setState(() {
                _kind = v.first;
                if (_kind == 'corporate') _chosen.removeAll(['ubo', 'employee']);
              }),
            ),
            const SizedBox(height: AP.s3),
          ],
          Text(l.rolesLabel, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AP.t2)),
          const SizedBox(height: AP.s1),
          Wrap(
            spacing: AP.s2,
            runSpacing: AP.s2,
            children: [
              for (final role in _roles)
                if (!company || (role != 'ubo' && role != 'employee'))
                  FilterChip(
                    label: Text(roleLabel(l, role)),
                    selected: _chosen.contains(role),
                    onSelected: (on) => setState(() => on ? _chosen.add(role) : _chosen.remove(role)),
                  ),
            ],
          ),
          if (_owns) ...[
            const SizedBox(height: AP.s3),
            ApField(label: l.ownershipLabel, controller: _ownership, keyboard: const TextInputType.numberWithOptions(decimal: true)),
          ],
          if (_chosen.contains('employee')) ...[
            const SizedBox(height: AP.s3),
            ApField(label: l.jobTitleLabel, controller: _job),
          ],
          const SizedBox(height: AP.s4),
          ApButton(l.save, loading: _busy, onPressed: _save),
        ],
      ),
    );
  }
}
