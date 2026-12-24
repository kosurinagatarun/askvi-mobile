import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../books/forms.dart';
import '../books/money.dart';
import '../company/companies.dart';
import 'parts.dart';
import 'requests_screens.dart' show showNewRequest;
import 'workspace.dart';

/// The customer's own providers: who renews the licence and visas, does the accounts and so on.
/// Vi emails them for a quote; nobody is ever suggested here.
String providersPath(String companyId) => '/providers?company=$companyId';

const providerAreas = ['renewals', 'accounting', 'vat', 'corporate_tax', 'audit', 'payroll'];
const _renewals = ['licence_expiry', 'visa_expiry', 'establishment_card_expiry'];

String areaLabel(AppLocalizations l, Object? area) => switch (area) {
  'renewals' => l.provRenewals,
  'accounting' => l.provAccounting,
  'vat' => l.provVat,
  'corporate_tax' => l.provCorporateTax,
  'audit' => l.provAudit,
  _ => l.navPayroll,
};
String _askLabel(AppLocalizations l, Object? kind) => switch (kind) {
  'visa_expiry' => l.provVisa,
  'establishment_card_expiry' => l.provCard,
  _ => l.reqRenewal,
};
Json? renewalsProvider(Json data) => rowsOf(data['providers']).where((p) => (p['areas'] as List? ?? const []).contains('renewals')).firstOrNull;

Future<bool> showProviderForm(BuildContext context, String companyId, {Json? existing}) async =>
    await showApForm<bool>(
      context,
      title: existing == null ? context.l10n.provAdd : context.l10n.provEdit,
      builder: (_) => _ProviderForm(companyId, existing: existing),
    ) ??
    false;

/// One place for every "request" button: the company's own firm on AskVi, else their own provider,
/// else "add your provider first" and straight on to the request.
Future<void> startRequest(BuildContext context, WidgetRef ref, Company company) async {
  final l = context.l10n;
  Json? data;
  Future<bool> read() => attempt(context, () async => data = await ref.read(workspaceProvider).get(providersPath(company.id)));
  if (!await read() || !context.mounted) return;
  if (data!['firm'] != null) return showNewRequest(context, ref, company);
  if (data!['owner'] != true) return toast(context, l.provOwnerOnly);
  if (renewalsProvider(data!) == null) {
    final add = await showApSheet<bool>(context, title: l.provFirstTitle, compact: true, builder: (sheet) => _AddFirst(onAdd: () => Navigator.of(sheet).pop(true)));
    if (add != true || !context.mounted) return;
    if (!await showProviderForm(context, company.id) || !context.mounted) return;
    ref.invalidate(remoteProvider(providersPath(company.id)));
    // Another kind of provider was added: nobody to ask for a renewal yet.
    if (!await read() || !context.mounted || renewalsProvider(data!) == null) return;
  }
  final said = await showApSheet<String>(context, title: l.provAskTitle, builder: (_) => _AskQuote(company.id, data!));
  if (said == null || !context.mounted) return;
  ref.invalidate(remoteProvider(providersPath(company.id)));
  toast(context, said);
  context.go('/company/requests');
}

class _AddFirst extends StatelessWidget {
  const _AddFirst({required this.onAdd});
  final VoidCallback onAdd;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.provFirstBody, style: TextStyle(fontSize: 15, height: 1.45, color: AP.t2)),
        const SizedBox(height: AP.s4),
        ApButton(l.provAdd, icon: TI.plus, onPressed: onAdd),
        const SizedBox(height: AP.s2),
      ],
    );
  }
}

class _ProviderForm extends ConsumerStatefulWidget {
  const _ProviderForm(this.companyId, {this.existing});
  final String companyId;
  final Json? existing;
  @override
  ConsumerState<_ProviderForm> createState() => _ProviderFormState();
}

class _ProviderFormState extends ConsumerState<_ProviderForm> {
  late final _name = TextEditingController(text: '${widget.existing?['name'] ?? ''}');
  late final _email = TextEditingController(text: '${widget.existing?['email'] ?? ''}');
  late final _mobile = TextEditingController(text: '${widget.existing?['mobile'] ?? ''}');
  late final _areas = {for (final a in widget.existing?['areas'] as List? ?? const ['renewals']) '$a'};
  bool _busy = false, _tried = false;

  @override
  void dispose() {
    for (final field in [_name, _email, _mobile]) {
      field.dispose();
    }
    super.dispose();
  }

  bool get _noName => _name.text.trim().length < 2;
  bool get _noEmail => !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(_email.text.trim());

  Future<bool> _post(Json body) => attempt(context, () => ref.read(workspaceProvider).post('/providers', {'companyId': widget.companyId, ...body}));

