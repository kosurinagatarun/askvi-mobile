import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import '../../design/adaptive/page.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'forms.dart';
import 'invoice_screens.dart' show TotalsCard;
import 'money.dart';

TextStyle get _note => TextStyle(color: AP.t2, fontSize: 13);

/// Adding an employee, or changing one. [id] is null for a new person.
class EmployeeFormScreen extends StatelessWidget {
  const EmployeeFormScreen({super.key, this.id});
  final String? id;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CompanyPage(
      title: id == null ? l.addEmployee : l.payEmployeeTitle,
      body: (company) => id == null
          ? _EmployeeForm(companyId: company.id, data: const {})
          : Remote(
              '/payroll/${company.id}/employees/$id',
              // A finance reviewer sees the person as the website's Employees list shows them, without the form.
              builder: (data, _) => data['canEdit'] == false
                  ? _EmployeeView((data['view'] as Map?)?.cast<String, dynamic>() ?? const {})
                  : _EmployeeForm(companyId: company.id, id: id, data: data),
            ),
    );
  }
}

/// One employee, read only: name, number, nationality, job, how they are paid (masked), gross monthly and status.
class _EmployeeView extends StatelessWidget {
  const _EmployeeView(this.e);
  final Json e;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final status = switch (e['status']) {
      'active' => ApBadge(l.activeLabel, kind: BadgeKind.pos),
      'on_notice' => ApBadge(l.onNotice, kind: BadgeKind.warn),
      _ => ApBadge(l.inactive),
    };
    return ApScroll(
      maxWidth: 640,
      children: [
        ApRecord(
          title: '${e['name'] ?? ''}',
          badge: status,
          fields: [
            (l.recNumber, Text('${e['number'] ?? ''}')),
            if ('${e['nationality'] ?? ''}'.isNotEmpty) (l.nationality, Text('${e['nationality']}')),
            (l.jobTitle, Text('${e['jobTitle'] ?? ''}')),
            (l.joinedOn, Text(dayText(context, e['joined']))),
            (l.payPaidBy, Text(joined([e['paidBy'], e['account']]))),
            (l.payGrossMonthly, Money(e['gross'] ?? 0, bold: true)),
            if (e['blocked'] != null) (l.statusLabel, Text('${e['blocked']}', style: TextStyle(color: AP.warn))),
          ],
        ),
        Text(l.payViewOnly, style: _note),
      ],
    );
  }
}

class _EmployeeForm extends ConsumerStatefulWidget {
  const _EmployeeForm({required this.companyId, required this.data, this.id});
  final String companyId;
  final String? id;
  final Json data;
  @override
  ConsumerState<_EmployeeForm> createState() => _EmployeeFormState();
}

class _EmployeeFormState extends ConsumerState<_EmployeeForm> {
  late final Map<String, dynamic> _saved = ((widget.data['employee'] as Map?) ?? const {}).cast<String, dynamic>();

  static const _typed = {
    'fullName': '', 'employeeNo': '', 'jobTitle': '', 'department': '', 'nationality': '', 'hoursPerDay': '8', 'leaveBalanceDays': '0',
    'basic': '', 'housing': '0', 'transport': '0', 'other': '0', 'wpsPersonId': '', 'iban': '', 'agentRoutingCode': '',
  };
  late final _text = {for (final e in _typed.entries) e.key: TextEditingController(text: '${_saved[e.key] ?? e.value}')};

