import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/chrome.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../books/forms.dart' show confirmFirst;
import '../company/companies.dart';
import 'parts.dart';
import 'providers.dart';
import 'workspace.dart';

/// Recorded deadlines across every company, the urgent ones first.
class ComplianceScreen extends ConsumerWidget {
  const ComplianceScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    // The website's Reminders read: which of these dates the owner may mark as renewed.
    final reminders = ref.watch(remoteProvider('/reminders')).value;
    final byDate = <String, Json>{
      for (final r in rowsOf(reminders?['items'])) '${r['companyId']}|${r['kind']}|${r['dueDate']}': r,
    };
    Widget row(Json r) {
      final match = byDate['${r['companyId']}|${r['kind']}|${r['dueDate']}'];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [DeadlineRow(r), if (match != null) ReminderActions(match)],
      );
    }

    final company = ref.watch(currentCompanyProvider);
    final phone = ScreenSize.of(context) == ScreenSize.phone;
    Widget list(List<Widget> rows) => phone
        ? OutlineCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, r) in rows.indexed) ...[if (i > 0) Divider(height: 1, color: AP.line), r],
              ],
            ),
          )
        : CardList(rows);

    return ApPage(
      title: l.navCompliance,
      child: Remote(
        '/home',
        builder: (data, refresh) {
          final rows = rowsOf(data['attention'])..sort((a, b) => (a['days'] as int? ?? 9999).compareTo(b['days'] as int? ?? 9999));
          final later = rows.where((r) => r['band'] == 'upcoming' || r['band'] == 'next').toList();
          final now = rows.where((r) => !later.contains(r)).toList();
          final partial = data['partial'] == true;
          return ApScroll(
            maxWidth: 860,
            onRefresh: () async {
              ref.invalidate(remoteProvider);
              await refresh();
            },
            children: [
              // On a phone the header already names the page.
              if (!phone) ApHero(script: l.handCompliance, title: l.navCompliance, sub: l.compSub),
              const SizedBox(height: AP.s2),
              if (partial) Text(l.partialData, style: TextStyle(color: AP.warn)),
              if (rows.isEmpty && !partial) ApMessage(title: l.allClear, body: l.allClearBody, icon: TI.checkCircle),
              if (now.isNotEmpty) ...[ApSectionTitle(l.needsAction), list([for (final r in now) row(r)])],
              if (later.isNotEmpty) ...[ApSectionTitle(l.upcoming), list([for (final r in later) row(r)])],
              if (company != null) MyProviders(company),
              // Room for the + over the end of the page.
              if (phone) const SizedBox(height: 56),
            ],
          );
        },
      ),
    );
  }
}

/// Under one date from GET /reminders: "I have already renewed" for an owner (licence, card,
/// passport, visa, Emirates ID; never a VAT return), or the note that reminders are paused.
class ReminderActions extends ConsumerStatefulWidget {
  const ReminderActions(this.item, {super.key, this.showHelp = false});
  final Json item;

  /// Also offer "Ask your provider for a quote".
  final bool showHelp;
  @override
  ConsumerState<ReminderActions> createState() => _ReminderActionsState();
}

class _ReminderActionsState extends ConsumerState<ReminderActions> {
  bool _busy = false;

  Future<void> _renewed() async {
    final l = context.l10n;
    final sure = await confirmFirst(context, title: l.compRenewedTitle, body: l.compRenewedBody, action: l.compRenewed);
    if (!sure || !mounted) return;
    setState(() => _busy = true);
    final done = await attempt(context, () => ref.read(workspaceProvider).post('/reminders/${widget.item['id']}/renewed', const {}));
    if (!mounted) return;
    setState(() => _busy = false);
    if (done) {
      ref.invalidate(remoteProvider('/reminders'));
      toast(context, l.saved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final item = widget.item;
    if (item['paused'] == true) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(AP.s4, 0, AP.s4, AP.s3),
        child: Text(l.compPausedNote, style: TextStyle(fontSize: 12.5, color: AP.t2)),
      );
    }
    final renew = item['canMarkRenewed'] == true;
    if (!renew && !widget.showHelp) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(AP.s4, 0, AP.s4, AP.s3),
      child: Wrap(
        spacing: AP.s2,
        runSpacing: AP.s2,
        children: [
          if (renew) ApButton(l.compRenewed, kind: ScreenSize.of(context) == ScreenSize.phone ? BtnKind.ghost : BtnKind.secondary, block: false, loading: _busy, icon: TI.check, onPressed: _renewed),
          if (widget.showHelp)
            ApButton(
              l.compAskHelp,
              kind: BtnKind.ghost,
              block: false,
              onPressed: () {
                ref.read(selectedCompanyIdProvider.notifier).select('${item['companyId']}');
                final company = ref.read(currentCompanyProvider);
                if (company != null) startRequest(context, ref, company);
              },
            ),
        ],
      ),
    );
  }
}
