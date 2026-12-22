import 'package:go_router/go_router.dart';
import '../vi/vi_agents.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../books/forms.dart' show SheetForm, isoDay;
import '../../design/adaptive/date_sheet.dart';
import '../books/sales_actions.dart' show fileSaverProvider, fileSharerProvider;
import '../books/forms.dart' show confirmFirst;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import '../company/intake.dart';
import 'labels.dart';
import 'parts.dart';
import 'workspace.dart';

/// One page of a company's documents (50, newest first), optionally only those whose file name has [q].
String documentsPath(String companyId, {String q = '', int offset = 0}) {
  final params = {if (q.isNotEmpty) 'q': q, if (offset > 0) 'offset': '$offset'};
  return params.isEmpty ? '/companies/$companyId/documents' : '/companies/$companyId/documents?${Uri(queryParameters: params).query}';
}

const _pageSize = 50;

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});
  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsState();
}

class _DocumentsState extends ConsumerState<DocumentsScreen> {
  bool _uploading = false;

  /// Every company's documents in one list, like the website's Documents page.
  bool _all = false;

  /// The search in file names, and how many pages of 50 are shown.
  final _search = TextEditingController();
  String _query = '';
  int _pages = 1;
  Timer? _typing;

  @override
  void dispose() {
    _typing?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _find(String text) {
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 350), () {
      if (!mounted || text.trim() == _query) return;
      setState(() {
        _query = text.trim();
        _pages = 1;
      });
    });
  }

  /// Every page and search of this company's list is read again.
  void _reload(String companyId) => ref.invalidate(remoteProvider);

  Future<void> _upload(String companyId) async {
    final l = context.l10n;
    final picker = ref.read(licencePickerProvider);
    final source = await showApSheet<Future<PickedDocument?> Function()>(
      window: true,
      context,
      title: l.uploadDocument,
      builder: (sheet) => SheetMenu([
        if (picker.hasCamera) ApRow(title: l.scanCamera, icon: TI.camera, onTap: () => Navigator.of(sheet).pop(picker.camera)),
        ApRow(title: l.scanFile, subtitle: l.scanFileBody, icon: TI.upload, onTap: () => Navigator.of(sheet).pop(picker.file)),
      ]),
    );
    if (source == null || !mounted) return;
    PickedDocument? document;
    await attempt(context, () async => document = await source());
    if (document == null || !mounted) return;
    if (document!.bytes.length > scanMaxBytes) {
      toast(context, l.scanTooLarge);
      return;
    }
    // The file is chosen: say what kind it is, then send it.
    var type = uploadTypes.first;
    DateTime? expiry;
    final send = await showApSheet<bool>(
      window: true,
      context,
      title: l.uploadDocument,
      builder: (sheet) => StatefulBuilder(
        builder: (sheet, update) => SheetForm(
          children: [
            ApCard(
              padding: EdgeInsets.zero,
              child: ApRow(
                title: document!.name,
                subtitle: l.fileSize(((document!.bytes.length / 1024 / 1024) * 10).round() / 10),
                icon: TI.documents,
                trailing: Icon(TI.check, size: 18, color: AP.link),
              ),
            ),
            ApDropdown<String>(
              initialValue: type,
              isExpanded: true,
              icon: const Icon(TI.selector, size: 18),
              decoration: InputDecoration(labelText: l.documentType),
              items: [for (final t in uploadTypes) DropdownMenuItem(value: t, child: Text(documentLabel(l, t)))],
              onChanged: (value) => update(() => type = value ?? type),
            ),
            // Optional: AskVi reminds you before it expires.
            InkWell(
              onTap: () async {
                final picked = await showApDatePicker(context: sheet, initialDate: expiry ?? DateTime.now().add(const Duration(days: 365)), firstDate: DateTime.now(), lastDate: DateTime(DateTime.now().year + 30));
                if (picked != null) update(() => expiry = picked);
              },
              child: InputDecorator(
                decoration: InputDecoration(labelText: l.expiryOptional, suffixIcon: const Icon(TI.calendar, size: 20)),
                child: Text(expiry == null ? '' : dayText(sheet, isoDay(expiry!))),
              ),
            ),
      ],
      foot: FormFoot(main: ApButton(l.upload, onPressed: () => Navigator.of(sheet).pop(true))),
        ),
      ),
    );
    if (send != true || !mounted) return;
    await attempt(context, () async {
      setState(() => _uploading = true);
      await ref.read(workspaceProvider).upload(companyId, type, document!, expiry: expiry == null ? null : isoDay(expiry!));
      if (!mounted) return;
      _reload(companyId);
      toast(context, l.uploaded);
    });
    if (mounted) setState(() => _uploading = false);
  }

  Future<void> _choose(String companyId, Json document, bool canEdit) async {
    final l = context.l10n;
    final path = '/companies/$companyId/documents/${document['id']}';
    final choice = await showApSheet<String>(
      window: true,
      context,
      title: '${document['filename']}',
      builder: (sheet) => SheetMenu(
        [
          ApRow(title: l.viewLabel, icon: TI.eye, onTap: () => Navigator.of(sheet).pop('open')),
          ApRow(title: l.downloadLabel, icon: TI.download, onTap: () => Navigator.of(sheet).pop('download')),
          ApRow(title: l.shareLabel, icon: TI.send, onTap: () => Navigator.of(sheet).pop('share')),
          if (canEdit) ApRow(title: l.renameLabel, icon: TI.pencil, onTap: () => Navigator.of(sheet).pop('rename')),
          if (canEdit) ApRow(title: l.delete, icon: TI.trash, danger: true, onTap: () => Navigator.of(sheet).pop('delete')),
        ],
      ),
    );
    if (!mounted) return;
    if (choice == 'open') await openFile(context, ref, path);
    if (choice == 'download' && mounted) await downloadFile(context, ref, path, '${document['filename']}', ref.read(fileSaverProvider));
    if (choice == 'share' && mounted) await downloadFile(context, ref, path, '${document['filename']}', ref.read(fileSharerProvider), toastSaved: false);
    if (choice == 'rename' && mounted) {
      final name = TextEditingController(text: '${document['filename']}');
      final next = await showApSheet<String>(
        context,
        title: l.renameTitle,
        builder: (sheet) => SheetForm(children: [
          ApTextField(controller: name, autofocus: true, decoration: InputDecoration(labelText: l.fileName)),
      ],
      foot: FormFoot(main: ApButton(l.save, onPressed: () => Navigator.of(sheet).pop(name.text.trim()))),
),
      );
      name.dispose();
      if (next != null && next.isNotEmpty && next != '${document['filename']}' && mounted) {
        if (await attempt(context, () => ref.read(workspaceProvider).patch(path, {'filename': next})) && mounted) {
          _reload(companyId);
        }
      }
    }
    if (choice != 'delete' || !mounted) return;
    final sure = await confirmFirst(context, title: l.deleteTitle, body: l.deleteBody('${document['filename']}'), action: l.delete, danger: true);
    if (!sure || !mounted) return;
    if (await attempt(context, () => ref.read(workspaceProvider).delete(path)) && mounted) {
      _reload(companyId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return CompanyPage(
      title: l.navDocuments,
      body: (company) {
        // Only the owner may upload or delete; the server checks again.
        final canEdit = ref.watch(remoteProvider('/companies/${company.id}')).value?['canEdit'] == true;
        final companies = ref.watch(companiesProvider).value ?? const <Company>[];
        final switcher = companies.length > 1
            ? Padding(
                padding: EdgeInsets.fromLTRB(pageGutter(context), AP.s3, pageGutter(context), 0),
                child: SegmentedButton<bool>(
                  segments: [ButtonSegment(value: false, label: Text(l.docThisCompany)), ButtonSegment(value: true, label: Text(l.docAllCompanies))],
                  selected: {_all},
                  onSelectionChanged: (v) => setState(() => _all = v.first),
                ),
              )
            : null;
        if (_all && switcher != null) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              switcher,
              Expanded(
                child: ApScroll(
                  maxWidth: 860,
                  onRefresh: () async {
                    for (final c in companies) {
                      ref.invalidate(remoteProvider('/companies/${c.id}/documents'));
                    }
                  },
                  children: [
                    for (final c in companies)
                      _CompanyDocuments(
                        company: c,
                        onChoose: (d) => _choose(c.id, d, false),
                        onAll: () {
                          ref.read(selectedCompanyIdProvider.notifier).select(c.id);
                          setState(() {
                            _all = false;
                            _pages = 1;
                          });
                        },
                      ),
                  ],
                ),
              ),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?switcher,
            if (_uploading) const LinearProgressIndicator(minHeight: 2),
            Expanded(child: _pagedList(company, canEdit)),
          ],
        );
      },
    );
  }

  /// The pages loaded so far, a search, and "Show more" while there are more.
  Widget _pagedList(Company company, bool canEdit) {
    final l = context.l10n;
    final pages = [for (var i = 0; i < _pages; i++) ref.watch(remoteProvider(documentsPath(company.id, q: _query, offset: i * _pageSize)))];
    final first = pages.first;
    if (first.hasError && !first.isLoading && first.value == null) {
      return ApAsync<Json>(value: first, onRetry: () => _reload(company.id), data: (_) => const SizedBox.shrink());
    }
    final documents = [for (final page in pages) ...rowsOf(page.value?['documents'])];
    final last = pages.last;
    final loading = pages.any((page) => page.isLoading && page.value == null);
    final total = (first.value?['total'] as num?)?.toInt();
    return ApScroll(
      maxWidth: 860,
      onRefresh: () async => _reload(company.id),
      children: [
        _NextDate(company.id),
        if (canEdit) ...[
          ApButton(l.uploadDocument, icon: TI.upload, loading: _uploading, onPressed: () => _upload(company.id)),
          const SizedBox(height: AP.s4),
        ],
        ApTextField(
          controller: _search,
          onChanged: _find,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(labelText: l.docSearch, prefixIcon: const Icon(TI.search, size: 18)),
        ),
        const SizedBox(height: AP.s3),
        if (documents.isEmpty && loading)
          const ApLoading()
        else if (documents.isEmpty)
          _query.isEmpty ? ApMessage(title: l.noDocuments, body: l.noDocumentsBody, icon: TI.documents) : ApMessage(title: l.docNoMatch(_query), icon: TI.search)
        else
          CardList([
            for (final d in documents)
              ApRow(
                title: documentLabel(l, d['type']),
                subtitle: joined([d['filename'], dayText(context, d['createdAt']), if (d['expiry'] != null) '${l.expiresOn} ${dayText(context, d['expiry'])}']),
                icon: TI.documents,
                trailing: Icon(TI.more, size: 20, color: AP.t3),
                onTap: () => _choose(company.id, d, canEdit),
              ),
          ]),
        if (total != null && documents.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: AP.s3),
            child: Text(l.docShowing(documents.length, total), style: TextStyle(color: AP.t2, fontSize: 12.5)),
          ),
        if (last.value?['hasMore'] == true || (loading && _pages > 1)) ...[
          const SizedBox(height: AP.s2),
          ApButton(l.docShowMore, icon: TI.chevronDown, kind: BtnKind.secondary, loading: loading, onPressed: () => setState(() => _pages++)),
        ],
      ],
    );
  }
}

