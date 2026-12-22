import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'forms.dart';
import 'payroll_templates.dart';

TextStyle get _note => TextStyle(color: AP.t2, fontSize: 13);

String _roleName(dynamic l, String? role) => switch (role) {
  'owner' => l.roleOwner,
  'finance_reviewer' => l.roleFinance,
  'payroll_admin' => l.roleAdmin,
  _ => '',
};

/// Employer details, the calculation policy and the payroll team, with the website's own rules.
class PayrollSettingsScreen extends StatelessWidget {
  const PayrollSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CompanyPage(
      title: l.payrollSettings,
      body: (company) => Remote('/payroll/${company.id}/settings', builder: (data, _) => _Settings(companyId: company.id, data: data)),
    );
  }
}

class _Settings extends ConsumerStatefulWidget {
  const _Settings({required this.companyId, required this.data});
  final String companyId;
  final Json data;
  @override
  ConsumerState<_Settings> createState() => _SettingsState();
}

class _SettingsState extends ConsumerState<_Settings> {
  late final Map _saved = (widget.data['settings'] as Map?) ?? const {};
  static const _keys = ['employerWpsId', 'employerRoutingCode', 'bankName', 'divisor', 'dayOtRate', 'nightOtRate', 'deductionCapPct'];
  late final _text = {for (final k in _keys) k: TextEditingController(text: '${_saved[k] ?? ''}')};
  late String _jurisdiction = '${_saved['jurisdiction'] ?? 'mainland'}';
  Map<String, String> _errors = const {};
  String? _error;
  bool _busy = false;
  // The website's "Monthly draft" day, blank when off.
  late final _draftDay = TextEditingController(text: widget.data['autoDraftDay'] == null ? '' : '${widget.data['autoDraftDay']}');
  String? _draftError;
  bool _draftBusy = false;

