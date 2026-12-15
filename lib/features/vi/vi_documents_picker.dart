import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/labels.dart' show documentLabel;
import '../workspace/parts.dart';
import '../workspace/workspace.dart';

typedef SavedDocument = ({String id, String name});

/// Groups for the filter chips. A document type that is in none of them is "Other".
const _groups = <String, Set<String>>{
  'licence': {'trade_licence', 'certificate_of_incorporation', 'establishment_card'},
  'ids': {'passport', 'emirates_id', 'visa'},
  'contracts': {'moa_aoa', 'corporate_shareholder_moa', 'lease_ejari', 'board_resolution', 'power_of_attorney', 'share_certificate'},
  'tax': {'vat_certificate', 'corporate_tax_certificate'},
};

String _groupOf(Object? type) => _groups.entries.where((g) => g.value.contains(type)).map((g) => g.key).firstOrNull ?? 'other';

/// "From your AskVi documents": the company's saved documents, newest first, with search and type chips.
/// Returns the chosen ones, or null when closed.
Future<List<SavedDocument>?> showViDocumentPicker(BuildContext context, String companyId) {
  return showApSheet<List<SavedDocument>>(
    context,
    title: context.l10n.viDocsTitle,
    builder: (sheet) => _Picker(companyId: companyId),
  );
}

class _Picker extends ConsumerStatefulWidget {
  const _Picker({required this.companyId});
  final String companyId;
  @override
  ConsumerState<_Picker> createState() => _PickerState();
}

class _PickerState extends ConsumerState<_Picker> {
  final _search = TextEditingController();
  String _group = 'all';
  final _chosen = <String, String>{};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final chips = <(String, String)>[('all', l.viDocsAll), ('licence', l.viDocsLicence), ('ids', l.viDocsIds), ('contracts', l.viDocsContracts), ('tax', l.viDocsTax), ('other', l.viDocsOther)];
    // Read directly (not through Remote): the shared loading view expands, which a sheet cannot hold.
    final loaded = ref.watch(remoteProvider('/companies/${widget.companyId}/documents'));
    final data = loaded.value;
    if (data == null) {
      return Padding(
        padding: const EdgeInsets.all(AP.s5),
        child: loaded.hasError
            ? Text(l.viDocsNone, textAlign: TextAlign.center, style: const TextStyle(color: AP.t2))
            : const Center(child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))),
      );
    }
    return Builder(
      builder: (context) {
        final q = _search.text.trim().toLowerCase();
        final all = rowsOf(data['documents']);
        final shown = all.where((d) {
          if (_group != 'all' && _groupOf(d['type']) != _group) return false;
          if (q.isEmpty) return true;
          return '${d['filename']} ${documentLabel(l, d['type'])}'.toLowerCase().contains(q);
        }).toList();
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(hintText: l.viDocsSearch, prefixIcon: const Icon(TI.search, size: 20)),
            ),
            const SizedBox(height: AP.s3),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (final (key, label) in chips)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: AP.s2),
                    child: ChoiceChip(label: Text(label), selected: _group == key, onSelected: (_) => setState(() => _group = key)),
                  ),
              ]),
            ),
            const SizedBox(height: AP.s3),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .45),
              child: shown.isEmpty
                  ? Padding(padding: const EdgeInsets.all(AP.s4), child: Text(l.viDocsNone, textAlign: TextAlign.center, style: const TextStyle(color: AP.t2)))
                  : ListView(
                      shrinkWrap: true,
                      children: [
                        for (final d in shown)
                          CheckboxListTile(
                            value: _chosen.containsKey('${d['id']}'),
                            onChanged: (on) => setState(() => on == true ? _chosen['${d['id']}'] = '${d['filename']}' : _chosen.remove('${d['id']}')),
                            controlAffinity: ListTileControlAffinity.trailing,
                            contentPadding: EdgeInsets.zero,
                            secondary: CircleAvatar(backgroundColor: AP.tint, child: Icon(TI.documents, size: 18, color: AP.mid)),
                            title: Text(documentLabel(l, d['type']), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5)),
                            subtitle: Text(
                              joined(['${d['filename']}', if (d['expiry'] != null) '${l.expiresOn} ${dayText(context, d['expiry'])}']),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: AP.t2, fontSize: 12.5),
                            ),
                          ),
                      ],
                    ),
            ),
            const SizedBox(height: AP.s3),
            ApButton(
              l.viDocsAttach(_chosen.length),
              icon: TI.attach,
              onPressed: _chosen.isEmpty ? null : () => Navigator.of(context).pop([for (final e in _chosen.entries) (id: e.key, name: e.value)]),
            ),
          ],
        );
      },
    );
  }
}
