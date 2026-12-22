import 'package:flutter/material.dart';
import '../../design/chrome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import '../company/intake.dart';
import '../vi/vi_screen.dart' show viDirection;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';

const _categories = ['billing', 'books', 'payroll', 'company', 'documents', 'technical', 'other'];
const _priorities = ['low', 'normal', 'high', 'urgent'];
TextStyle get _note => TextStyle(color: AP.t2, fontSize: 13);

String categoryText(AppLocalizations l, String value) => switch (value) {
  'billing' => l.topicBilling,
  'books' => l.topicBooks,
  'payroll' => l.navPayroll,
  'company' => l.topicCompany,
  'documents' => l.navDocuments,
  'technical' => l.topicTechnical,
  _ => l.topicOther,
};

String priorityText(AppLocalizations l, String value) => switch (value) {
  'low' => l.priorityLow,
  'high' => l.priorityHigh,
  'urgent' => l.priorityUrgent,
  _ => l.priorityNormal,
};

ApBadge ticketBadge(AppLocalizations l, Object? status) => switch (status) {
  'in_progress' => ApBadge(l.ticketInProgress, kind: BadgeKind.info),
  'waiting_customer' => ApBadge(l.ticketWaiting, kind: BadgeKind.warn),
  'resolved' => ApBadge(l.ticketResolved, kind: BadgeKind.pos),
  'closed' => ApBadge(l.ticketClosed),
  _ => ApBadge(l.ticketOpen, kind: BadgeKind.info),
};

bool _done(Json ticket) => ticket['status'] == 'resolved' || ticket['status'] == 'closed';

class TicketsScreen extends ConsumerWidget {
  const TicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ApPage(
      title: l.navSupport,
      child: Remote(
        '/tickets',
        builder: (data, refresh) {
          final tickets = rowsOf(data['tickets']);
          return ApScroll(
            maxWidth: 860,
            onRefresh: refresh,
            children: [
              ApHero(title: l.navSupport, sub: l.supportSub),
              const SizedBox(height: AP.s3),
              ApButton(l.newTicket, icon: TI.plus, onPressed: () => context.go('/more/support/new')),
              const SizedBox(height: AP.s4),
              if (tickets.isEmpty)
                ApMessage(title: l.noTickets, body: l.noTicketsBody, icon: TI.tickets)
              else
                for (final (label, group) in [
                  (l.ticketsOpen, [for (final t in tickets) if (!_done(t)) t]),
                  (l.ticketsClosed, [for (final t in tickets) if (_done(t)) t]),
                ])
                  if (group.isNotEmpty) ...[
                    ApSectionTitle(label),
                    CardList([
                      for (final t in group)
                        ApRow(
                          title: '${t['subject']}',
                          subtitle: joined([t['number'], t['company'], dayText(context, t['lastActivityAt'])]),
                          trailing: ticketBadge(l, t['status']),
                          onTap: () => context.go('/more/support/${t['id']}'),
                        ),
                    ]),
                  ],
            ],
          );
        },
      ),
    );
  }
}

/// Picks one file for a ticket and shows what was picked.
class _Attach extends ConsumerWidget {
  const _Attach(this.file, this.onChanged);
  final PickedDocument? file;
  final ValueChanged<PickedDocument?> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final picked = file;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: picked == null
          ? TextButton.icon(
              icon: const Icon(TI.attach, size: 18),
              label: Text(l.attachFile),
              onPressed: () async {
                final chosen = await ref.read(licencePickerProvider).file();
                if (chosen != null) onChanged(chosen);
              },
            )
          : InputChip(label: Text(picked.name), onDeleted: () => onChanged(null)),
    );
  }
}

/// The words are already saved, so a failed file is reported on its own.
Future<void> _sendFile(BuildContext context, Workspace workspace, String ticket, PickedDocument file, String? messageId) async {
  final l = context.l10n;
  try {
    await workspace.ticketFile(ticket, file, messageId: messageId);
  } catch (_) {
    if (context.mounted) toast(context, l.fileNotAttached);
  }
}

