import '../company/companies.dart';
import '../workspace/workspace.dart';
import 'package:flutter/material.dart';
import '../books/forms.dart' show confirmFirst;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/tokens.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_repository.dart';
import 'nav.dart';
import '../../design/icons.dart';

/// Placeholder for screens not built yet; each is tracked in the plan.
class ComingSoon extends StatelessWidget {
  const ComingSoon(this.label, {super.key, this.menuOf});
  final Label label;

  /// An area path: on screens without a side panel, list its pages below.
  final String? menuOf;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final title = label(l);
    final message = ApMessage(title: l.comingSoon(title), icon: TI.tools);
    return ApPage(
      title: title,
      child: menuOf == null || ScreenSize.of(context) == ScreenSize.desktop
          ? message
          : ApScroll(maxWidth: 640, children: [message, AreaMenu(menuOf!)]),
    );
  }
}

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) => ApPage(
    title: context.l10n.navMore,
    child: ApScroll(
      maxWidth: 640,
      children: [
        if (ScreenSize.of(context) == ScreenSize.phone) ...[
          const _Me(),
          for (final (title, paths) in [
            (context.l10n.groupHelp, ['/more/support', '/more/help']),
            (context.l10n.groupCompany, ['/more/documents', '/more/team', '/more/billing', '/more/refer']),
            (context.l10n.groupYou, ['/more/settings', '/more/language', '/more/notifications', '/more/inbox', '/more/about']),
          ]) ...[
            ApSectionTitle(title),
            _MoreGroup(paths),
          ],
          const SizedBox(height: 16),
        ] else if (ScreenSize.of(context) == ScreenSize.tablet) ...[const AreaMenu('/more'), const SizedBox(height: 16)],
        ApButton(context.l10n.signOut, icon: TI.signOut, kind: BtnKind.secondary, onPressed: () async { if (await confirmFirst(context, title: context.l10n.signOutAsk, body: context.l10n.signOutBody, action: context.l10n.signOut, icon: TI.signOut)) { ref.read(authRepositoryProvider).signOut(); } }),
      ],
    ),
  );
}

class _Me extends ConsumerWidget {
  const _Me();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(remoteProvider('/profile')).value;
    final name = '${me?['name'] ?? ''}'.trim();
    if (name.isEmpty) return const SizedBox.shrink();
    final initials = name.split(RegExp(r'\s+')).take(2).map((w) => w.characters.first.toUpperCase()).join();
    final company = ref.watch(currentCompanyProvider)?.name;
    return ApCard(
      onTap: () => context.go('/more/settings'),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          CircleAvatar(radius: 23, backgroundColor: AP.ink, child: Text(initials, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600))),
          const SizedBox(width: AP.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                if (company != null) Text(company, style: TextStyle(fontSize: 12.5, color: AP.t3)),
              ],
            ),
          ),
          Icon(TI.chevronForward, size: 18, color: AP.t3),
        ],
      ),
    );
  }
}

class _MoreGroup extends StatelessWidget {
  const _MoreGroup(this.paths);
  final List<String> paths;
  @override
  Widget build(BuildContext context) {
    final pages = [for (final p in paths) pageAt(p)];
    return ApCard(
      child: Column(
        children: [
          for (var i = 0; i < pages.length; i++) ...[
            if (i > 0) Divider(height: 1, color: AP.line2),
            ApRow(
              title: pages[i].label(context.l10n),
              subtitle: switch (pages[i].path) {
                '/more/support' => context.l10n.moreSupport,
                '/more/help' => context.l10n.moreHelp,
                '/more/team' => context.l10n.moreTeam,
                '/more/billing' => context.l10n.lightSubscriptionSub,
                '/more/refer' => context.l10n.moreRefer,
                '/more/settings' => context.l10n.moreSettings,
                '/more/language' => context.l10n.moreLanguage,
                '/more/about' => context.l10n.moreAbout,
                _ => null,
              },
              icon: pages[i].icon,
              trailing: Icon(TI.chevronForward, color: AP.t3),
              onTap: () => context.go(pages[i].path),
            ),
          ],
        ],
      ),
    );
  }
}
