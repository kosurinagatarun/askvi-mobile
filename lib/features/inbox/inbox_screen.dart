import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/chrome.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/firm_access.dart';
import '../vi/vi_screen.dart' show viAskProvider;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';

/// Vi reads my inbox (same as the website's Inbox brief): connect a mailbox read only, see each
/// morning's brief, act on an email with one tap. Business and Premium only.
class InboxScreen extends ConsumerWidget {
  const InboxScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return CompanyPage(
      title: l.inboxTitle,
      body: (company) => Remote(
        '/inbox?companyId=${company.id}',
        builder: (data, refresh) {
          final presets = rowsOf(data['presets']);
          final connections = rowsOf(data['connections']);
          final briefs = rowsOf(data['briefs']);
          return ApScroll(
            maxWidth: 760,
            onRefresh: refresh,
            children: [
              ApHero(script: l.inboxHand, title: l.inboxTitle),
              Text(l.inboxLede, style: TextStyle(color: AP.t2, height: 1.5)),
              const SizedBox(height: AP.s4),
              if (data['allowed'] != true)
                ApMessage(title: data['upgrade'] == true ? l.inboxUpgrade : '${data['message'] ?? ''}', body: data['upgrade'] == true ? '${data['message'] ?? ''}' : null, icon: TI.mail)
              else ...[
                if (connections.isEmpty)
                  ApCard(padding: const EdgeInsets.all(AP.s4), child: _ConnectForm(companyId: company.id, presets: presets))
                else ...[
                  CardList([
                    for (final c in connections)
                      ApRow(
                        title: '${c['email']}',
                        subtitle: c['status'] == 'failing' ? '${c['lastError'] ?? ''}' : null,
                        icon: TI.mail,
                        trailing: ApBadge(c['status'] == 'failing' ? l.inboxNeedsAttention : l.inboxConnectedBadge, kind: c['status'] == 'failing' ? BadgeKind.warn : BadgeKind.pos),
                        onTap: () => _disconnect(context, ref, company.id, c),
                      ),
                  ]),
                  const SizedBox(height: AP.s3),
                  _CheckNow(companyId: company.id),
                ],
                const SizedBox(height: AP.s4),
                if (connections.isNotEmpty && briefs.isEmpty) ApMessage(title: l.inboxFirstSoon, icon: TI.calendar),
                for (final b in briefs) _Brief(brief: b, companyId: company.id),
                const SizedBox(height: AP.s3),
                Text(l.inboxSafety, style: TextStyle(color: AP.t3, fontSize: 12.5, height: 1.5)),
                const SizedBox(height: AP.s6),
              ],
            ],
          );
        },
      ),
    );
  }

  Future<void> _disconnect(BuildContext context, WidgetRef ref, String companyId, Json c) async {
    final l = context.l10n;
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        content: Text(l.inboxDisconnectConfirm('${c['email']}')),
        actions: [
          TextButton(onPressed: () => Navigator.of(d).pop(false), child: Text(l.cancel)),
          TextButton(onPressed: () => Navigator.of(d).pop(true), child: Text(l.inboxDisconnect, style: TextStyle(color: AP.neg))),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final done = await attempt(context, () => ref.read(workspaceProvider).delete('/inbox/connections/${c['id']}?companyId=$companyId'));
    if (done) ref.invalidate(remoteProvider('/inbox?companyId=$companyId'));
  }
}

class _CheckNow extends ConsumerStatefulWidget {
  const _CheckNow({required this.companyId});
  final String companyId;
  @override
  ConsumerState<_CheckNow> createState() => _CheckNowState();
}

class _CheckNowState extends ConsumerState<_CheckNow> {
  bool _busy = false;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ApButton(
      _busy ? l.inboxChecking : l.inboxCheckNow,
      icon: TI.refresh,
      kind: BtnKind.secondary,
      loading: _busy,
      onPressed: () async {
        setState(() => _busy = true);
        await attempt(context, () => ref.read(workspaceProvider).post('/inbox/check', {'companyId': widget.companyId}, wait: const Duration(seconds: 120)));
        if (!mounted) return;
        setState(() => _busy = false);
        ref.invalidate(remoteProvider('/inbox?companyId=${widget.companyId}'));
      },
    );
  }
}

