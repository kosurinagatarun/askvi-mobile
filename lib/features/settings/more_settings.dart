import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/env.dart';
import '../../core/token_store.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/chrome.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_repository.dart';
import '../books/forms.dart' show confirmFirst;
import '../books/imports_screen.dart';
import '../books/money.dart' show sharedBooks;
import '../books/open_period.dart';
import '../company/company_widgets.dart';
import '../company/intake.dart' show PickedDocument;
import '../workspace/compliance_screen.dart' show ReminderActions;
import '../workspace/labels.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'logo_picker.dart';

/// One GET inside a scrolling page: loading rows, a retry row, or [builder].
class _Part extends ConsumerWidget {
  const _Part(this.path, this.builder);
  final String path;
  final Widget Function(Json data) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(remoteProvider(path));
    final data = value.value;
    if (data != null) return builder(data);
    if (value.hasError && !value.isLoading) {
      return ApCard(
        child: ApRow(
          title: describeError(context.l10n, value.error!).$1,
          subtitle: context.l10n.retry,
          icon: TI.refresh,
          onTap: () => ref.invalidate(remoteProvider(path)),
        ),
      );
    }
    return const ApLoading();
  }
}

/// A label and a value on one line, as in the company details card.
Widget _fact(String label, String value, {Widget? trailing}) => Padding(
  padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: AP.s3),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(flex: 2, child: Text(label, style: const TextStyle(fontSize: 12.5, color: AP.t2))),
      const SizedBox(width: AP.s3),
      Expanded(flex: 3, child: trailing ?? Text(value, style: const TextStyle(fontSize: 14, color: AP.t1))),
    ],
  ),
);

Widget _note(String text) => Padding(
  padding: const EdgeInsets.fromLTRB(AP.s1, AP.s2, AP.s1, 0),
  child: Text(text, style: const TextStyle(fontSize: 12.5, color: AP.t2)),
);

// ───────────────────────────── Reminders ─────────────────────────────

/// The website's Reminders page: open dates (with "I have already renewed"), which kinds
/// to email me, and which team members also get each company's reminders.
class RemindersSettingsScreen extends ConsumerStatefulWidget {
  const RemindersSettingsScreen({super.key});
  @override
  ConsumerState<RemindersSettingsScreen> createState() => _RemindersState();
}

class _RemindersState extends ConsumerState<RemindersSettingsScreen> {
  final _kinds = <String, bool>{};
  final _teams = <String, Set<String>>{};
  String? _saving;