class NewTicketScreen extends ConsumerStatefulWidget {
  const NewTicketScreen({super.key});
  @override
  ConsumerState<NewTicketScreen> createState() => _NewTicketScreenState();
}

class _NewTicketScreenState extends ConsumerState<NewTicketScreen> {
  final _subject = TextEditingController();
  final _body = TextEditingController();
  String _category = 'other';
  String _priority = 'normal';

  /// Empty means "not about one company".
  String? _company;
  PickedDocument? _file;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send(String company) async {
    if (_busy) return;
    if (_subject.text.trim().length < 3 || _body.text.trim().isEmpty) return setState(() => _error = context.l10n.ticketIncomplete);
    setState(() {
      _busy = true;
      _error = null;
    });
    final workspace = ref.read(workspaceProvider);
    String? id;
    await attempt(context, () async {
      id = (await workspace.post('/tickets', {
        'companyId': company,
        'subject': _subject.text.trim(),
        'body': _body.text.trim(),
        'category': _category,
        'priority': _priority,
      }))['id'] as String?;
    });
    if (!mounted) return;
    if (id == null) return setState(() => _busy = false);
    if (_file != null) await _sendFile(context, workspace, id!, _file!, null);
    if (!mounted) return;
    ref.invalidate(remoteProvider);
    context.go('/more/support/$id');
  }

  Widget _choice(String label, String value, List<DropdownMenuItem<String>> items, ValueChanged<String> set) => ApDropdown<String>(
    initialValue: value,
    isExpanded: true,
    icon: const Icon(TI.selector, size: 18),
    decoration: InputDecoration(labelText: label),
    items: items,
    onChanged: (v) => set(v ?? value),
  );

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final companies = ref.watch(companiesProvider).value ?? const <Company>[];
    final company = _company ?? ref.watch(currentCompanyProvider)?.id ?? '';
    return ApPage(
      title: l.newTicket,
      child: FormFrame(
        foot: FormFoot(
          main: ApButton(l.sendTicket, loading: _busy, onPressed: () => _send(company)),
          onCancel: () => context.go('/more/support'),
        ),
        children: [
          ApTextField(controller: _subject, maxLength: 160, decoration: InputDecoration(labelText: l.ticketSubject, counterText: '')),
          const SizedBox(height: AP.s3),
          _choice(l.ticketTopic, _category, [for (final c in _categories) DropdownMenuItem(value: c, child: Text(categoryText(l, c)))], (v) => _category = v),
          const SizedBox(height: AP.s3),
          _choice(l.ticketPriority, _priority, [for (final p in _priorities) DropdownMenuItem(value: p, child: Text(priorityText(l, p)))], (v) => _priority = v),
          if (companies.isNotEmpty) ...[
            const SizedBox(height: AP.s3),
            _choice(l.navCompany, company, [
              DropdownMenuItem(value: '', child: Text(l.noParticularCompany)),
              for (final c in companies) DropdownMenuItem(value: c.id, child: Text(c.name, overflow: TextOverflow.ellipsis)),
            ], (v) => _company = v),
          ],
          const SizedBox(height: AP.s3),
          ApTextField(controller: _body, minLines: 4, maxLines: 10, maxLength: 8000, decoration: InputDecoration(labelText: l.ticketBody, counterText: '', errorText: _error)),
          _Attach(_file, (f) => setState(() => _file = f)),
        ],
      ),
    );
  }
}

class TicketScreen extends ConsumerStatefulWidget {
  const TicketScreen(this.id, {super.key});
  final String id;
  @override
  ConsumerState<TicketScreen> createState() => _TicketScreenState();
}

class _TicketScreenState extends ConsumerState<TicketScreen> {
  final _reply = TextEditingController();
  PickedDocument? _file;
  bool _busy = false;
  int _score = 0;

  @override
  void dispose() {
    _reply.dispose();
    super.dispose();
  }

  Future<Json?> _act(Json body) async {
    setState(() => _busy = true);
    Json? done;
    await attempt(context, () async => done = await ref.read(workspaceProvider).post('/tickets/${widget.id}', body));
    if (mounted) setState(() => _busy = false);
    return done;
  }