  Future<void> _save() async {
    if (_busy) return;
    if (_noName || _noEmail || _areas.isEmpty) return setState(() => _tried = true);
    setState(() => _busy = true);
    final done = await _post({
      'do': 'save',
      'id': ?widget.existing?['id'],
      'name': _name.text.trim(),
      'email': _email.text.trim(),
      'mobile': _mobile.text.trim(),
      'contact': '${widget.existing?['contact'] ?? ''}',
      'areas': _areas.toList(),
    });
    if (!mounted) return;
    if (done) return Navigator.of(context).pop(true);
    setState(() => _busy = false);
  }

  Future<void> _remove() async {
    final gone = await removeRecord(
      context,
      name: '${widget.existing!['name']}',
      remove: () => ref.read(workspaceProvider).post('/providers', {'companyId': widget.companyId, 'do': 'remove', 'id': widget.existing!['id']}),
    );
    if (gone && mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SheetForm(
      foot: FormFoot(
        main: ApButton(widget.existing == null ? l.provSave : l.saveChanges, loading: _busy, onPressed: _save),
        second: widget.existing == null ? null : ApButton(l.removeLabel, kind: BtnKind.secondary, onPressed: _busy ? null : _remove),
      ),
      children: [
        Text(l.provFormHelp, style: TextStyle(fontSize: 14, height: 1.45, color: AP.t2)),
        ApField(label: l.provCompany, controller: _name, autofocus: widget.existing == null, error: _tried && _noName ? l.provNeedName : null),
        ApField(label: l.emailLabel, controller: _email, keyboard: TextInputType.emailAddress, error: _tried && _noEmail ? l.provNeedEmail : null),
        ApField(label: l.provMobile, controller: _mobile, keyboard: TextInputType.phone),
        Text(l.provDoes, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AP.t1)),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final a in providerAreas)
              FilterChip(
                label: Text(areaLabel(l, a)),
                selected: _areas.contains(a),
                showCheckmark: true,
                checkmarkColor: AP.link,
                backgroundColor: AP.surf2,
                selectedColor: AP.tint,
                labelStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: _areas.contains(a) ? AP.link : AP.t1),
                side: BorderSide(color: _areas.contains(a) ? AP.link : AP.line),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                materialTapTargetSize: MaterialTapTargetSize.padded,
                onSelected: (on) => setState(() => on ? _areas.add(a) : _areas.remove(a)),
              ),
          ],
        ),
        if (_tried && _areas.isEmpty) Text(l.provNeedArea, style: TextStyle(fontSize: 13, color: AP.neg)),
      ],
    );
  }
}

/// What to ask the provider: one of the recorded dates, or a renewal without one.
class _AskQuote extends ConsumerStatefulWidget {
  const _AskQuote(this.companyId, this.data);
  final String companyId;
  final Json data;
  @override
  ConsumerState<_AskQuote> createState() => _AskQuoteState();
}

class _AskQuoteState extends ConsumerState<_AskQuote> {
  late final List<(String, String, String?)> _choices = () {
    final dates = rowsOf(widget.data['dates']);
    return [
      for (final d in dates) ('${d['id']}', '${d['kind']}', '${d['dueDate']}'),
      for (final k in _renewals)
        if (!dates.any((d) => d['kind'] == k)) (k, k, null),
    ];
  }();
  late String _about = _choices.first.$1;
  bool _busy = false;

  Future<void> _send() async {
    if (_busy) return;
    setState(() => _busy = true);
    String? said;
    await attempt(context, () async {
      said = '${(await ref.read(workspaceProvider).post('/providers', {'companyId': widget.companyId, 'do': 'ask', 'about': _about}))['message'] ?? ''}';
    });
    if (!mounted) return;
    if (said != null) return Navigator.of(context).pop(said);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return SheetForm(
      foot: FormFoot(main: ApButton(l.provAsk, loading: _busy, onPressed: _send)),
      children: [
        Text(l.provAskBody('${renewalsProvider(widget.data)?['name'] ?? ''}'), style: TextStyle(fontSize: 14, height: 1.45, color: AP.t2)),
        PickField<String>(
          label: l.provAskWhat,
          value: _about,
          options: {for (final (id, kind, due) in _choices) id: due == null ? _askLabel(l, kind) : '${_askLabel(l, kind)}, ${dayText(context, due)}'},
          onChanged: (v) => setState(() => _about = v),
        ),
        Text(l.provAskShares, style: TextStyle(fontSize: 13, height: 1.45, color: AP.t3)),
      ],
    );
  }
}