  Future<void> _save(String what, String path, Json body) async {
    setState(() => _saving = what);
    final done = await attempt(context, () => ref.read(workspaceProvider).post(path, body));
    if (!mounted) return;
    setState(() => _saving = null);
    if (done) {
      toast(context, context.l10n.saved);
      ref.invalidate(remoteProvider('/reminders'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ApPage(
      title: l.navReminders,
      child: Remote(
        '/reminders',
        builder: (data, refresh) {
          if (data['follows'] != true) return ApMessage(title: l.remNoneTitle, body: l.remNoneBody, icon: TI.bell);
          final items = rowsOf(data['items']);
          final kinds = rowsOf(data['kinds']);
          final teams = rowsOf(data['teams']);
          return ApScroll(
            maxWidth: 860,
            onRefresh: refresh,
            children: [
              ApHero(title: l.remTitle, sub: l.remSub),
              ApSectionTitle(l.remOpenDates),
              if (items.isEmpty)
                ApCard(child: ApRow(title: l.remNoDates, icon: TI.calendar))
              else
                CardList([
                  for (final item in items)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ApRow(
                          title: '${item['companyName']}: ${deadlineLabel(l, item['kind'], item['title'])}',
                          subtitle: joined([item['person'], dayText(context, item['dueDate'])]),
                          icon: TI.calendarEvent,
                          amber: item['days'] is int && (item['days'] as int) <= 45,
                          trailing: item['days'] is int ? licenceBadge(l, item['days'] as int) : null,
                        ),
                        ReminderActions(item, showHelp: true),
                      ],
                    ),
                ]),
              ApSectionTitle(l.remEmailKinds),
              ApCard(
                child: Column(
                  children: [
                    for (final k in kinds)
                      SwitchListTile(
                        title: Text(deadlineLabel(l, k['kind'], k['label']), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        value: _kinds['${k['kind']}'] ?? k['email'] != false,
                        onChanged: (v) => setState(() => _kinds['${k['kind']}'] = v),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AP.s3),
              ApButton(
                l.remSaveChoices,
                loading: _saving == 'kinds',
                onPressed: () => _save('kinds', '/reminders/kinds', {
                  'kinds': [for (final k in kinds) if (_kinds['${k['kind']}'] ?? k['email'] != false) k['kind']],
                }),
              ),
              _note(l.remKindsNote),
              for (final team in teams) ...[
                ApSectionTitle(l.remTeamTitle('${team['companyName']}')),
                Builder(builder: (context) {
                  final id = '${team['companyId']}';
                  final members = rowsOf(team['members']);
                  final chosen = _teams[id] ?? {for (final m in members) if (m['chosen'] == true) '${m['userId']}'};
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ApCard(
                        child: Column(
                          children: [
                            for (final m in members)
                              CheckboxListTile(
                                secondary: const Icon(TI.people, size: 18, color: AP.mid2),
                                title: Text('${m['email']}', style: const TextStyle(fontSize: 14.5)),
                                value: chosen.contains('${m['userId']}'),
                                onChanged: (v) => setState(() {
                                  final next = {...chosen};
                                  v == true ? next.add('${m['userId']}') : next.remove('${m['userId']}');
                                  _teams[id] = next;
                                }),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AP.s3),
                      ApButton(l.remSavePeople, kind: BtnKind.secondary, loading: _saving == id, onPressed: () => _save(id, '/reminders/team/$id', {'members': chosen.toList()})),
                      _note(l.remTeamNote),
                    ],
                  );
                }),
              ],
            ],
          );
        },
      ),
    );
  }
}

// ───────────────────────────── Books settings ─────────────────────────────

const _terms = ['Due on receipt', 'Net 7 days', 'Net 14 days', 'Net 30 days'];
const _emirates = ['Abu Dhabi', 'Dubai', 'Sharjah', 'Ajman', 'Umm Al Quwain', 'Ras Al Khaimah', 'Fujairah'];
const _templates = ['classic', 'editorial', 'minimal', 'bold', 'luxe', 'modern', 'compact', 'services'];
const _accents = ['#2563EB', '#2458AD', '#047D76', '#27805D', '#77917B', '#242936', '#742F46', '#6545A5', '#A45C43', '#A57620', '#B68E4A', '#64748B'];

String _termLabel(AppLocalizations l, String term) => switch (term) {
  'Due on receipt' => l.bsetTermReceipt,
  'Net 7 days' => l.bsetTermNet(7),
  'Net 14 days' => l.bsetTermNet(14),
  'Net 30 days' => l.bsetTermNet(30),
  _ => term,
};

String _emirateLabel(AppLocalizations l, String e) => switch (e) {
  'Abu Dhabi' => l.bsetAbuDhabi,
  'Dubai' => l.bsetDubai,
  'Sharjah' => l.bsetSharjah,
  'Ajman' => l.bsetAjman,
  'Umm Al Quwain' => l.bsetUaq,
  'Ras Al Khaimah' => l.bsetRak,
  'Fujairah' => l.bsetFujairah,
  _ => e,
};

Color _hex(String hex) => Color(int.tryParse('FF${hex.replaceFirst('#', '')}', radix: 16) ?? 0xFF2563EB);

/// The website's Books settings (company, tax, invoices) for the chosen company, through the
/// same accounting API the website uses. Who may change what is decided there.
class BooksSettingsScreen extends StatelessWidget {
  const BooksSettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => CompanyPage(
    title: context.l10n.navBooksSettings,
    body: (company) => ApScroll(
      maxWidth: 860,
      children: [
        _Part(sharedBooks(company.id, 'settings'), (data) => _CompanySettings(companyId: company.id, data: data)),
        _Part(sharedBooks(company.id, 'invoice-number'), (data) => _Numbering(data)),
        _Part(sharedBooks(company.id, 'invoice-design'), (data) => _Design(companyId: company.id, data: data)),
        _Part(sharedBooks(company.id, 'invoice-fields'), (data) => _Fields(companyId: company.id, data: data)),
        // The period money is posted into; with none, the books are opened here, as on the website.
        AccountingPeriodPanel(companyId: company.id),
        // Bring in history from QuickBooks or a spreadsheet (the website's Settings › Import).
        ApSectionTitle(context.l10n.bsetImportTitle),
        CardList([
          ApRow(
            title: context.l10n.bsetImportData,
            subtitle: context.l10n.bsetImportBody,
            icon: TI.upload,
            trailing: const Icon(TI.chevronForward, size: 18, color: AP.t3),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ImportsScreen())),
          ),
        ]),
      ],
    ),
  );
}

class _CompanySettings extends ConsumerStatefulWidget {
  const _CompanySettings({required this.companyId, required this.data});
  final String companyId;
  final Json data;
  @override
  ConsumerState<_CompanySettings> createState() => _CompanySettingsState();
}

class _CompanySettingsState extends ConsumerState<_CompanySettings> {
  Json get _s => widget.data['settings'] as Json? ?? const {};
  late final _address = TextEditingController(text: '${_s['addressLine'] ?? ''}');
  late final _phone = TextEditingController(text: '${_s['phone'] ?? ''}');
  late final _email = TextEditingController(text: '${_s['email'] ?? ''}');
  late final _notes = TextEditingController(text: '${_s['defaultNotes'] ?? ''}');
  late String _term = _terms.contains(_s['defaultTerms']) ? '${_s['defaultTerms']}' : 'Net 14 days';
  late String _emirate = _emirates.contains(_s['defaultEmirate']) ? '${_s['defaultEmirate']}' : '';
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_address, _phone, _email, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final done = await attempt(context, () async {
      await ref.read(workspaceProvider).put(sharedBooks(widget.companyId, 'settings'), {
        'addressLine': _address.text.trim(),
        'phone': _phone.text.trim(),
        'email': _email.text.trim(),
        'defaultTerms': _term,
        'defaultEmirate': _emirate,
        'defaultNotes': _notes.text.trim(),
      });
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) toast(context, context.l10n.saved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final p = widget.data['profile'] as Json? ?? const {};
    final canEdit = widget.data['canEdit'] == true;
    String of(Object? v) => v is String && v.trim().isNotEmpty ? v : l.bsetNotOnFile;
    final form = <Widget>[
      ApField(label: l.address, controller: _address),
      const SizedBox(height: AP.s3),
      ApField(label: l.bsetPhone, controller: _phone, keyboard: TextInputType.phone),
      const SizedBox(height: AP.s3),
      ApField(label: l.emailLabel, controller: _email, keyboard: TextInputType.emailAddress),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApSectionTitle(l.bsetProfile),
        CardList([
          _fact(l.bsetLegalName, of(p['legalName'])),
          _fact(l.bsetLicenceNo, of(p['licenceNumber'] ?? p['registrationNumber'])),
          _fact(l.bsetJurisdiction, of(joined([p['jurisdiction'], p['legalForm']]))),
          _fact(l.bsetIncorporated, p['incorporationDate'] == null ? l.bsetNotOnFile : dayText(context, p['incorporationDate'])),
          _fact(l.bsetCurrency, l.bsetCurrencyValue),
        ]),
        _note(l.bsetProfileNote),
        ApSectionTitle(l.bsetContact),
        if (canEdit)
          ApCard(padding: const EdgeInsets.all(AP.s4), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: form))
        else
          CardList([_fact(l.address, of(_s['addressLine'])), _fact(l.bsetPhone, of(_s['phone'])), _fact(l.emailLabel, of(_s['email']))]),
        ApSectionTitle(l.bsetDefaults),
        if (canEdit)
          ApCard(
            padding: const EdgeInsets.all(AP.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ApDropdown<String>(
                  initialValue: _term,
                  decoration: InputDecoration(labelText: l.bsetTerms),
                  items: [for (final t in _terms) DropdownMenuItem(value: t, child: Text(_termLabel(l, t)))],
                  onChanged: (v) => setState(() => _term = v ?? _term),
                ),
                const SizedBox(height: AP.s3),
                ApDropdown<String>(
                  initialValue: _emirate,
                  decoration: InputDecoration(labelText: l.bsetEmirate),
                  items: [
                    DropdownMenuItem(value: '', child: Text(l.bsetNoEmirate)),
                    for (final e in _emirates) DropdownMenuItem(value: e, child: Text(_emirateLabel(l, e))),
                  ],
                  onChanged: (v) => setState(() => _emirate = v ?? ''),
                ),
                const SizedBox(height: AP.s3),
                ApTextField(controller: _notes, minLines: 2, maxLines: 5, maxLength: 1000, decoration: InputDecoration(labelText: l.bsetNotes)),
                const SizedBox(height: AP.s2),
                ApButton(l.save, loading: _busy, onPressed: _save),
              ],
            ),
          )
        else
          CardList([
            _fact(l.bsetTerms, _termLabel(l, _term)),
            _fact(l.bsetEmirate, _emirate.isEmpty ? l.bsetNoEmirate : _emirateLabel(l, _emirate)),
            _fact(l.bsetNotes, of(_s['defaultNotes'])),
          ]),
        _note(l.bsetDefaultsNote),
        ApSectionTitle(l.bsetVat),
        CardList([
          _fact(l.bsetVatRegistered, of(p['vatStatus'])),
          _fact(l.bsetTrn, of(p['vatTrn'])),
          _fact(l.bsetRegisteredSince, p['vatRegisteredSince'] == null ? l.bsetNotOnFile : dayText(context, p['vatRegisteredSince'])),
          _fact(l.bsetReturnPeriod, of(p['vatFrequency'])),
          _fact(l.bsetSalesRate, l.bsetStandardRate),
        ]),
        ApSectionTitle(l.bsetCt),
        CardList([_fact(l.bsetCtRegistered, of(p['ctStatus'])), _fact(l.bsetCtTrn, of(p['ctTrn']))]),
        ApSectionTitle(l.bsetAccounting),
        CardList([
          ApRow(title: l.bsetYearStarts, subtitle: l.bsetYearNote, trailing: ApBadge(l.bsetYearValue)),
          ApRow(title: l.bsetBaseCurrency, subtitle: l.bsetBaseCurrencyNote, trailing: const ApBadge('AED')),
        ]),
      ],
    );
  }
}

class _Numbering extends StatelessWidget {
  const _Numbering(this.data);
  final Json data;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final next = data['suggestion'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApSectionTitle(l.bsetNumbering),
        CardList([_fact(l.bsetNextNumber, next is String && next.isNotEmpty ? next : l.notRecorded)]),
        _note(l.bsetNumberNote),
      ],
    );
  }
}

/// Invoice appearance: template, colour and the logo. Other choices made on the website are kept.
class _Design extends ConsumerStatefulWidget {
  const _Design({required this.companyId, required this.data});
  final String companyId;
  final Json data;
  @override
  ConsumerState<_Design> createState() => _DesignState();
}

class _DesignState extends ConsumerState<_Design> {
  late Json _design = {...(widget.data['design'] as Json? ?? const {})};
  bool _busy = false;
  bool _logoBusy = false;

  /// Saves the logo straight away, as the website's logo panel does: on every invoice, old and new.
  Future<void> _saveLogo(String? dataUrl) async {
    final l = context.l10n;
    setState(() => _logoBusy = true);
    final done = await attempt(context, () async {
      final saved = await ref.read(workspaceProvider).put(sharedBooks(widget.companyId, 'invoice-design'), {
        'design': {..._design, 'logoDataUrl': dataUrl},
      });
      if (saved['design'] is Map) _design = {...(saved['design'] as Json)};
    });
    if (!mounted) return;
    setState(() => _logoBusy = false);
    if (done) toast(context, dataUrl == null ? l.bsetLogoRemoved : l.bsetLogoSaved);
  }

  Future<void> _pickLogo() async {
    final l = context.l10n;
    final picker = ref.read(logoPickerProvider);
    final source = await showApSheet<LogoSource>(
      context,
      title: l.bsetLogo,
      builder: (sheet) => SheetMenu([
        if (picker.hasCamera) ApRow(title: l.scanCamera, icon: TI.camera, onTap: () => Navigator.of(sheet).pop(LogoSource.camera)),
        if (picker.hasCamera) ApRow(title: l.bsetLogoGallery, icon: TI.image, onTap: () => Navigator.of(sheet).pop(LogoSource.gallery)),
        ApRow(title: l.bsetLogoFile, icon: TI.upload, onTap: () => Navigator.of(sheet).pop(LogoSource.file)),
      ]),
    );
    if (source == null || !mounted) return;
    PickedDocument? file;
    await attempt(context, () async => file = await picker.pick(source));
    final picked = file;
    if (picked == null || !mounted) return;
    final type = logoType(picked.bytes);
    if (type == null) return toast(context, l.bsetLogoType);
    if (picked.bytes.length > logoMaxBytes) return toast(context, l.bsetLogoTooBig);
    await _saveLogo('data:image/$type;base64,${base64Encode(picked.bytes)}');
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final done = await attempt(context, () async {
      final saved = await ref.read(workspaceProvider).put(sharedBooks(widget.companyId, 'invoice-design'), {'design': _design});
      if (saved['design'] is Map) _design = {...(saved['design'] as Json)};
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) toast(context, context.l10n.saved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final canEdit = widget.data['canEdit'] == true;
    final template = '${_design['template'] ?? 'classic'}';
    final accent = '${_design['accentColor'] ?? '#2563EB'}'.toUpperCase();
    final logo = _design['logoDataUrl'];
    final bytes = logo is String && logo.contains(',') ? (() {
      try {
        return base64Decode(logo.substring(logo.indexOf(',') + 1).replaceAll(RegExp(r'\s'), ''));
      } catch (_) {
        return null;
      }
    })() : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApSectionTitle(l.bsetAppearance),
        ApCard(
          padding: const EdgeInsets.all(AP.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l.bsetTemplate, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AP.t2)),
              const SizedBox(height: AP.s2),
              Wrap(
                spacing: AP.s2,
                runSpacing: AP.s2,
                children: [
                  for (final t in _templates)
                    ChoiceChip(
                      label: Text('${t[0].toUpperCase()}${t.substring(1)}'),
                      selected: template == t,
                      onSelected: canEdit ? (_) => setState(() => _design['template'] = t) : null,
                    ),
                ],
              ),
              const SizedBox(height: AP.s4),
              Text(l.bsetColour, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AP.t2)),
              const SizedBox(height: AP.s2),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final hex in {..._accents, accent})
                    Semantics(
                      button: canEdit,
                      selected: hex == accent,
                      label: hex,
                      child: GestureDetector(
                        onTap: canEdit ? () => setState(() => _design['accentColor'] = hex) : null,
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _hex(hex),
                            shape: BoxShape.circle,
                            border: Border.all(color: hex == accent ? AP.ink : Colors.transparent, width: 3),
                          ),
                          child: hex == accent ? const Icon(TI.check, size: 16, color: Colors.white) : null,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AP.s4),
              Text(l.bsetLogo, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AP.t2)),
              const SizedBox(height: AP.s2),
              if (bytes != null)
                Align(alignment: AlignmentDirectional.centerStart, child: Image.memory(bytes, height: 64, fit: BoxFit.contain))
              else
                Text(l.bsetNoLogo, style: const TextStyle(fontSize: 13.5, color: AP.t3)),
              if (canEdit) ...[
                const SizedBox(height: AP.s3),
                Row(
                  children: [
                    Expanded(
                      child: ApButton(bytes == null ? l.upload : l.bsetLogoReplace, icon: TI.image, kind: BtnKind.secondary, loading: _logoBusy, onPressed: _pickLogo),
                    ),
                    if (bytes != null) ...[
                      const SizedBox(width: AP.s2),
                      Expanded(child: ApButton(l.removeLabel, icon: TI.trash, kind: BtnKind.ghost, onPressed: _logoBusy ? null : () => _saveLogo(null))),
                    ],
                  ],
                ),
                const SizedBox(height: AP.s2),
                Text(l.bsetLogoRule, style: const TextStyle(fontSize: 12.5, color: AP.t3, height: 1.4)),
              ],
              if (canEdit) ...[
                const SizedBox(height: AP.s4),
                ApButton(l.bsetSaveDesign, loading: _busy, onPressed: _save),
              ],
            ],
          ),
        ),
        _note(canEdit ? l.bsetAppearanceNote : l.bsetOwnerOnly),
      ],
    );
  }
}

