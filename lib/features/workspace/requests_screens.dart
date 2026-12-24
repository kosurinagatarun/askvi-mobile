import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/search_list.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import 'labels.dart';
import 'parts.dart';
import 'providers.dart';
import 'workspace.dart';

/// A request to the firm that looks after this company on AskVi. Everyone else: startRequest.
Future<void> showNewRequest(BuildContext context, WidgetRef ref, Company company) async {
  final id = await showApSheet<String>(context, title: context.l10n.newRequest, builder: (_) => _NewRequest(company));
  if (id == null || !context.mounted) return;
  ref.invalidate(remoteProvider('/requests'));
  context.go('/company/requests/$id');
}

class RequestsScreen extends ConsumerWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final company = ref.watch(currentCompanyProvider);
    final quotes = company == null ? const <Json>[] : rowsOf(ref.watch(remoteProvider(providersPath(company.id))).value?['requests']);
    return ApPage(
      title: l.navRequests,
      child: Remote(
        '/requests',
        builder: (data, refresh) {
          final requests = rowsOf(data['requests']);
          return ApScroll(
            maxWidth: 860,
            onRefresh: () async {
              ref.invalidate(remoteProvider);
              await refresh();
            },
            children: [
              if (company != null) ...[
                ApButton(l.newRequest, icon: TI.plus, onPressed: () => startRequest(context, ref, company)),
                const SizedBox(height: AP.s4),
                if (quotes.isNotEmpty) ProviderQuotes(company, quotes),
                if (quotes.isNotEmpty && requests.isNotEmpty) const SizedBox(height: AP.s4),
              ],
              if (requests.isEmpty && quotes.isNotEmpty)
                const SizedBox.shrink()
              else if (requests.isEmpty)
                ApMessage(title: l.noRequests, body: l.noRequestsBody, icon: TI.requests)
              else
                SearchList(
                  rows: requests,
                  text: (r) => '${r['title']} ${r['companyName'] ?? ''} ${r['number'] ?? ''}',
                  filters: [
                    (l.open, (r) => r['status'] != 'completed' && r['status'] != 'cancelled'),
                    (l.statusCompleted, (r) => r['status'] == 'completed'),
                  ],
                  builder: (shown) => CardList([
                  for (final r in shown)
                    ApRow(
                      title: '${r['title']}',
                      subtitle: joined([r['companyName'], r['number'], dayText(context, r['createdAt'])]),
                      icon: TI.requests,
                      trailing: statusBadge(l, r['status']),
                      onTap: () => context.go('/company/requests/${r['id']}'),
                    ),
                ]),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _NewRequest extends ConsumerStatefulWidget {
  const _NewRequest(this.company);
  final Company company;
  @override
  ConsumerState<_NewRequest> createState() => _NewRequestState();
}

class _NewRequestState extends ConsumerState<_NewRequest> {
  final _words = TextEditingController();
  String _type = requestTypes.first;
  bool _busy = false;

  @override
  void dispose() {
    _words.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final words = _words.text.trim();
    if (words.isEmpty || _busy) return;
    setState(() => _busy = true);
    String? id;
    await attempt(context, () async {
      id = (await ref.read(workspaceProvider).post('/requests', {'companyId': widget.company.id, 'type': _type, 'words': words}))['requestId']
          as String?;
    });
    if (!mounted) return;
    if (id != null) return Navigator.of(context).pop(id);
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      // Keeps the button above the keyboard in the phone sheet.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.company.name, style: TextStyle(color: AP.t2)),
          const SizedBox(height: AP.s3),
          ApDropdown<String>(
            initialValue: _type,
            isExpanded: true,
            icon: const Icon(TI.selector, size: 18),
            decoration: InputDecoration(labelText: l.requestKind),
            items: [for (final t in requestTypes) DropdownMenuItem(value: t, child: Text(requestTypeLabel(l, t)))],
            onChanged: (value) => _type = value ?? _type,
          ),
          const SizedBox(height: AP.s3),
          ApTextField(
            controller: _words,
            minLines: 3,
            maxLines: 6,
            maxLength: 4000,
            decoration: InputDecoration(labelText: l.describeNeed, alignLabelWithHint: true),
          ),
          const SizedBox(height: AP.s2),
          FormFoot(main: ApButton(l.sendRequest, icon: TI.check, loading: _busy, onPressed: _send)),
        ],
      ),
    );
  }
}

bool _waiting(Json item) => item['status'] == 'requested' || item['status'] == 'needs_correction';

class RequestScreen extends ConsumerWidget {
  const RequestScreen(this.id, {super.key});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ApPage(
      title: l.navRequests,
      child: Remote(
        '/requests/$id',
        builder: (data, refresh) {
          final items = rowsOf(data['items']);
          final updates = rowsOf(data['updates']);
          final files = rowsOf(data['files']);
          Widget words(String text, {String? under}) => Padding(
            padding: const EdgeInsets.all(AP.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: const TextStyle(height: 1.5)),
                if (under != null) Text(under, style: TextStyle(fontSize: 12, color: AP.t3)),
              ],
            ),
          );
          return ApScroll(
            maxWidth: 720,
            onRefresh: refresh,
            children: [
              Text('${data['title']}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: AP.s2),
              Wrap(
                spacing: AP.s2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  statusBadge(l, data['status']),
                  Text(joined([data['number'], data['provider']]), style: TextStyle(fontSize: 12.5, color: AP.t2)),
                ],
              ),
              ApSectionTitle(l.youAsked),
              CardList([words('${data['asked']}')]),
              if (items.isNotEmpty) ...[
                ApSectionTitle(l.neededFromYou),
                CardList([
                  for (final item in items)
                    ApRow(
                      title: '${item['label']}',
                      subtitle: _waiting(item) ? l.tapToAnswer : '${item['response'] ?? item['filename'] ?? l.answered}',
                      icon: item['type'] == 'document' ? TI.documents : TI.help,
                      trailing: _waiting(item) ? ApBadge(l.waitingLabel, kind: BadgeKind.warn) : Icon(TI.checkCircle, size: 20, color: AP.pos),
                      onTap: _waiting(item)
                          ? () => showApSheet<void>(context, title: '${item['label']}', builder: (_) => _Item(id, '${data['companyId']}', item))
                          : null,
                    ),
                ]),
              ],
              if (updates.isNotEmpty) ...[
                ApSectionTitle(l.updates),
                CardList([for (final u in updates.reversed) words('${u['body']}', under: dayText(context, u['at']))]),
              ],
              if (files.isNotEmpty) ...[
                ApSectionTitle(l.files),
                CardList([
                  for (final f in files)
                    ApRow(title: '${f['name']}', icon: TI.documents, onTap: () => openFile(context, ref, '/requests/$id/files/${f['id']}')),
                ]),
              ],
              const SizedBox(height: AP.s6),
            ],
          );
        },
      ),
    );
  }
}

