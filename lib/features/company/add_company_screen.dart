import 'package:flutter/material.dart';
import '../../design/chrome.dart';
import '../../design/adaptive/date_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/api_client.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import 'companies.dart';
import 'company_widgets.dart';
import 'intake.dart';
import '../legal/ai_consent.dart';
import '../../core/legal_signal.dart';
import '../../design/icons.dart';

/// Scan the licence (or type it in), check what was read, confirm.
/// Nothing becomes a company until Confirm.
class AddCompanyScreen extends ConsumerStatefulWidget {
  const AddCompanyScreen({super.key});
  @override
  ConsumerState<AddCompanyScreen> createState() => _AddCompanyState();
}

class _AddCompanyState extends ConsumerState<AddCompanyScreen> {
  final _fields = {for (final k in companyFields) k: TextEditingController()};
  final _rejected = <String>{};
  CompanyDraft? _draft;
  String? _companyId;
  bool _busy = false;
  String? _error;
  Map<String, String> _fieldErrors = const {};

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _review(CompanyDraft draft) {
    for (final entry in _fields.entries) {
      entry.value.text = draft.values[entry.key] ?? '';
    }
    setState(() {
      _draft = draft;
      _companyId = draft.companyId;
      _rejected.clear();
      _error = null;
    });
  }

  String _explain(AppLocalizations l, Object e) {
    if (e is! ApiException) return l.errGeneric;
    return switch (e.code) {
      'unreadable' => l.scanUnreadable,
      'not_a_licence' || 'no_name' => l.scanNotLicence,
      'unsupported' => l.scanUnsupported,
      'too_large' => l.scanTooLarge,
      'unavailable' => l.scanUnavailable,
      _ => describeError(l, e).$2,
    };
  }