/// The company's next date from real records, or nothing.
class _NextDate extends ConsumerWidget {
  const _NextDate(this.companyId);
  final String companyId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final home = ref.watch(remoteProvider('/home?companyId=$companyId')).value;
    final next = rowsOf(home?['attention']).where((r) => r['companyId'] == companyId && r['days'] is num && (r['days'] as num) >= 0).firstOrNull;
    if (next == null) return const SizedBox.shrink();
    final days = (next['days'] as num).toInt();
    return Padding(
      padding: const EdgeInsets.only(bottom: AP.s3),
      child: ApCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const ViAgentFace(ViAgent.sarah, size: 42),
                const SizedBox(width: AP.s3),
                Expanded(child: Text(l.nextDate, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600))),
              ],
            ),
            const SizedBox(height: AP.s3),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('$days', style: const TextStyle(fontSize: 46, height: 1, fontWeight: FontWeight.w600, letterSpacing: -2)),
                const SizedBox(width: AP.s3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.daysUntil, style: TextStyle(fontSize: 12.5, color: AP.t3)),
                      Text(deadlineLabel(l, next['kind'], next['title']), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AP.s3),
            ExcludeSemantics(child: LinearProgressIndicator(value: (1 - days / 60).clamp(.05, 1), minHeight: 6, color: AP.amber, backgroundColor: AP.surf3, borderRadius: BorderRadius.circular(6))),
            const SizedBox(height: AP.s3),
            ApButton(l.seeDates, kind: BtnKind.secondary, onPressed: () => context.go('/company/compliance')),
          ],
        ),
      ),
    );
  }
}