/// One thing the advisor asked for: a written answer, or a document already uploaded.
class _Item extends ConsumerStatefulWidget {
  const _Item(this.requestId, this.companyId, this.item);
  final String requestId;
  final String companyId;
  final Json item;
  @override
  ConsumerState<_Item> createState() => _ItemState();
}

class _ItemState extends ConsumerState<_Item> {
  final _answer = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _send(Json body) async {
    if (_busy) return;
    final l = context.l10n;
    setState(() => _busy = true);
    final sent = await attempt(
      context,
      () => ref.read(workspaceProvider).post('/requests/${widget.requestId}/items/${widget.item['id']}', body),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (sent) {
      toast(context, l.answered);
      ref.invalidate(remoteProvider('/requests/${widget.requestId}'));
      Navigator.of(context).maybePop();
    }
  }

  Future<void> _chooseDocument() async {
    final l = context.l10n;
    final path = '/companies/${widget.companyId}/documents';
    final id = await showApSheet<String>(
      context,
      title: l.chooseDocument,
      builder: (sheet) => SizedBox(
        height: 320,
        child: Remote(
          path,
          builder: (data, _) {
            final documents = rowsOf(data['documents']);
            if (documents.isEmpty) return ApMessage(title: l.noDocuments, icon: TI.documents);
            return ListView(
              children: [
                for (final d in documents)
                  ApRow(title: documentLabel(l, d['type']), subtitle: '${d['filename']}', onTap: () => Navigator.of(sheet).pop('${d['id']}')),
              ],
            );
          },
        ),
      ),
    );
    if (id != null && mounted) await _send({'documentId': id});
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final item = widget.item;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item['description'] case final String text when text.isNotEmpty) ...[
          Text(text, style: TextStyle(color: AP.t2, fontSize: 13.5)),
          const SizedBox(height: AP.s3),
        ],
        if (item['type'] == 'document')
          ApButton(l.chooseDocument, icon: TI.documents, loading: _busy, onPressed: _chooseDocument)
        else ...[
          ApTextField(controller: _answer, minLines: 1, maxLines: 4, decoration: InputDecoration(labelText: l.yourAnswer)),
          const SizedBox(height: AP.s3),
          ApButton(
            l.sendAnswer,
            icon: TI.check,
            loading: _busy,
            onPressed: () {
              if (_answer.text.trim().isNotEmpty) _send({'text': _answer.text.trim()});
            },
          ),
        ],
      ],
    );
  }
}