  Future<void> _scan(Future<PickedDocument?> Function() pick) async {
    final l = context.l10n;
    setState(() => _error = null);
    if (!await aiAllowed(context, ref) || !mounted) return;
    try {
      final document = await pick();
      if (document == null || !mounted) return;
      if (document.bytes.length > scanMaxBytes) {
        setState(() => _error = l.scanTooLarge);
        return;
      }
      setState(() => _busy = true);
      final intake = ref.read(companyIntakeProvider);
      var draft = await intake.scan(document);
      if (draft.agreementRequired && mounted) {
        // Nothing is stored before the owner accepts: ask, then send the same file again.
        await context.push('/agreements');
        if (!mounted) return;
        try {
          draft = await intake.scan(document, companyId: draft.companyId);
        } catch (_) {
          // Keep what was read (it says the file was not saved): a second scan would make a second draft.
        }
      }
      if (mounted) _review(draft);
    } catch (e) {
      if (mounted) setState(() => _error = _explain(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirm() async {
    if (_busy) return;
    final l = context.l10n;
    final values = {for (final e in _fields.entries) e.key: e.value.text.trim()};
    if (values['legalName']!.isEmpty) {
      setState(() => _fieldErrors = {'legalName': l.errCompanyName});
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _fieldErrors = const {};
    });
    try {
      final intake = ref.read(companyIntakeProvider);
      // Remembered, so trying again does not make a second draft.
      final id = _companyId ??= await intake.create(values);
      await intake.confirm(id, values, _rejected.toList());
      ref.invalidate(companiesProvider);
      await ref.read(companiesProvider.future).then<void>((_) {}, onError: (_) {});
      if (!mounted) return;
      ref.read(selectedCompanyIdProvider.notifier).select(id);
      context.go('/company');
      // A new company has its own agreement: ask now, not at the next app start.
      legalRequired.value++;
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _fieldErrors = e is ApiException ? e.fields : const {};
        _error = _explain(l, e);
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    ref.watch(currentCompanyProvider); // keeps the chosen company while this is open
    return ApPage(
      title: l.addCompany,
      child: ApScroll(maxWidth: 640, children: _draft == null ? _choose(l) : _form(l, _draft!)),
    );
  }

  Widget _errorText() => Padding(
        padding: const EdgeInsets.only(top: AP.s3),
        child: Semantics(liveRegion: true, child: Text(_error!, style: const TextStyle(color: AP.neg, height: 1.5))),
      );

  List<Widget> _choose(AppLocalizations l) {
    final picker = ref.watch(licencePickerProvider);
    if (_busy) {
      return [
        Text(l.scanReading, textAlign: TextAlign.center, style: const TextStyle(color: AP.t2, height: 1.5)),
        const SizedBox(height: AP.s3),
        const ApLoading(),
      ];
    }
    return [
      ApHero(script: l.handTwoMinutes, title: l.addCompany, sub: l.addCompanyBody),
      const SizedBox(height: AP.s4),
      ApCard(
        child: Column(children: [
          if (picker.hasCamera) ...[
            ApRow(title: l.scanCamera, subtitle: l.scanCameraBody, icon: TI.camera, amber: true, onTap: () => _scan(picker.camera)),
            const Divider(height: 1, color: AP.line2),
          ],
          ApRow(title: l.scanFile, subtitle: l.scanFileBody, icon: TI.upload, onTap: () => _scan(picker.file)),
          const Divider(height: 1, color: AP.line2),
          ApRow(title: l.typeItIn, subtitle: l.typeItInBody, icon: TI.pencil, onTap: () => _review(const CompanyDraft())),
        ]),
      ),
      if (_error != null) _errorText(),
      const SizedBox(height: AP.s3),
      // The reading uses an outside AI service, so say so before a file is chosen.
      Text(l.scanPrivacy, style: const TextStyle(color: AP.t3, fontSize: 12, height: 1.5)),
    ];
  }

  List<Widget> _form(AppLocalizations l, CompanyDraft draft) {
    final labels = {
      'legalName': l.fieldLegalName,
      'jurisdiction': l.fieldPlace,
      'legalForm': l.fieldLegalForm,
      'licenceNumber': l.fieldLicenceNumber,
      'registrationNumber': l.fieldRegistrationNumber,
      'incorporationDate': l.fieldIssueDate,
      'licenceExpiry': l.fieldExpiry,
    };
    return [
      Text(draft.activities.isEmpty && draft.values.isEmpty ? l.typeItInBody : l.checkDetails,
          style: const TextStyle(color: AP.t2, height: 1.5)),
      if (!draft.stored) Text(l.scanNotStored, style: const TextStyle(color: AP.warn, height: 1.5)),
      for (final key in companyFields) ...[
        const SizedBox(height: AP.s3),
        if (key == 'incorporationDate' || key == 'licenceExpiry')
          _DateField(label: labels[key]!, controller: _fields[key]!, error: _fieldErrors[key])
        else
          ApField(key: ValueKey(key), label: labels[key]!, controller: _fields[key]!, error: _fieldErrors[key]),
      ],
      if (draft.activities.isNotEmpty) ...[
        ApSectionTitle(l.activities),
        ApCard(
          child: Column(children: [
            for (final (id, name) in draft.activities)
              CheckboxListTile(
                title: Text(name, style: const TextStyle(fontSize: 14)),
                value: !_rejected.contains(id),
                onChanged: (on) => setState(() => on == true ? _rejected.remove(id) : _rejected.add(id)),
              ),
          ]),
        ),
      ],
      if (_error != null) _errorText(),
      const SizedBox(height: AP.s5),
      ApButton(l.confirmAdd, icon: TI.check, loading: _busy, onPressed: _confirm),
      const SizedBox(height: AP.s2),
      ApButton(l.startAgain, icon: TI.refresh, kind: BtnKind.ghost, onPressed: _busy ? null : () => setState(() => _draft = null)),
    ];
  }
}

/// Picks a day; the server gets YYYY-MM-DD.
class _DateField extends StatelessWidget {
  const _DateField({required this.label, required this.controller, this.error});
  final String label;
  final TextEditingController controller;
  final String? error;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: controller,
        builder: (context, value, _) {
          final day = DateTime.tryParse(value.text);
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(label, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AP.t2)),
            const SizedBox(height: 6),
            InkWell(
              borderRadius: BorderRadius.circular(AP.rLg),
              onTap: () async {
                final picked = await showApDatePicker(
                    context: context, initialDate: day ?? DateTime.now(), firstDate: DateTime(1970), lastDate: DateTime(2100));
                if (picked != null) controller.text = picked.toIso8601String().substring(0, 10);
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  errorText: error,
                  suffixIcon: value.text.isEmpty
                      ? const Icon(TI.calendar, size: 18)
                      : IconButton(tooltip: context.l10n.clear, icon: const Icon(TI.close, size: 18), onPressed: controller.clear),
                ),
                child: Text(day == null ? (value.text.isEmpty ? context.l10n.notRecorded : value.text) : formatDay(context, day)),
              ),
            ),
          ]);
        },
      );
}