/// Industry pack and custom invoice fields. Only presentation: amounts and VAT never change.
class _Fields extends ConsumerStatefulWidget {
  const _Fields({required this.companyId, required this.data});
  final String companyId;
  final Json data;
  @override
  ConsumerState<_Fields> createState() => _FieldsState();
}

class _FieldsState extends ConsumerState<_Fields> {
  late String? _pack = (widget.data['setup'] as Json?)?['pack'] as String?;
  late List<Json> _fields = [for (final f in rowsOf((widget.data['setup'] as Json?)?['fields'])) {...f}];
  bool _busy = false;

  /// The website's switchPack: keep the company's own fields and any pack field already there.
  void _switch(String? id, List<Json> packs) {
    Json? packOf(String? p) => packs.where((x) => x['id'] == p).firstOrNull;
    final oldKeys = {for (final f in rowsOf(packOf(_pack)?['fields'])) '${f['scope']}:${f['key']}'};
    final own = _fields.where((f) => !oldKeys.contains('${f['scope']}:${f['key']}')).toList();
    final ownKeys = {for (final f in own) '${f['scope']}:${f['key']}'};
    final next = [for (final f in rowsOf(packOf(id)?['fields'])) if (!ownKeys.contains('${f['scope']}:${f['key']}')) {...f}];
    setState(() {
      _pack = id;
      _fields = [...next, ...own];
    });
  }