/// One company's documents inside the all-companies list (view, download and share only).
class _CompanyDocuments extends ConsumerWidget {
  const _CompanyDocuments({required this.company, required this.onChoose, required this.onAll});
  final Company company;
  final void Function(Json document) onChoose;

  /// Opens this company's own list, with search and every page.
  final VoidCallback onAll;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final value = ref.watch(remoteProvider('/companies/${company.id}/documents'));
    final data = value.value;
    final documents = rowsOf(data?['documents']);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApSectionTitle(company.name),
        if (data == null && value.hasError && !value.isLoading)
          ApCard(
            child: ApRow(
              title: describeError(l, value.error!).$1,
              subtitle: l.retry,
              icon: TI.refresh,
              onTap: () => ref.invalidate(remoteProvider('/companies/${company.id}/documents')),
            ),
          )
        else if (data == null)
          const ApLoading()
        else if (documents.isEmpty)
          ApCard(child: ApRow(title: l.noDocuments, icon: TI.documents))
        else
          CardList([
            for (final d in documents)
              ApRow(
                title: documentLabel(l, d['type']),
                subtitle: joined([d['filename'], dayText(context, d['createdAt']), if (d['expiry'] != null) '${l.expiresOn} ${dayText(context, d['expiry'])}']),
                icon: TI.documents,
                trailing: Icon(TI.more, size: 20, color: AP.t3),
                onTap: () => onChoose(d),
              ),
          ]),
        if (data?['hasMore'] == true)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ApButton(l.docSeeAll(data?['total'] as num? ?? 0), icon: TI.chevronForward, kind: BtnKind.ghost, onPressed: onAll),
          ),
      ],
    );
  }
}