  Future<void> _send() async {
    final words = _reply.text.trim();
    if (_busy || words.isEmpty) return;
    final done = await _act({'action': 'reply', 'body': words});
    if (done == null || !mounted) return;
    _reply.clear();
    final file = _file;
    setState(() => _file = null);
    if (file != null) await _sendFile(context, ref.read(workspaceProvider), widget.id, file, done['messageId'] as String?);
    if (mounted) ref.invalidate(remoteProvider);
  }

  Future<void> _change(Json body) async {
    if (await _act(body) != null && mounted) ref.invalidate(remoteProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ApPage(
      title: l.ticketTitle,
      child: Remote(
        '/tickets/${widget.id}',
        builder: (t, refresh) => ApScroll(
          maxWidth: 760,
          onRefresh: refresh,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AP.s2,
                children: [
                  Text('${t['subject']}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  ticketBadge(l, t['status']),
                ],
              ),
            ),
            Text(joined([t['number'], categoryText(l, '${t['category']}')]), style: _note),
            if (t['mergedInto'] != null) ...[const SizedBox(height: AP.s2), Text(l.ticketMerged('${t['mergedInto']}'), style: _note)],
            const SizedBox(height: AP.s3),
            for (final m in rowsOf(t['messages']))
              _Bubble(
                mine: m['mine'] == true,
                from: joined([m['mine'] == true ? l.you : (m['name'] ?? (m['from'] == 'customer' ? l.yourTeam : l.askviTeam)), dayText(context, m['at'])]),
                body: '${m['body']}',
              ),
            if (rowsOf(t['files']).isNotEmpty)
              CardList([
                for (final f in rowsOf(t['files']))
                  ApRow(title: '${f['name']}', icon: TI.attach, onTap: () => openFile(context, ref, '/tickets/files/${f['id']}')),
              ]),
            if (t['canReply'] == true) ...[
              const SizedBox(height: AP.s3),
              ApTextField(controller: _reply, minLines: 2, maxLines: 8, maxLength: 8000, decoration: InputDecoration(labelText: l.yourReply, counterText: '')),
              _Attach(_file, (f) => setState(() => _file = f)),
              const SizedBox(height: AP.s2),
              ApButton(l.sendReply, icon: TI.send, loading: _busy, onPressed: _send),
            ],
            if (t['canRate'] == true) ...[
              ApSectionTitle(l.rateTitle),
              Wrap(
                spacing: AP.s2,
                children: [
                  for (var n = 1; n <= 5; n++) ChoiceChip(label: Text('$n'), selected: _score == n, onSelected: (_) => setState(() => _score = n)),
                ],
              ),
              Text(l.rateScale, style: _note),
              const SizedBox(height: AP.s2),
              ApButton(
                l.sendRating,
                kind: BtnKind.secondary,
                onPressed: _score == 0 || _busy ? null : () => _change({'action': 'rate', 'score': _score}),
              ),
            ],
            const SizedBox(height: AP.s3),
            if (t['canReopen'] == true)
              ApButton(l.reopenTicket, kind: BtnKind.secondary, onPressed: _busy ? null : () => _change({'action': 'reopen'})),
            if (t['canClose'] == true)
              ApButton(l.closeTicket, kind: BtnKind.ghost, onPressed: _busy ? null : () => _change({'action': 'close'})),
          ],
        ),
      ),
    );
  }
}

/// One message: yours on the far side in dark, theirs on the near side in white.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.mine, required this.from, required this.body});
  final bool mine;
  final String from;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AP.s3),
    child: Column(
      crossAxisAlignment: mine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(from, style: _note),
        const SizedBox(height: AP.s1),
        FractionallySizedBox(
          widthFactor: .86,
          child: Align(
            alignment: mine ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(color: mine ? AP.ink : AP.card, borderRadius: BorderRadius.circular(22)),
              child: SelectionArea(
                child: Text(body, textDirection: viDirection(body), style: TextStyle(color: mine ? Colors.white : AP.t1, height: 1.4)),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