  Future<void> _add() async {
    final l = context.l10n;
    final label = TextEditingController();
    var scope = 'invoice';
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, update) => AlertDialog(
          title: Text(l.bsetAddField),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ApField(label: l.bsetFieldLabel, controller: label, autofocus: true),
              const SizedBox(height: AP.s3),
              SegmentedButton<String>(
                segments: [ButtonSegment(value: 'invoice', label: Text(l.bsetOnInvoice)), ButtonSegment(value: 'line', label: Text(l.bsetOnLine))],
                selected: {scope},
                onSelectionChanged: (v) => update(() => scope = v.first),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.cancel)),
            TextButton(onPressed: () => Navigator.of(c).pop(true), child: Text(l.save)),
          ],
        ),
      ),
    );
    final text = label.text.trim();
    label.dispose();
    if (ok != true || text.isEmpty || !mounted) return;
    if (text.length > 40) return toast(context, l.bsetTooManyFields);
    final count = _fields.where((f) => f['scope'] == scope).length;
    if (count >= (scope == 'line' ? 8 : 12)) return toast(context, l.bsetTooManyFields);
    // The website's fieldKeyFromLabel.
    final taken = {for (final f in _fields) '${f['key']}'};
    var base = text.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
    if (base.length > 24) base = base.substring(0, 24);
    if (base.isEmpty) base = 'field';
    var key = 'c_$base';
    if (key.length > 32) key = key.substring(0, 32);
    for (var n = 2; taken.contains(key); n++) {
      final stem = 'c_$base';
      key = '${stem.length > 29 ? stem.substring(0, 29) : stem}_$n';
    }
    setState(() => _fields.add({'key': key, 'label': text, 'scope': scope, 'type': 'text', 'enabled': true}));
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final done = await attempt(context, () async {
      final saved = await ref.read(workspaceProvider).put(sharedBooks(widget.companyId, 'invoice-fields'), {
        'setup': {'version': 1, 'pack': _pack, 'fields': _fields},
      });
      final setup = saved['setup'];
      if (setup is Map) {
        _pack = setup['pack'] as String?;
        _fields = [for (final f in rowsOf(setup['fields'])) {...f}];
      }
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) toast(context, context.l10n.saved);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final canEdit = widget.data['canEdit'] == true;
    final packsData = ref.watch(remoteProvider('/companies/${widget.companyId}/invoice-packs')).value;
    final packs = rowsOf(packsData?['packs']);
    final suggested = packsData?['suggested'];
    String packName(Object? id) => '${packs.where((p) => p['id'] == id).firstOrNull?['name'] ?? id ?? l.bsetNoIndustry}';
    Widget fieldRow(int i) {
      final f = _fields[i];
      return SwitchListTile(
        title: Text('${f['label']}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        subtitle: Text(f['scope'] == 'line' ? l.bsetOnLine : l.bsetOnInvoice, style: const TextStyle(fontSize: 12.5, color: AP.t2)),
        value: f['enabled'] != false,
        onChanged: canEdit ? (v) => setState(() => _fields[i] = {...f, 'enabled': v}) : null,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApSectionTitle(l.bsetFields),
        ApCard(
          padding: const EdgeInsets.symmetric(vertical: AP.s2),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: AP.s2),
                child: canEdit && packs.isNotEmpty
                    ? ApDropdown<String>(
                        initialValue: _pack ?? '',
                        decoration: InputDecoration(labelText: l.bsetIndustry),
                        items: [
                          DropdownMenuItem(value: '', child: Text(l.bsetNoIndustry)),
                          for (final p in packs)
                            DropdownMenuItem(value: '${p['id']}', child: Text(p['id'] == suggested ? l.bsetSuggested('${p['name']}') : '${p['name']}')),
                        ],
                        onChanged: (v) => _switch(v == null || v.isEmpty ? null : v, packs),
                      )
                    : _fact(l.bsetIndustry, _pack == null ? l.bsetNoIndustry : packName(_pack)),
              ),
              for (var i = 0; i < _fields.length; i++) fieldRow(i),
              if (canEdit) ApRow(title: l.bsetAddField, icon: TI.plus, onTap: _add),
            ],
          ),
        ),
        if (canEdit) ...[const SizedBox(height: AP.s3), ApButton(l.bsetSaveFields, loading: _busy, onPressed: _save)],
        _note(canEdit ? l.bsetFieldsNote : l.bsetOwnerOnly),
        const SizedBox(height: AP.s6),
      ],
    );
  }
}

