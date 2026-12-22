import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/search_list.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/company_widgets.dart';
import 'labels.dart';
import 'parts.dart';
import 'workspace.dart';

/// The roles the server accepts, in the order offered.
const _roles = ['shareholder', 'partner', 'investor', 'manager', 'director', 'ubo', 'signatory', 'employee'];

class PeopleScreen extends ConsumerStatefulWidget {
  const PeopleScreen({super.key});
  @override
  ConsumerState<PeopleScreen> createState() => _PeopleScreenState();
}

class _PeopleScreenState extends ConsumerState<PeopleScreen> {
  /// The website's expiry window: null all, a number of days, or -1 for expired only.
  int? _window;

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
          final expiriesPath = '/companies/${company.id}/people/expiries';
          final expiries = ref.watch(remoteProvider(expiriesPath)).value;
          final byParty = {for (final p in rowsOf(expiries?['people'])) '${p['partyId']}': p};
          Future<void> edit([Json? person]) async {
            final saved = await showApSheet<bool>(
              context,
              title: person == null ? l.addPerson : l.editPerson,
              builder: (_) => _PersonForm(companyId: company.id, person: person),
            );
            if (saved == true) {
              ref.invalidate(remoteProvider(expiriesPath));
              await refresh();
            }
          }

          Future<void> open(Json person) async {
            final detail = byParty['${person['id']}'];
            if (detail == null) {
              if (canEdit) await edit(person);
              return;
            }
            final change = await showApSheet<bool>(
              context,
              title: '${person['name']}',
              builder: (sheet) => _PersonDetail(detail: detail, canEdit: canEdit, onEdit: () => Navigator.of(sheet).pop(true)),
            );
            if (change == true && mounted) await edit(person);
          }

          return ApScroll(
            maxWidth: 860,
            onRefresh: () async {
              ref.invalidate(remoteProvider(expiriesPath));
              await refresh();
            },
            children: [
              if (canEdit) ...[ApButton(l.addPerson, icon: TI.plus, onPressed: edit), const SizedBox(height: AP.s4)],
              if (people.isEmpty)
                ApMessage(title: l.noPeople, body: l.noPeopleBody, icon: TI.people)
              else
                SearchList(rows: people, text: (p) => '${p['name']} ${p['jobTitle'] ?? ''} ${[for (final role in p['roles'] as List? ?? const []) roleLabel(l, role)].join(' ')}', builder: (shown) => Column(children: [
                  for (final p in shown)
                    ApRecord(
                      title: '${p['name']}',
                      fields: [
                        (l.recRoles, Text(joined([for (final role in p['roles'] as List? ?? const []) roleLabel(l, role)]))),
                        if (p['ownership'] is num) (l.recOwnership, Text('${p['ownership']}%')),
                        if ('${p['jobTitle'] ?? ''}'.isNotEmpty) (l.jobTitle, Text('${p['jobTitle']}')),
                        // Passport, visa and Emirates ID, as on the website, once they are on record.
                        if (byParty['${p['id']}'] case final d? when d['kind'] != 'corporate')
                          for (final (label, key) in [(l.pplPassport, 'passport'), (l.pplVisa, 'visa'), (l.pplEid, 'emiratesId')])
                            if ((d[key] as Json?)?['status'] == 'present') (label, Text(_identityText(context, d[key] as Json?))),
                      ],
                      onTap: canEdit || byParty.containsKey('${p['id']}') ? () => open(p) : null,
                    ),
                ]),
                ),
              if (expiries != null) ...[
                ApSectionTitle(l.pplEmployees),
                _ExpiryPanel(
                  people: rowsOf(expiries['people']),
                  window: _window,
                  onWindow: (w) => setState(() => _window = w),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// "Expires 3 Mar 2027", "On file", "Not provided" or "Not applicable", the website's words.
String _identityText(BuildContext context, Json? id, {bool detail = false}) {
  final l = context.l10n;
  return switch (id?['status']) {
    'not_applicable' => l.pplNotApplicable,
    'not_provided' when !detail => l.pplNotProvided,
    _ when id?['expiry'] != null => l.pplExpires(dayText(context, id!['expiry'])),
    _ => detail ? l.pplNoConfirmedExpiry : l.pplOnFile,
  };
}

Widget? _identityBadge(BuildContext context, Json? id) {
  final days = id?['days'];
  return days is int ? licenceBadge(context.l10n, days) : null;
}

String _employmentStatus(AppLocalizations l, Object? status) => switch (status) {
  'active' => l.activeLabel,
  'inactive' => l.pplInactive,
  'ended' => l.pplEnded,
  _ => '',
};

/// The website's employee expiry panel: every employee with passport, visa and Emirates ID,
/// narrowed to those expiring within 30, 60 or 90 days, or already expired.
class _ExpiryPanel extends StatelessWidget {
  const _ExpiryPanel({required this.people, required this.window, required this.onWindow});
  final List<Json> people;
  final int? window;
  final ValueChanged<int?> onWindow;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final employees = people.where((p) => p['employment'] != null).toList();
    bool inWindow(Json p) {
      final days = [for (final k in ['passport', 'visa', 'emiratesId']) (p[k] as Json?)?['days']].whereType<int>();
      final w = window;
      if (w == null) return true;
      if (w < 0) return days.any((d) => d < 0);
      return days.any((d) => d >= 0 && d <= w);
    }

    final rows = employees.where(inWindow).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: AP.s2,
          runSpacing: AP.s2,
          children: [
            for (final (value, label) in [(null, l.pplWindowAll), (30, l.pplWindowDays(30)), (60, l.pplWindowDays(60)), (90, l.pplWindowDays(90)), (-1, l.expired)])
              ChoiceChip(label: Text(label), selected: window == value, onSelected: (_) => onWindow(value)),
          ],
        ),
        const SizedBox(height: AP.s3),
        if (employees.isEmpty)
          ApMessage(title: l.pplNoEmployees, body: l.pplNoEmployeesBody, icon: TI.people)
        else if (rows.isEmpty)
          ApMessage(title: l.pplNoExpiries, body: l.pplNoExpiriesBody, icon: TI.calendar)
        else
          for (final p in rows)
            ApRecord(
              title: '${p['name']}',
              fields: [
                if (p['employment'] case final Json job)
                  (l.pplEmployment, Text(joined([job['jobTitle'], _employmentStatus(l, job['status'])]))),
                for (final (label, key) in [(l.pplPassport, 'passport'), (l.pplVisa, 'visa'), (l.pplEid, 'emiratesId')])
                  (
                    label,
                    // Wraps: on a narrow phone the badge goes under the date instead of squeezing it.
                    Wrap(
                      spacing: AP.s2,
                      runSpacing: AP.s1,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(_identityText(context, p[key] as Json?)),
                        ?_identityBadge(context, p[key] as Json?),
                      ],
                    ),
                  ),
              ],
            ),
      ],
    );
  }
}