  late final Map<String, String> _picked = {
    'status': '${_saved['status'] ?? 'active'}',
    'contractType': '${_saved['contractType'] ?? 'full_time'}',
    'jurisdiction': '${_saved['jurisdiction'] ?? 'mainland'}',
    'payMethod': '${_saved['payMethod'] ?? 'wps_bank'}',
  };
  late final Map<String, bool> _flags = {
    'overtimeEligible': _saved['overtimeEligible'] as bool? ?? true,
    'gratuityEligible': _saved['gratuityEligible'] as bool? ?? true,
    'pensionApplicable': _saved['pensionApplicable'] as bool? ?? false,
    'altEosScheme': _saved['altEosScheme'] as bool? ?? false,
  };
  late DateTime? _joined = DateTime.tryParse('${_saved['joiningDate']}');
  late DateTime _salaryFrom = DateTime.tryParse('${_saved['salaryEffectiveFrom']}') ?? DateTime.now();
  Map<String, String> _errors = const {};
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final field in _text.values) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final l = context.l10n;
    if (_joined == null) return setState(() => _error = l.enterJoiningDate);
    final body = <String, dynamic>{
      for (final e in _text.entries) e.key: e.value.text.trim(),
      // Amounts may be typed with commas or Arabic digits.
      for (final key in ['basic', 'housing', 'transport', 'other']) key: cleanPrice(_text[key]!.text) ?? _text[key]!.text.trim(),
      ..._picked,
      ..._flags,
      'joiningDate': isoDay(_joined!),
      'salaryEffectiveFrom': isoDay(_salaryFrom),
    };
    setState(() {
      _busy = true;
      _error = null;
      _errors = const {};
    });
    var done = false;
    await attempt(context, () async {
      final workspace = ref.read(workspaceProvider);
      final base = '/payroll/${widget.companyId}/employees';
      try {
        widget.id == null ? await workspace.post(base, body) : await workspace.put('$base/${widget.id}', body);
        done = true;
      } on ApiException catch (e) {
        if (e.fields.isEmpty) rethrow;
        // The server says which fields to look at, and why.
        if (mounted) {
          setState(() {
            _errors = e.fields;
            _error = e.fields.values.join('\n');
          });
        }
      }
    });
    if (!mounted) return;
    if (!done) return setState(() => _busy = false);
    ref.invalidate(remoteProvider);
    toast(context, l.employeeSaved);
    context.go('/books/payroll/employees');
  }

  Widget _field(String key, String label, {bool number = false, String? help}) => ApTextField(
    controller: _text[key],
    keyboardType: number ? const TextInputType.numberWithOptions(decimal: true) : null,
    decoration: InputDecoration(labelText: label, helperText: help, helperMaxLines: 2, errorText: _errors[key], errorMaxLines: 2),
  );

  Widget _pick(String key, String label, Map<String, String> options) =>
      PickField<String>(label: label, value: _picked[key], options: options, onChanged: (v) => setState(() => _picked[key] = v));

  Widget _flag(String key, String label) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    value: _flags[key]!,
    onChanged: (v) => setState(() => _flags[key] = v),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final wps = _picked['payMethod'] != 'non_wps';
    final card = _picked['payMethod'] == 'salary_card';
    final iban = '${widget.data['ibanMasked'] ?? ''}';
    return FormFrame(
      foot: FormFoot(
        error: _error,
        main: ApButton(l.save, loading: _busy, onPressed: _save),
        onCancel: () => context.go('/books/payroll/employees'),
      ),
      children: [
        OutlineCard(
          padding: const EdgeInsets.all(14),
          child: SheetForm(
          children: [
            _field('fullName', l.fullName),
            _field('employeeNo', l.employeeNumber, help: 'AV-0001'),
            _field('jobTitle', l.jobTitle),
            _field('department', l.department),
            _field('nationality', l.nationality),
            DateField(label: _joined == null ? l.enterJoiningDate : l.joinedOn, value: _joined ?? DateTime.now(), onChanged: (d) => setState(() => _joined = d)),
            _pick('status', l.statusLabel, {'active': l.activeLabel, 'on_notice': l.onNotice, 'inactive': l.inactive}),
            _pick('jurisdiction', l.jurisdictionLabel, {'mainland': l.mainland, 'freezone_federal': l.freeZoneFederal, 'difc': l.difcNo, 'adgm': l.adgmNo}),
            _pick('contractType', l.contractType, {'full_time': l.fullTime, 'part_time': l.partTimeNo, 'temporary': l.temporaryNo}),
            _field('hoursPerDay', l.hoursPerDay, number: true),
            _field('leaveBalanceDays', l.leaveBalance, number: true),
            _flag('overtimeEligible', l.overtimeEligible),
            _flag('gratuityEligible', l.gratuityEligible),
            _flag('pensionApplicable', l.pensionApplies),
            _flag('altEosScheme', l.altScheme),
            ApSectionTitle(l.monthlySalary),
            _field('basic', '${l.basicPay} (AED)', number: true),
            _field('housing', '${l.housingPay} (AED)', number: true),
            _field('transport', '${l.transportPay} (AED)', number: true),
            _field('other', '${l.otherPay} (AED)', number: true),
            DateField(label: l.salaryStarts, value: _salaryFrom, onChanged: (d) => setState(() => _salaryFrom = d)),
            if (widget.id != null) Text(l.salaryDateHint, style: _note),
            ApSectionTitle(l.howPaid),
            _pick('payMethod', l.payMethod, {'wps_bank': l.payWpsBank, 'wps_exchange': l.payWpsExchange, 'salary_card': l.paySalaryCard, 'non_wps': l.payOutside}),
            if (wps) ...[
              _field('wpsPersonId', l.wpsPersonId, number: true, help: widget.data['hasPersonId'] == true ? l.storedReplace : null),
              _field('iban', card ? l.cardNumber : l.ibanLabel, help: iban.isEmpty ? null : '$iban · ${l.storedReplace}'),
              _field('agentRoutingCode', l.routingCode, number: true),
            ],
          ],
        ),
        ),
      ],
    );
  }
}