/// Compliance: the providers of the company, or a friendly push to add the first one.
class MyProviders extends ConsumerWidget {
  const MyProviders(this.company, {super.key});
  final Company company;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final data = ref.watch(remoteProvider(providersPath(company.id))).value;
    // A company looked after by its firm on AskVi, or someone who is not an owner, has nothing to add here.
    if (data == null || data['owner'] != true || data['firm'] != null) return const SizedBox.shrink();
    final providers = rowsOf(data['providers']);
    Future<void> open([Json? existing]) async {
      if (await showProviderForm(context, company.id, existing: existing)) ref.invalidate(remoteProvider(providersPath(company.id)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApSectionTitle(l.provTitle, action: providers.isEmpty ? null : l.provAdd, onAction: providers.isEmpty ? null : open),
        OutlineCard(
          child: providers.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(AP.s4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.provEmptyTitle, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(l.provEmptyBody, style: TextStyle(fontSize: 14, height: 1.45, color: AP.t2)),
                      const SizedBox(height: AP.s3),
                      ApButton(l.provAdd, icon: TI.plus, block: false, onPressed: open),
                    ],
                  ),
                )
              : Column(
                  children: [
                    for (final (i, p) in providers.indexed) ...[
                      if (i > 0) Divider(height: 1, color: AP.line),
                      ApRow(title: '${p['name']}', subtitle: (p['areas'] as List? ?? const []).map((a) => areaLabel(l, a)).join(', '), icon: TI.company, onTap: () => open(p)),
                    ],
                  ],
                ),
        ),
      ],
    );
  }
}

(String, BadgeKind) _status(AppLocalizations l, Object? s) => switch (s) {
  'answered' => (l.provReady, BadgeKind.warn),
  'accepted' => (l.provAccepted, BadgeKind.pos),
  'declined' => (l.provDeclined, BadgeKind.neutral),
  'no_answer' => (l.provNoAnswer, BadgeKind.neg),
  'expired' => (l.provExpired, BadgeKind.neg),
  'failed' => (l.provFailed, BadgeKind.neg),
  'closed' => (l.provClosed, BadgeKind.neutral),
  _ => (l.provWaiting, BadgeKind.info),
};

/// Quotes asked from the company's own provider, on the Requests page.
class ProviderQuotes extends ConsumerWidget {
  const ProviderQuotes(this.company, this.quotes, {super.key});
  final Company company;
  final List<Json> quotes;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApSectionTitle(l.provQuotes),
        CardList([
          for (final q in quotes)
            ApRow(
              title: _askLabel(l, q['kind']),
              subtitle: joined([q['provider'], if (q['quoteMinor'] != null) money(q['quoteMinor']) else dayText(context, q['createdAt'])]),
              icon: TI.requests,
              trailing: ApBadge(_status(l, q['status']).$1, kind: _status(l, q['status']).$2),
              onTap: () async {
                final said = await showApSheet<String>(context, title: _askLabel(l, q['kind']), builder: (_) => _Quote(company.id, q));
                if (said == null || !context.mounted) return;
                ref.invalidate(remoteProvider(providersPath(company.id)));
                toast(context, said);
              },
            ),
        ]),
      ],
    );
  }
}

class _Quote extends ConsumerStatefulWidget {
  const _Quote(this.companyId, this.quote);
  final String companyId;
  final Json quote;
  @override
  ConsumerState<_Quote> createState() => _QuoteState();
}

class _QuoteState extends ConsumerState<_Quote> {
  bool _busy = false;
  Future<void> _do(String what) async {
    if (_busy) return;
    setState(() => _busy = true);
    String? said;
    await attempt(context, () async {
      said = '${(await ref.read(workspaceProvider).post('/providers', {'companyId': widget.companyId, 'do': what, 'id': widget.quote['id'], 'quoteMinor': ?widget.quote['quoteMinor']}))['message'] ?? ''}';
    });
    if (!mounted) return;
    if (said != null) return Navigator.of(context).pop(said);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final q = widget.quote, status = q['status'];
    final (label, kind) = _status(l, status);
    Widget part(String title, Object? text) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Text(title, style: TextStyle(fontSize: 13, color: AP.t3)), const SizedBox(height: 2), Text('$text', style: const TextStyle(height: 1.45))],
    );
    return SheetForm(
      foot: status == 'answered'
          ? FormFoot(
              main: ApButton(l.provAccept, loading: _busy, onPressed: () => _do('accept')),
              second: ApButton(l.provDecline, kind: BtnKind.secondary, onPressed: _busy ? null : () => _do('decline')),
            )
          : status == 'waiting' || status == 'sent' || status == 'no_answer'
          ? ApButton(l.provStop, kind: BtnKind.secondary, loading: _busy, onPressed: () => _do('close'))
          : null,
      children: [
        Align(alignment: AlignmentDirectional.centerStart, child: ApBadge(label, kind: kind)),
        if (q['quoteMinor'] != null) Text(money(q['quoteMinor']), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)),
        if (q['provider'] != null) part(l.provTitleOne, q['provider']),
        if (q['validUntil'] != null) part(l.provValid, dayText(context, q['validUntil'])),
        if (q['documents'] != null) part(l.provDocuments, q['documents']),
        if (q['note'] != null) part(l.provNote, q['note']),
        if (status == 'no_answer') Text(l.provCallThem, style: TextStyle(height: 1.45, color: AP.t2)),
      ],
    );
  }
}