// ───────────────────────────── Sign-in security ─────────────────────────────

/// Two-step sign-in with an authenticator app, as the website's account security panel.
class SecurityScreen extends ConsumerStatefulWidget {
  const SecurityScreen({super.key});
  @override
  ConsumerState<SecurityScreen> createState() => _SecurityState();
}

class _SecurityState extends ConsumerState<SecurityScreen> {
  static const _path = '/account/security';
  Json? _enrollment;
  final _code = TextEditingController();
  bool _busy = false;
  String? _notice;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  /// A verified code comes back with fresh tokens; keep them in place of the old ones.
  Future<void> _adopt(Object? tokens) async {
    if (tokens is! Map || !Env.hasApi) return;
    final access = tokens['access'], refresh = tokens['refresh'], expires = tokens['expiresIn'];
    if (access is! String || refresh is! String || expires is! num) return;
    await SecureTokenStore().write(Tokens(access, refresh, DateTime.now().add(Duration(seconds: expires.toInt())), needsTwoStep: tokens['mfa'] == 'required'));
    await ref.read(authRepositoryProvider).restore();
  }

  Future<bool> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _notice = null;
    });
    final done = await attempt(context, action);
    if (mounted) setState(() => _busy = false);
    return done;
  }

  Future<void> _start() async {
    await _run(() async {
      final e = await ref.read(workspaceProvider).post(_path, {'action': 'enroll'});
      _code.clear();
      setState(() => _enrollment = e);
    });
  }

  Future<void> _finish() async {
    final l = context.l10n;
    final code = _code.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) return toast(context, l.secCodeSix);
    final ok = await _run(() async {
      final r = await ref.read(workspaceProvider).post(_path, {'action': 'verify', 'factorId': _enrollment!['id'], 'code': code});
      await _adopt(r['tokens']);
    });
    if (!ok || !mounted) return;
    setState(() {
      _enrollment = null;
      _notice = l.secEnabled;
      _code.clear();
    });
    ref.invalidate(remoteProvider(_path));
  }

  Future<void> _cancel(String id) async {
    if (await _run(() => ref.read(workspaceProvider).post(_path, {'action': 'cancel', 'factorId': id})) && mounted) {
      setState(() => _enrollment = null);
      ref.invalidate(remoteProvider(_path));
    }
  }

  Future<void> _remove(Json factor) async {
    final l = context.l10n;
    final code = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.secRemove),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l.secRemoveHelp, style: const TextStyle(fontSize: 13.5, color: AP.t2)),
            const SizedBox(height: AP.s3),
            ApField(label: l.secCode, controller: code, keyboard: TextInputType.number, autofocus: true),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(c).pop(false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.of(c).pop(true), child: Text(l.secConfirmRemove, style: const TextStyle(color: AP.neg))),
        ],
      ),
    );
    final typed = code.text.trim();
    code.dispose();
    if (ok != true || !mounted) return;
    if (!RegExp(r'^\d{6}$').hasMatch(typed)) return toast(context, l.secCodeSix);
    final done = await _run(() async {
      final r = await ref.read(workspaceProvider).post(_path, {'action': 'remove', 'factorId': factor['id'], 'code': typed});
      await _adopt(r['tokens']);
    });
    if (!done || !mounted) return;
    setState(() => _notice = l.secRemoved);
    ref.invalidate(remoteProvider(_path));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ApPage(
      title: l.navSecurity,
      child: Remote(
        _path,
        builder: (data, refresh) {
          final factors = rowsOf(data['factors']);
          final pending = rowsOf(data['pending']);
          final on = data['on'] == true;
          final enrollment = _enrollment;
          return ApScroll(
            maxWidth: 640,
            onRefresh: refresh,
            children: [
              ApHero(title: l.secTitle, sub: l.secIntro),
              const SizedBox(height: AP.s3),
              if (_notice != null) ...[Text(_notice!, style: const TextStyle(color: AP.mid, fontWeight: FontWeight.w500)), const SizedBox(height: AP.s3)],
              if (enrollment == null) ...[
                ApCard(
                  child: ApRow(
                    title: on ? l.secOn : l.secOff,
                    icon: on ? TI.lock : TI.lockOpen,
                    trailing: on ? ApBadge(l.activeLabel, kind: BadgeKind.pos) : null,
                  ),
                ),
                const SizedBox(height: AP.s3),
                ApButton(on ? l.secAddBackup : l.secSetUp, icon: TI.plus, loading: _busy, onPressed: _start),
                if (factors.isNotEmpty) ...[
                  ApSectionTitle(l.secTitle),
                  CardList([
                    for (final (i, f) in factors.indexed)
                      ApRow(
                        title: l.secAuthenticatorN(i + 1),
                        subtitle: f['primary'] == true ? l.secPrimary : l.secBackup,
                        icon: TI.lock,
                        trailing: TextButton(onPressed: _busy ? null : () => _remove(f), child: Text(l.akeyRemove, style: const TextStyle(color: AP.neg))),
                      ),
                  ]),
                ],
                for (final p in pending) ...[
                  const SizedBox(height: AP.s2),
                  ApButton(l.secDiscard, kind: BtnKind.ghost, onPressed: _busy ? null : () => _cancel('${p['id']}')),
                ],
              ] else ...[
                ApCard(
                  padding: const EdgeInsets.all(AP.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.secEnrollHelp, style: const TextStyle(fontSize: 14)),
                      const SizedBox(height: AP.s3),
                      ApButton(
                        l.secOpenApp,
                        icon: TI.externalLink,
                        kind: BtnKind.secondary,
                        onPressed: () async {
                          final uri = Uri.tryParse('${enrollment['uri']}');
                          if (uri != null) await ref.read(linkOpenerProvider)(uri);
                        },
                      ),
                      const SizedBox(height: AP.s3),
                      Text(l.secKeyLabel, style: const TextStyle(fontSize: 12.5, color: AP.t2)),
                      const SizedBox(height: AP.s1),
                      Container(
                        padding: const EdgeInsets.all(AP.s3),
                        decoration: BoxDecoration(color: AP.surf, borderRadius: BorderRadius.circular(12)),
                        child: SelectableText('${enrollment['secret']}', textDirection: TextDirection.ltr, style: const TextStyle(fontFamily: 'monospace', fontSize: 14)),
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: TextButton.icon(
                          icon: const Icon(TI.copy, size: 16),
                          label: Text(l.secCopyKey),
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: '${enrollment['secret']}'));
                            if (context.mounted) toast(context, l.secCopied);
                          },
                        ),
                      ),
                      Text(l.secThenCode, style: const TextStyle(fontSize: 12.5, color: AP.t2)),
                      const SizedBox(height: AP.s3),
                      ApField(label: l.secCode, controller: _code, keyboard: TextInputType.number, onSubmitted: (_) => _finish()),
                      const SizedBox(height: AP.s3),
                      ApButton(l.secEnable, loading: _busy, onPressed: _finish),
                      const SizedBox(height: AP.s2),
                      ApButton(l.cancel, kind: BtnKind.ghost, onPressed: _busy ? null : () => _cancel('${enrollment['id']}')),
                    ],
                  ),
                ),
              ],
              _note(l.secFooter),
            ],
          );
        },
      ),
    );
  }
}

