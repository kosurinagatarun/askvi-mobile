import 'package:flutter/material.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/chrome.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import 'parts.dart';
import 'workspace.dart';

/// Recorded deadlines across every company, the urgent ones first.
class ComplianceScreen extends StatelessWidget {
  const ComplianceScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ApPage(
      title: l.navCompliance,
      child: Remote(
        '/home',
        builder: (data, refresh) {
          final rows = rowsOf(data['attention'])..sort((a, b) => (a['days'] as int? ?? 9999).compareTo(b['days'] as int? ?? 9999));
          final later = rows.where((r) => r['band'] == 'upcoming' || r['band'] == 'next').toList();
          final now = rows.where((r) => !later.contains(r)).toList();
          final partial = data['partial'] == true;
          if (rows.isEmpty && !partial) return ApMessage(title: l.allClear, body: l.allClearBody, icon: TI.checkCircle);
          return ApScroll(
            maxWidth: 860,
            onRefresh: refresh,
            children: [
              ApHero(script: l.handCompliance, title: l.navCompliance, sub: l.compSub),
              const SizedBox(height: AP.s2),
              if (partial) Text(l.partialData, style: const TextStyle(color: AP.warn)),
              if (now.isNotEmpty) ...[ApSectionTitle(l.needsAction), CardList([for (final r in now) DeadlineRow(r)])],
              if (later.isNotEmpty) ...[ApSectionTitle(l.upcoming), CardList([for (final r in later) DeadlineRow(r)])],
            ],
          );
        },
      ),
    );
  }
}
