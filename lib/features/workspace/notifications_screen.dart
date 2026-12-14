import 'package:flutter/material.dart';
import '../../design/chrome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import 'parts.dart';
import 'workspace.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, Json item) async {
    final workspace = ref.read(workspaceProvider);
    final router = GoRouter.of(context);
    final selected = ref.read(selectedCompanyIdProvider.notifier);
    if (item['read'] != true) {
      // Opening matters more than the read mark, so a failed mark is not reported.
      try {
        await workspace.post('/notifications', {'id': item['id']});
        if (context.mounted) ref.invalidate(remoteProvider('/notifications'));
      } catch (_) {}
    }
    final target = item['target'] as Json? ?? const {};
    final id = target['id'] as String?;
    if (id == null) return;
    if (target['kind'] == 'request') router.go('/company/requests/$id');
    if (target['kind'] == 'ticket') router.go('/more/support/$id');
    if (target['kind'] == 'inbox') {
      selected.select(id);
      router.go('/home/inbox');
    }
    if (target['kind'] == 'company') {
      selected.select(id);
      router.go('/company');
    }
  }

  /// Today, yesterday and everything before, keeping the order they came in.
  static List<(String, List<Json>)> _byDay(AppLocalizations l, List<Json> items) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final groups = <String, List<Json>>{};
    for (final item in items) {
      final at = DateTime.tryParse('${item['createdAt']}')?.toLocal();
      final days = at == null ? 2 : today.difference(DateTime(at.year, at.month, at.day)).inDays;
      groups.putIfAbsent(days <= 0 ? l.todayLabel : (days == 1 ? l.yesterdayLabel : l.earlierLabel), () => []).add(item);
    }
    return [for (final e in groups.entries) (e.key, e.value)];
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ApPage(
      showSearch: false,
      title: l.navNotifications,
      child: Remote(
        '/notifications',
        builder: (data, refresh) {
          final items = rowsOf(data['items']);
          if (items.isEmpty) return ApMessage(title: l.noNotifications, body: l.noNotificationsBody, icon: TI.bell);
          return ApScroll(
            maxWidth: 720,
            onRefresh: refresh,
            children: [
              ApHero(title: l.navNotifications, sub: (data['unread'] as int? ?? 0) > 0 ? l.newCount(data['unread'] as int) : null),
              if ((data['unread'] as int? ?? 0) > 0)
                Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: TextButton.icon(
                    icon: const Icon(TI.check, size: 18),
                    label: Text(l.markAllRead),
                    onPressed: () async {
                      final done = await attempt(context, () => ref.read(workspaceProvider).post('/notifications', {'all': true}));
                      if (done && context.mounted) ref.invalidate(remoteProvider('/notifications'));
                    },
                  ),
                ),
              for (final (label, group) in _byDay(l, items)) ...[
                ApSectionTitle(label),
                CardList([
                  for (final item in group)
                    ApRow(
                      title: '${item['title']}',
                      subtitle: '${item['body']}',
                      icon: TI.bell,
                      trailing: item['read'] == true ? null : ApBadge(l.unread, kind: BadgeKind.info),
                      onTap: () => _open(context, ref, item),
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
