import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../design/adaptive/states.dart' show describeError;
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/workspace.dart';
import '../support/upgrade.dart';
import 'vi_links.dart' show ViAppLink, openViLink, parseViLink;

/// One figure from a "Label: AED 1.00 · Label: AED 2.00" line.
typedef ViFigure = ({String label, String value});

/// Takes the figure lines out of an answer, the way the website turns them into tiles.
/// A line counts only when every part separated by " · " is "Label: AED amount" and there are at least two.
({List<ViFigure> figures, String rest}) splitFigures(String text) {
  final part = RegExp(r'^\s*\**([^:*]{1,48})\**:\s*\**(-?\s?AED\s?-?[\d,]+(?:\.\d+)?)\**\s*$');
  final figures = <ViFigure>[];
  final kept = <String>[];
  for (final line in text.split('\n')) {
    final parts = line.split(' · ');
    final matches = parts.map(part.firstMatch).toList();
    if (parts.length >= 2 && matches.every((m) => m != null)) {
      for (final m in matches) {
        figures.add((label: m!.group(1)!.trim(), value: m.group(2)!.replaceAll(RegExp(r'\s+'), ' ').trim()));
      }
    } else {
      kept.add(line);
    }
  }
  return (figures: figures, rest: kept.join('\n').trim());
}

/// Figure tiles, the last one (the main result) highlighted, as on the website.
class ViFigures extends StatelessWidget {
  const ViFigures(this.figures, {super.key});
  final List<ViFigure> figures;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AP.s2,
    runSpacing: AP.s2,
    children: [
      for (var i = 0; i < figures.length; i++)
        Container(
          constraints: const BoxConstraints(minWidth: 130),
          padding: const EdgeInsets.symmetric(horizontal: AP.s3, vertical: AP.s2),
          decoration: BoxDecoration(
            color: i == figures.length - 1 ? AP.tint : AP.canvas,
            borderRadius: BorderRadius.circular(AP.rSm),
            border: Border.all(color: i == figures.length - 1 ? AP.tint2 : AP.line),
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(figures[i].label, style: TextStyle(color: AP.t2, fontSize: 12)),
            const SizedBox(height: 2),
            Text(
              figures[i].value,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: figures[i].value.contains('-') ? AP.neg : AP.t1, fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          ]),
        ),
    ],
  );
}

/// A change Vi prepared. Nothing is saved until Approve, which runs it on the server with the same
/// checks as the website (plan limits, one approval per card, the card expires).
class ViApproveCard extends ConsumerStatefulWidget {
  const ViApproveCard({super.key, required this.card, required this.companyId, this.conversationId});
  final Map<String, dynamic> card;
  final String companyId;
  final String? conversationId;
  @override
  ConsumerState<ViApproveCard> createState() => _ViApproveCardState();
}

class _ViApproveCardState extends ConsumerState<ViApproveCard> {
  bool _busy = false;
  String? _done;
  String? _link;
  String? _error;
  bool _upgrade = false;

  Future<void> _approve() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final out = await ref.read(workspaceProvider).post('/chats/approve', {
        'companyId': widget.companyId,
        'token': widget.card['token'],
        'conversationId': ?widget.conversationId,
      }, wait: const Duration(seconds: 60));
      if (!mounted) return;
      setState(() {
        _done = '${out['message'] ?? ''}';
        _link = out['link'] as String?;
      });
      // A new or posted invoice opens straight away, as the person expects after Approve.
      final opened = parseViLink(_link);
      if (opened is ViAppLink && opened.route.startsWith('/books/invoices/') && opened.route != '/books/invoices/new') {
        await openViLink(context, ref, _link, companyId: widget.companyId);
      }
    } catch (e) {
      if (!mounted) return;
      final text = e is ApiException && e.code != null && e.code!.contains(' ') ? e.code! : describeError(context.l10n, e).$1;
      setState(() {
        _error = text;
        _upgrade = e is ApiException && e.needsUpgrade;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final rows = (widget.card['rows'] as List? ?? const []).whereType<List>().map((r) => ('${r.isNotEmpty ? r[0] : ''}', '${r.length > 1 ? r[1] : ''}')).toList();
    return Container(
      margin: const EdgeInsets.only(top: AP.s2),
      padding: const EdgeInsets.all(AP.s4),
      decoration: BoxDecoration(color: AP.canvas, borderRadius: BorderRadius.circular(AP.rLg), border: Border.all(color: _done != null ? AP.posBg : AP.tint2)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${widget.card['title'] ?? ''}', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700)),
          const SizedBox(height: AP.s2),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 2, child: Text(label, style: TextStyle(color: AP.t2, fontSize: 13))),
                const SizedBox(width: AP.s2),
                Expanded(flex: 3, child: Text(value, style: const TextStyle(fontSize: 13.5))),
              ]),
            ),
          if ('${widget.card['note'] ?? ''}'.isNotEmpty) ...[
            const SizedBox(height: AP.s2),
            Text('${widget.card['note']}', style: TextStyle(color: AP.t3, fontSize: 12.5, height: 1.4)),
          ],
          const SizedBox(height: AP.s3),
          if (_done != null) ...[
            Row(children: [
              Icon(TI.checkCircle, color: AP.pos, size: 18),
              const SizedBox(width: AP.s2),
              Expanded(child: Text(_done!, style: TextStyle(color: AP.pos, fontWeight: FontWeight.w600))),
            ]),
            if (_link != null && _link!.isNotEmpty)
              TextButton(onPressed: () => openViLink(context, ref, _link, companyId: widget.companyId), child: Text(l.open)),
          ] else ...[
            if (_error != null) Padding(padding: const EdgeInsets.only(bottom: AP.s2), child: Text(_error!, style: TextStyle(color: AP.neg, fontSize: 13))),
            if (_upgrade) Padding(padding: const EdgeInsets.only(bottom: AP.s2), child: ApButton(l.upgradePlan, kind: BtnKind.amber, onPressed: () => showUpgrade(context))),
            ApButton(l.viApprove, icon: TI.check, loading: _busy, onPressed: _approve),
          ],
        ],
      ),
    );
  }
}