/// Overtime, bonus, unpaid leave, extra payments and deductions of one person for one month.
Future<void> showRunInputSheet(BuildContext context, WidgetRef ref, {required String companyId, required String runId, required String employeeId, String? month, Object? net}) async {
  Json? person;
  await attempt(context, () async {
    final data = await ref.read(workspaceProvider).get('/payroll/$companyId/runs/$runId/inputs');
    person = rowsOf(data['employees']).where((e) => e['id'] == employeeId).firstOrNull;
  });
  if (!context.mounted) return;
  // Someone who cannot be in this month has nothing to enter.
  if (person == null) return toast(context, context.l10n.cannotBeIncluded);
  final saved = await showApForm<bool>(
    context,
    title: '${person!['name']}',
    builder: (_) => _RunInput(companyId: companyId, runId: runId, person: person!, month: month, net: net),
  );
  if (saved == true) ref.invalidate(remoteProvider);
}

class _Extra {
  _Extra([Map<String, dynamic>? saved])
    : description = TextEditingController(text: '${saved?['description'] ?? ''}'),
      amount = TextEditingController(text: '${saved?['amount'] ?? ''}');
  final TextEditingController description;
  final TextEditingController amount;
}

class _Deduction {
  _Deduction([Map<String, dynamic>? saved])
    : category = '${saved?['category'] ?? 'advance'}',
      amount = TextEditingController(text: '${saved?['amount'] ?? ''}'),
      reference = TextEditingController(text: '${saved?['authorisationRef'] ?? ''}'),
      authorised = saved?['authorised'] == true;
  String category;
  final TextEditingController amount;
  final TextEditingController reference;
  bool authorised;
}

class _RunInput extends ConsumerStatefulWidget {
  const _RunInput({required this.companyId, required this.runId, required this.person, this.month, this.net});
  final String? month;
  final Object? net;
  final String companyId;
  final String runId;
  final Json person;
  @override
  ConsumerState<_RunInput> createState() => _RunInputState();
}

class _RunInputState extends ConsumerState<_RunInput> {
  late final Map<String, dynamic> _saved = ((widget.person['input'] as Map?) ?? const {}).cast<String, dynamic>();
  late bool _include = _saved['include'] != false;
  late final _day = TextEditingController(text: '${_saved['dayOtHours'] ?? 0}');
  late final _night = TextEditingController(text: '${_saved['nightOtHours'] ?? 0}');
  late final _leave = TextEditingController(text: '${_saved['unpaidLeaveDays'] ?? 0}');
  late final _bonus = TextEditingController(text: '${_saved['bonus'] ?? '0.00'}');
  // The pay figures for this month: what the record says, or what was changed for this month only.
  late final Map? _record = widget.person['salary'] as Map?;
  late final Map? _changed = _saved['salaryOverride'] as Map?;
  late final _basic = TextEditingController(text: '${_changed?['basic'] ?? _record?['basic'] ?? ''}');
  late final _housing = TextEditingController(text: '${_changed?['housing'] ?? _record?['housing'] ?? ''}');
  late final _transport = TextEditingController(text: '${_changed?['transport'] ?? _record?['transport'] ?? ''}');
  late final _extras = [for (final x in rowsOf(_saved['extras'])) _Extra(x)];
  late final _deductions = [for (final d in rowsOf(_saved['deductions'])) _Deduction(d)];
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    for (final field in [
      _day,
      _night,
      _leave,
      _bonus,
      _basic,
      _housing,
      _transport,
      for (final x in _extras) ...[x.description, x.amount],
      for (final d in _deductions) ...[d.amount, d.reference],
    ]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final l = context.l10n;
    // Blank means none.
    String? plain(TextEditingController c) => c.text.trim().isEmpty ? '0' : cleanPrice(c.text);
    final numbers = [plain(_day), plain(_night), plain(_leave), plain(_bonus)];
    if (numbers.contains(null)) return setState(() => _error = l.numbersOnly);
    // A figure left as the record has it is not a change; only different ones are sent.
    String? pay(TextEditingController c, String key) {
      final typed = c.text.trim().isEmpty ? '' : cleanPrice(c.text);
      return typed;
    }

    final basic = pay(_basic, 'basic'), housing = pay(_housing, 'housing'), transport = pay(_transport, 'transport');
    if (basic == null || housing == null || transport == null) return setState(() => _error = l.numbersOnly);
    bool same(String typed, String key) {
      final recorded = _record?[key];
      return recorded != null && typed.isNotEmpty && num.parse(typed) == num.parse('$recorded');
    }

    String keep(String typed, String key) => typed.isEmpty || same(typed, key) ? '' : typed;
    final body = <String, dynamic>{
      'employeeId': widget.person['id'],
      'include': _include,
      'dayOtHours': num.parse(numbers[0]!),
      'nightOtHours': num.parse(numbers[1]!),
      'unpaidLeaveDays': num.parse(numbers[2]!),
      'bonus': numbers[3],
      if (_record != null) 'salaryOverride': {'basic': keep(basic, 'basic'), 'housing': keep(housing, 'housing'), 'transport': keep(transport, 'transport')},
      'extras': [
        for (final (i, x) in _extras.indexed) {'id': 'x$i', 'description': x.description.text.trim(), 'amount': cleanPrice(x.amount.text) ?? ''},
      ],
      'deductions': [
        for (final (i, d) in _deductions.indexed)
          {'id': 'd$i', 'category': d.category, 'amount': cleanPrice(d.amount.text) ?? '', 'authorisationRef': d.reference.text.trim(), 'authorised': d.authorised},
      ],
    };
    setState(() {
      _busy = true;
      _error = null;
    });
    final done = await attempt(context, () => ref.read(workspaceProvider).post('/payroll/${widget.companyId}/runs/${widget.runId}/inputs', body));
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  Widget _number(TextEditingController c, String label) => ApTextField(
    controller: c,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label),
  );

