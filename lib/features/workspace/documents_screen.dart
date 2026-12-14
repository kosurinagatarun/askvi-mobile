import 'package:flutter/material.dart';
import '../books/forms.dart' show SheetForm, isoDay;
import '../../design/adaptive/date_sheet.dart';
import '../books/sales_actions.dart' show fileSaverProvider, fileSharerProvider;
import '../books/forms.dart' show confirmFirst;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/intake.dart';
import 'labels.dart';
import 'parts.dart';
import 'workspace.dart';

class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});
  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsState();
}

class _DocumentsState extends ConsumerState<DocumentsScreen> {
  bool _uploading = false;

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
                trailing: const Icon(TI.check, size: 18, color: AP.mid),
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
            ApButton(l.upload, onPressed: () => Navigator.of(sheet).pop(true)),
          ],
        ),
      ),
    );
    if (send != true || !mounted) return;
    await attempt(context, () async {
      setState(() => _uploading = true);
      await ref.read(workspaceProvider).upload(companyId, type, document!, expiry: expiry == null ? null : isoDay(expiry!));
      if (!mounted) return;
      ref.invalidate(remoteProvider('/companies/$companyId/documents'));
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
    if (choice == 'download') await downloadFile(context, ref, path, '${document['filename']}', ref.read(fileSaverProvider));
    if (choice == 'share') await downloadFile(context, ref, path, '${document['filename']}', ref.read(fileSharerProvider), toastSaved: false);
    if (choice == 'rename' && mounted) {
      final name = TextEditingController(text: '${document['filename']}');
      final next = await showApSheet<String>(
        context,
        title: l.renameTitle,
        builder: (sheet) => SheetForm(children: [
          ApTextField(controller: name, autofocus: true, decoration: InputDecoration(labelText: l.fileName)),
          ApButton(l.save, onPressed: () => Navigator.of(sheet).pop(name.text.trim())),
        ]),
      );
      name.dispose();
      if (next != null && next.isNotEmpty && next != '${document['filename']}' && mounted) {
        if (await attempt(context, () => ref.read(workspaceProvider).patch(path, {'filename': next})) && mounted) {
          ref.invalidate(remoteProvider('/companies/$companyId/documents'));
        }
      }
    }
    if (choice != 'delete' || !mounted) return;
    final sure = await confirmFirst(context, title: l.deleteTitle, body: l.deleteBody('${document['filename']}'), action: l.delete, danger: true);
    if (!sure || !mounted) return;
    if (await attempt(context, () => ref.read(workspaceProvider).delete(path)) && mounted) {
      ref.invalidate(remoteProvider('/companies/$companyId/documents'));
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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_uploading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: Remote(
                '/companies/${company.id}/documents',
                builder: (data, refresh) {
                  final documents = rowsOf(data['documents']);
                  return ApScroll(
                    maxWidth: 860,
                    onRefresh: refresh,
                    children: [
                      if (canEdit) ...[
                        ApButton(l.uploadDocument, icon: TI.upload, loading: _uploading, onPressed: () => _upload(company.id)),
                        const SizedBox(height: AP.s4),
                      ],
                      if (documents.isEmpty)
                        ApMessage(title: l.noDocuments, body: l.noDocumentsBody, icon: TI.documents)
                      else
                        CardList([
                          for (final d in documents)
                            ApRow(
                              title: documentLabel(l, d['type']),
                              subtitle: joined([d['filename'], dayText(context, d['createdAt']), if (d['expiry'] != null) '${l.expiresOn} ${dayText(context, d['expiry'])}']),
                              icon: TI.documents,
                              trailing: const Icon(TI.more, size: 20, color: AP.t3),
                              onTap: () => _choose(company.id, d, canEdit),
                            ),
                        ]),
                      if (data['hasMore'] == true)
                        Padding(
                          padding: const EdgeInsets.only(top: AP.s3),
                          child: Text(l.moreOnWeb, style: const TextStyle(color: AP.t2, fontSize: 12.5)),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
