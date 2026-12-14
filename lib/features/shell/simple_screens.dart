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
          for (final (title, paths) in [
            (context.l10n.groupHelp, ['/more/support', '/more/help']),
            (context.l10n.groupCompany, ['/more/team', '/more/billing', '/more/refer']),
            (context.l10n.groupYou, ['/more/profile', '/more/settings', '/more/language', '/more/about']),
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

class _MoreGroup extends StatelessWidget {
  const _MoreGroup(this.paths);
  final List<String> paths;
  @override
  Widget build(BuildContext context) {
    final pages = [for (final p in paths) navAreas.firstWhere((a) => a.path == '/more').pages.firstWhere((x) => x.path == p)];
    return ApCard(
      child: Column(
        children: [
          for (var i = 0; i < pages.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AP.line2),
            ApRow(
              title: pages[i].label(context.l10n),
              subtitle: switch (pages[i].path) {
                '/more/support' => context.l10n.moreSupport,
                '/more/help' => context.l10n.moreHelp,
                '/more/team' => context.l10n.moreTeam,
                '/more/billing' => context.l10n.moreBilling,
                '/more/refer' => context.l10n.moreRefer,
                '/more/profile' => context.l10n.moreProfile,
                '/more/settings' => context.l10n.moreSettings,
                '/more/language' => context.l10n.moreLanguage,
                '/more/about' => context.l10n.moreAbout,
                _ => null,
              },
              icon: pages[i].icon,
              trailing: const Icon(TI.chevronForward, color: AP.t3),
              onTap: () => context.go(pages[i].path),
            ),
          ],
        ],
      ),
    );
  }
}