// ───────────────────────────── API keys ─────────────────────────────

/// Company owners make keys so another system can send data in. A new key is shown once.
class ApiKeysScreen extends ConsumerStatefulWidget {
  const ApiKeysScreen({super.key});
  @override
  ConsumerState<ApiKeysScreen> createState() => _ApiKeysState();
}

class _ApiKeysState extends ConsumerState<ApiKeysScreen> {
  static const _path = '/api-keys';
  final _name = TextEditingController();
  String? _companyId;
  (String, String)? _made;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _make(List<Json> companies) async {
    final l = context.l10n;
    final companyId = _companyId ?? '${companies.first['id']}';
    if (_name.text.trim().isEmpty) return toast(context, l.akeyNameNeeded);
    setState(() => _busy = true);
    String? key;
    final done = await attempt(context, () async {
      key = (await ref.read(workspaceProvider).post(_path, {'companyId': companyId, 'name': _name.text.trim()}))['key'] as String?;
    });
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (done && key != null) {
        _made = (key!, '${companies.firstWhere((c) => c['id'] == companyId, orElse: () => const {})['name'] ?? ''}');
        _name.clear();
      }
    });
    if (done) ref.invalidate(remoteProvider(_path));
  }

  Future<void> _remove(Json key) async {
    final l = context.l10n;
    final sure = await confirmFirst(context, title: l.akeyRemoveTitle, body: l.akeyRemoveBody('${key['name']}'), action: l.akeyRemove, danger: true);
    if (!sure || !mounted) return;
    if (await attempt(context, () => ref.read(workspaceProvider).delete('$_path/${key['id']}')) && mounted) ref.invalidate(remoteProvider(_path));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ApPage(
      title: l.navApiKeys,
      child: Remote(
        _path,
        builder: (data, refresh) {
          final companies = rowsOf(data['companies']);
          final keys = rowsOf(data['keys']);
          final made = _made;
          return ApScroll(
            maxWidth: 760,
            onRefresh: refresh,
            children: [
              ApHero(title: l.navApiKeys, sub: l.akeyIntro),
              if (companies.isEmpty)
                ApMessage(title: l.akeyOwnersOnly, body: l.akeyOwnersOnlyBody, icon: TI.lock)
              else ...[
                if (made != null) ...[
                  const SizedBox(height: AP.s3),
                  ApCard(
                    padding: const EdgeInsets.all(AP.s4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l.akeyNew(made.$2), style: const TextStyle(fontWeight: FontWeight.w600)),
                        const SizedBox(height: AP.s2),
                        Container(
                          padding: const EdgeInsets.all(AP.s3),
                          decoration: BoxDecoration(color: AP.surf, borderRadius: BorderRadius.circular(12)),
                          child: SelectableText(made.$1, textDirection: TextDirection.ltr, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
                        ),
                        const SizedBox(height: AP.s2),
                        ApButton(
                          l.akeyCopy,
                          icon: TI.copy,
                          kind: BtnKind.secondary,
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: made.$1));
                            if (context.mounted) toast(context, l.secCopied);
                          },
                        ),
                      ],
                    ),
                  ),
                ],
                ApSectionTitle(l.akeyMake),
                ApCard(
                  padding: const EdgeInsets.all(AP.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l.akeyMakeHelp, style: const TextStyle(fontSize: 13.5, color: AP.t2)),
                      const SizedBox(height: AP.s3),
                      ApDropdown<String>(
                        initialValue: _companyId ?? '${companies.first['id']}',
                        decoration: InputDecoration(labelText: l.akeyCompany),
                        items: [for (final c in companies) DropdownMenuItem(value: '${c['id']}', child: Text('${c['name']}'))],
                        onChanged: (v) => setState(() => _companyId = v),
                      ),
                      const SizedBox(height: AP.s3),
                      ApField(label: l.akeyName, controller: _name, hint: l.akeyNameHint),
                      const SizedBox(height: AP.s3),
                      ApButton(l.akeyMakeButton, loading: _busy, onPressed: () => _make(companies)),
                    ],
                  ),
                ),
                ApSectionTitle(l.akeyYours),
                if (keys.isEmpty)
                  ApCard(child: ApRow(title: l.akeyNone, icon: TI.link))
                else
                  CardList([
                    for (final k in keys)
                      ApRow(
                        title: '${k['name']} · ${k['companyName']}',
                        subtitle: '${k['prefix']}… · ${l.akeyMeta(dayText(context, k['createdAt']), k['lastUsedAt'] == null ? l.akeyNever : dayText(context, k['lastUsedAt']))}',
                        icon: TI.link,
                        trailing: TextButton(onPressed: () => _remove(k), child: Text(l.akeyRemove, style: const TextStyle(color: AP.neg))),
                      ),
                  ]),
                if (keys.isNotEmpty) _note(l.akeyLive(keys.length)),
              ],
              ApSectionTitle(l.akeyHowTo),
              ApCard(
                padding: const EdgeInsets.all(AP.s4),
                child: SelectableText(l.akeyHowToBody('${data['baseUrl'] ?? 'https://api.askvi.ae/api/v1'}'), style: const TextStyle(fontSize: 13.5, color: AP.t2)),
              ),
              const SizedBox(height: AP.s6),
            ],
          );
        },
      ),
    );
  }
}