/// The website's person page: identity with expiries, and the role in the company.
class _PersonDetail extends StatelessWidget {
  const _PersonDetail({required this.detail, required this.canEdit, required this.onEdit});
  final Json detail;
  final bool canEdit;
  final VoidCallback onEdit;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final corporate = detail['kind'] == 'corporate';
    final job = detail['employment'] as Json?;
    final roles = [for (final r in detail['roles'] as List? ?? const []) roleLabel(l, r)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApRecord(
          title: l.pplIdentity,
          fields: [
            if (corporate) (l.pplType, Text(l.pplCorporate)),
            if (!corporate || detail['nationality'] != null) (l.pplNationality, Text('${detail['nationality'] ?? l.notRecorded}')),
            if (!corporate) ...[
              (l.pplDob, Text(detail['dateOfBirth'] == null ? l.notRecorded : dayText(context, detail['dateOfBirth']))),
              (l.pplPassportExpiry, Text(_identityText(context, detail['passport'] as Json?, detail: true))),
              (l.pplVisaExpiry, Text(_identityText(context, detail['visa'] as Json?, detail: true))),
              (l.pplEidExpiry, Text(_identityText(context, detail['emiratesId'] as Json?, detail: true))),
            ],
          ],
        ),
        ApRecord(
          title: l.pplRoleTitle,
          fields: [
            (l.recRoles, Text(roles.isEmpty ? l.pplNoRoles : joined(roles))),
            (l.recOwnership, Text(detail['ownership'] is num ? '${detail['ownership']}%' : l.notRecorded)),
            (l.pplEmployment, Text(job == null ? l.pplNotEmployee : joined([job['jobTitle'], _employmentStatus(l, job['status'])]))),
          ],
        ),
        if (canEdit) ApButton(l.editPerson, icon: TI.pencil, kind: BtnKind.secondary, onPressed: onEdit),
      ],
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
          Text(l.rolesLabel, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AP.t2)),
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
          FormFoot(main: ApButton(l.save, loading: _busy, onPressed: _save)),
        ],
      ),
    );
  }
}