  bool get _canEdit => widget.data['canEdit'] == true;

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    _draftDay.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final l = context.l10n;
    setState(() {
      _busy = true;
      _error = null;
      _errors = const {};
    });
    var done = false;
    await attempt(context, () async {
      try {
        await ref.read(workspaceProvider).post('/payroll/${widget.companyId}/settings', {
          'jurisdiction': _jurisdiction,
          for (final e in _text.entries) e.key: e.value.text.trim(),
        });
        done = true;
      } on ApiException catch (e) {
        if (e.fields.isEmpty) rethrow;
        if (mounted) setState(() {
          _errors = e.fields;
          _error = e.fields.values.join('\n');
        });
      }
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (!done) return;
    ref.invalidate(remoteProvider);
    toast(context, l.settingsSaved);
  }

  Future<void> _saveDraftDay() async {
    if (_draftBusy) return;
    final l = context.l10n;
    setState(() {
      _draftBusy = true;
      _draftError = null;
    });
    var done = false;
    await attempt(context, () async {
      try {
        await ref.read(workspaceProvider).post('/payroll/${widget.companyId}/settings', {'action': 'draftDay', 'day': _draftDay.text.trim()});
        done = true;
      } on ApiException catch (e) {
        if (e.fields.isEmpty) rethrow;
        if (mounted) setState(() => _draftError = e.fields.values.first);
      }
    });
    if (!mounted) return;
    setState(() => _draftBusy = false);
    if (!done) return;
    ref.invalidate(remoteProvider);
    toast(context, l.settingsSaved);
  }

  Widget _field(String key, String label, {String? help, bool number = false}) => ApTextField(
    controller: _text[key],
    enabled: _canEdit,
    keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : null,
    decoration: InputDecoration(labelText: label, helperText: help, helperMaxLines: 2, errorText: _errors[key], errorMaxLines: 2),
  );

  Future<void> _changeRole(Json person) async {
    final saved = await showApSheet<bool>(
      context,
      title: '${person['email']}',
      builder: (_) => _Role(companyId: widget.companyId, person: person),
    );
    if (saved == true) ref.invalidate(remoteProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final team = rowsOf(widget.data['team']);
    final manage = widget.data['canManage'] == true;
    return ApScroll(
      maxWidth: 640,
      children: [
        ApSectionTitle(l.payrollTeam),
        CardList([
          for (final p in team)
            ApRow(
              title: '${p['email']}'.isEmpty ? '—' : '${p['email']}',
              subtitle: joined([if (p['you'] == true) l.youLabel, if (p['invited'] == true) l.invitedTeammate]),
              icon: TI.customers,
              trailing: p['role'] != null ? ApBadge(_roleName(l, '${p['role']}'), kind: BadgeKind.info) : Text(l.notOnTeam, style: _note),
              onTap: manage && p['you'] != true ? () => _changeRole(p) : null,
            ),
        ]),
        const SizedBox(height: AP.s2),
        Text(l.teamRules, style: _note),
        const SizedBox(height: AP.s3),
        SheetForm(
          children: [
            ApSectionTitle(l.payDraftTitle),
            Text(l.payDraftBody, style: _note),
            ApTextField(
              controller: _draftDay,
              enabled: _canEdit,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.payDraftDay, helperText: l.payDraftOffHelp, errorText: _draftError, errorMaxLines: 2),
            ),
            if (_canEdit) ApButton(l.payDraftSave, kind: BtnKind.secondary, loading: _draftBusy, onPressed: _saveDraftDay),
          ],
        ),
        const SizedBox(height: AP.s3),
        CardList([
          ApRow(
            title: l.payTTitle,
            subtitle: l.payTSub,
            icon: TI.documents,
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PayrollTemplatesScreen())),
          ),
        ]),
        const SizedBox(height: AP.s3),
        SheetForm(
          children: [
            ApSectionTitle(l.companyPayrollDetails),
            PickField<String>(
              label: l.jurisdictionLabel,
              value: _jurisdiction,
              options: {'mainland': l.mainland, 'freezone_federal': l.freeZoneFederal, 'difc': l.difcNo, 'adgm': l.adgmNo},
              onChanged: (v) => setState(() => _jurisdiction = _canEdit ? v : _jurisdiction),
            ),
            _field('bankName', l.salaryBank),
            _field('employerWpsId', l.employerWpsId, number: true),
            _field('employerRoutingCode', l.employerRouting, number: true),
            ApSectionTitle(l.calculationPolicy),
            Text(l.policyNote, style: _note),
            _field('divisor', l.dayPayDays, number: true, help: l.dayPayHelp),
            _field('deductionCapPct', l.deductionWarning, number: true, help: l.deductionWarningHelp),
            _field('dayOtRate', l.dayOtRate, number: true),
            _field('nightOtRate', l.nightOtRate, number: true),
            if (_error != null) FormError(_error!),
            if (_canEdit) ApButton(l.save, loading: _busy, onPressed: _save) else Text(l.onlyOwnerAdminSettings, style: _note),
          ],
        ),
      ],
    );
  }
}

/// Set one person's payroll role, or take them off the team.
class _Role extends ConsumerStatefulWidget {
  const _Role({required this.companyId, required this.person});
  final String companyId;
  final Json person;
  @override
  ConsumerState<_Role> createState() => _RoleState();
}

class _RoleState extends ConsumerState<_Role> {
  late final List<String> _allowed = [for (final r in widget.person['assignable'] as List? ?? const []) '$r'];
  late String _role = widget.person['role'] != null && _allowed.contains(widget.person['role']) ? '${widget.person['role']}' : (_allowed.firstOrNull ?? 'remove');
  bool _busy = false;

  Future<void> _save() async {
    setState(() => _busy = true);
    final done = await attempt(context, () => ref.read(workspaceProvider).post('/payroll/${widget.companyId}/settings', {'action': 'team', 'userId': widget.person['userId'], 'role': _role}));
    if (!mounted) return;
    if (done) {
      toast(context, context.l10n.teamSaved);
      return Navigator.of(context).pop(true);
    }
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SheetForm(
      children: [
        PickField<String>(
          label: l.payrollRole,
          value: _role,
          options: {for (final r in _allowed) r: _roleName(l, r), 'remove': l.removeFromTeam},
          onChanged: (v) => setState(() => _role = v),
        ),
      ],
      foot: FormFoot(main: ApButton(l.save, loading: _busy, onPressed: _save)),
    );
  }
}