class _ConnectForm extends ConsumerStatefulWidget {
  const _ConnectForm({required this.companyId, required this.presets});
  final String companyId;
  final List<Json> presets;
  @override
  ConsumerState<_ConnectForm> createState() => _ConnectFormState();
}

class _ConnectFormState extends ConsumerState<_ConnectForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _host = TextEditingController();
  final _port = TextEditingController(text: '993');
  final _user = TextEditingController();
  String _preset = 'titan';
  bool _consent = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _choose(widget.presets.isEmpty ? null : widget.presets.first);
  }

  @override
  void dispose() {
    for (final c in [_email, _password, _host, _port, _user]) {
      c.dispose();
    }
    super.dispose();
  }

  void _choose(Json? p) {
    if (p == null) return;
    setState(() {
      _preset = '${p['id']}';
      if ('${p['host'] ?? ''}'.isNotEmpty) _host.text = '${p['host']}';
      _port.text = '${p['port'] ?? 993}';
    });
  }

  Future<void> _guess() async {
    final email = _email.text.trim();
    if (!email.contains('@')) return;
    try {
      final found = await ref.read(workspaceProvider).get('/inbox?email=${Uri.encodeQueryComponent(email)}');
      if (found['preset'] is Map && mounted) _choose((found['preset'] as Map).cast<String, dynamic>());
    } catch (_) {}
  }

  Future<void> _connect() async {
    final l = context.l10n;
    setState(() => _busy = true);
    final done = await attempt(context, () => ref.read(workspaceProvider).post('/inbox/connect', {
      'companyId': widget.companyId,
      'email': _email.text.trim(),
      'password': _password.text,
      'host': _host.text.trim(),
      'port': int.tryParse(_port.text.trim()) ?? 993,
      'user': _user.text.trim(),
      'consent': _consent,
    }, wait: const Duration(seconds: 60)));
    if (!mounted) return;
    setState(() => _busy = false);
    if (!done) return;
    toast(context, l.inboxConnected);
    ref.invalidate(remoteProvider('/inbox?companyId=${widget.companyId}'));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final preset = widget.presets.firstWhere((p) => p['id'] == _preset, orElse: () => const {});
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.inboxConnect, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
        const SizedBox(height: AP.s3),
        Focus(
          onFocusChange: (has) { if (!has) _guess(); },
          child: ApField(label: l.inboxEmail, controller: _email, keyboard: TextInputType.emailAddress),
        ),
        const SizedBox(height: AP.s3),
        ApDropdown<String>(
          key: ValueKey(_preset),
          decoration: InputDecoration(labelText: l.inboxService),
          initialValue: _preset,
          items: [for (final p in widget.presets) DropdownMenuItem(value: '${p['id']}', child: Text('${p['label']}'))],
          onChanged: (v) => _choose(widget.presets.firstWhere((p) => p['id'] == v, orElse: () => const {})),
        ),
        const SizedBox(height: AP.s3),
        ApField(label: l.inboxPassword, controller: _password, obscure: true),
        const SizedBox(height: AP.s3),
        ApField(label: l.inboxServer, controller: _host),
        const SizedBox(height: AP.s3),
        ApField(label: l.inboxPort, controller: _port, keyboard: TextInputType.number),
        const SizedBox(height: AP.s3),
        ApField(label: l.inboxLogin, controller: _user),
        if ('${preset['help'] ?? ''}'.isNotEmpty) ...[
          const SizedBox(height: AP.s3),
          Container(
            padding: const EdgeInsets.all(AP.s3),
            decoration: BoxDecoration(color: AP.tint, borderRadius: BorderRadius.circular(AP.rSm)),
            child: Text('${preset['help']}', style: TextStyle(color: AP.link2, fontSize: 13.5, height: 1.45)),
          ),
        ],
        const SizedBox(height: AP.s3),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _consent,
          onChanged: (v) => setState(() => _consent = v == true),
          title: Text(l.inboxConsent, style: TextStyle(fontSize: 13.5, color: AP.t2, height: 1.45)),
        ),
        const SizedBox(height: AP.s2),
        ApButton(_busy ? l.inboxConnecting : l.inboxConnect, icon: TI.mail, loading: _busy, onPressed: _consent ? _connect : null),
      ],
    );
  }
}