  Widget _remove(VoidCallback remove) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: TextButton.icon(icon: const Icon(TI.trash, size: 18), label: Text(context.l10n.delete), onPressed: () => setState(remove)),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SheetForm(
      children: [
        if (widget.month != null) Text(widget.month!, style: TextStyle(color: AP.t2, fontSize: 14)),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: Text(l.includeInRun), value: _include, onChanged: (v) => setState(() => _include = v)),
        if (widget.person['overtimeEligible'] == true) ...[
          _number(_day, l.dayOvertime),
          _number(_night, l.nightOvertime),
        ],
        if (_record != null) ...[
          _number(_basic, '${l.basicPay} (AED)'),
          _number(_housing, '${l.housingPay} (AED)'),
          _number(_transport, '${l.transportPay} (AED)'),
          Text(l.payThisMonthOnly, style: TextStyle(color: AP.t2, fontSize: 13)),
        ],
        _number(_leave, l.unpaidDays),
        _number(_bonus, '${l.bonusLabel} (AED)'),
        ApSectionTitle(l.extraPayments),
        for (final x in _extras) ...[
          ApTextField(controller: x.description, decoration: InputDecoration(labelText: l.lineDescription)),
          _number(x.amount, '${l.amountLabel} (AED)'),
          _remove(() => _extras.remove(x)),
        ],
        ApButton(l.addExtra, kind: BtnKind.ghost, icon: TI.plus, onPressed: () => setState(() => _extras.add(_Extra()))),
        ApSectionTitle(l.deductionsLabel),
        for (final d in _deductions) ...[
          PickField<String>(
            label: l.categoryLabel,
            value: d.category,
            options: {'advance': l.deductAdvance, 'loan': l.deductLoan, 'court_order': l.deductCourt, 'other_authorised': l.deductOther},
            onChanged: (v) => setState(() => d.category = v),
          ),
          _number(d.amount, '${l.amountLabel} (AED)'),
          ApTextField(controller: d.reference, decoration: InputDecoration(labelText: l.authorisationRef)),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(l.authorisationOnFile),
            value: d.authorised,
            onChanged: (v) => setState(() => d.authorised = v ?? false),
          ),
          _remove(() => _deductions.remove(d)),
        ],
        ApButton(l.addDeduction, kind: BtnKind.ghost, icon: TI.plus, onPressed: () => setState(() => _deductions.add(_Deduction()))),
        if (widget.net != null) TotalsCard([(l.netPay, widget.net)]),
      ],
      foot: FormFoot(main: ApButton(l.save, loading: _busy, onPressed: _save), error: _error),
    );
  }
}