class _Brief extends ConsumerWidget {
  const _Brief({required this.brief, required this.companyId});
  final Json brief;
  final String companyId;

  static const _order = ['customer', 'money', 'government', 'staff', 'other'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final items = rowsOf(brief['items']);
    String catLabel(String c) => switch (c) {
      'customer' => l.catCustomer,
      'money' => l.catMoney,
      'government' => l.catGovernment,
      'staff' => l.catStaff,
      _ => l.catOther,
    };
    final date = DateTime.tryParse('${brief['date']}');
    final today = DateTime.now();
    final isToday = date != null && date.year == today.year && date.month == today.month && date.day == today.day;
    return Padding(
      padding: const EdgeInsets.only(bottom: AP.s4),
      child: ApCard(
        padding: const EdgeInsets.all(AP.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(spacing: AP.s2, runSpacing: 2, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text(isToday ? l.inboxToday : dayText(context, brief['date']), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              Text(l.inboxEmailsRead((brief['mailCount'] as num?)?.toInt() ?? 0), style: TextStyle(color: AP.t3, fontSize: 12.5)),
            ]),
            const SizedBox(height: AP.s3),
            Container(
              padding: const EdgeInsets.all(AP.s3),
              decoration: BoxDecoration(color: isToday ? AP.tint : AP.surf, borderRadius: BorderRadius.circular(AP.rSm)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Icon(TI.starFilled, size: 16, color: AP.amber),
                const SizedBox(width: AP.s2),
                Expanded(child: Text('${brief['summary'] ?? ''}', style: const TextStyle(fontSize: 15, height: 1.45))),
              ]),
            ),
            if (items.isEmpty) Padding(padding: const EdgeInsets.only(top: AP.s3), child: Text(l.inboxNothing, style: TextStyle(color: AP.t2))),
            for (final cat in _order)
              if (items.any((i) => i['category'] == cat)) ...[
                const SizedBox(height: AP.s4),
                Text(catLabel(cat), style: TextStyle(color: AP.t2, fontSize: 13, fontWeight: FontWeight.w600)),
                for (final item in items.where((i) => i['category'] == cat)) _Item(item: item, companyId: companyId),
              ],
          ],
        ),
      ),
    );
  }
}

class _Item extends ConsumerWidget {
  const _Item({required this.item, required this.companyId});
  final Json item;
  final String companyId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final meta = [item['from'], item['subject'], item['amount'], if (item['dueDate'] != null) item['dueDate']].where((v) => v != null && '$v'.isNotEmpty).join(' · ');
    final (String? label, VoidCallback? run) = switch (item['action']) {
      'reply' => (l.inboxDraftReply, () {
          ref.read(viAskProvider.notifier).ask('Draft a short, polite reply to ${item['from'] ?? 'this sender'} about "${item['subject'] ?? ''}". What they wrote: ${item['summary'] ?? ''}');
          context.go('/vi');
        }),
      'add_bill' when canMake(firmOf(ref), 'bills') => (l.inboxAddBill, () => context.go('/books/bills/new')),
      'add_deadline' => (l.inboxAddDeadline, () => context.go('/company/compliance')),
      _ => (null, null),
    };
    return Container(
      margin: const EdgeInsets.only(top: AP.s2),
      padding: const EdgeInsets.only(top: AP.s2),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: AP.line2))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (item['urgent'] == true) ...[ApBadge(l.inboxUrgent, kind: BadgeKind.neg), const SizedBox(width: AP.s2)],
            Expanded(child: Text('${item['summary'] ?? ''}', style: const TextStyle(fontSize: 14.5, height: 1.45))),
          ]),
          if (meta.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: Text(meta, style: TextStyle(color: AP.t3, fontSize: 12.5))),
          if (label != null) ...[
            const SizedBox(height: AP.s2),
            ApButton(label, kind: BtnKind.secondary, block: false, onPressed: run),
          ],
        ],
      ),
    );
  }
}
