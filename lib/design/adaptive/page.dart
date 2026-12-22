import 'package:flutter/material.dart';
import '../../l10n/l10n.dart';
import '../chrome.dart';
import '../tokens.dart';
import 'package:go_router/go_router.dart';
import '../../features/company/company_widgets.dart' show pickCompany;
import '../../features/company/companies.dart';
import '../../features/shell/nav.dart';
import '../icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'breakpoints.dart';

/// One screen. Phone: dark app bar over the light sheet. Tablet and desktop:
/// the shell has the dark header, so only a large heading sits on the sheet.
/// [child] fills the rest and does its own scrolling (see [ApScroll]).
class ApPage extends StatelessWidget {
  const ApPage({super.key, required this.title, required this.child, this.actions = const [], this.showSearch = true});
  final String title;
  final Widget child;
  final List<Widget> actions;
  final bool showSearch;

  /// Empty for a screen opened over a page rather than by the router: it has no tabs.
  static String _ownLocation(BuildContext context) {
    // Only a screen the router put there is a Page; one pushed by hand has no address of its own.
    if (GoRouter.maybeOf(context) == null || ModalRoute.of(context)?.settings is! Page) return '';
    return GoRouterState.of(context).matchedLocation;
  }

  @override
  Widget build(BuildContext context) {
    if (ScreenSize.of(context) == ScreenSize.phone) {
      // This page's own address, not the app's current one: a page kept underneath (opened before
      // the one on top) would otherwise highlight the tab of the page above it.
      final location = _ownLocation(context);
      final tabs = subTabsFor(location);
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              PhoneHeader(title: title, root: tabs != null || appTabs.any((t) => t.path == location), actions: actions, showSearch: showSearch),
              if (tabs != null) SubTabBar(tabs: tabs, location: location),
              Expanded(child: ApSheet(child: child)),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: AP.canvasApp,
      body: ApSheet(
        rounded: false,
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(pageGutter(context), 20, pageGutter(context), 4),
                child: Row(
                  children: [
                    if (Navigator.of(context).canPop()) ...[const BackButton(), const SizedBox(width: AP.s2)],
                    Expanded(
                      child: Text(
                        title,
                        style: TextStyle(fontSize: 27, fontWeight: FontWeight.w500, letterSpacing: context.tight(-.4)),
                      ),
                    ),
                    ...actions,
                  ],
                ),
              ),
              Expanded(child: child),
            ],
          ),
        ),
      ),
    );
  }
}

double pageGutter(BuildContext context) => (MediaQuery.sizeOf(context).width * .028).clamp(16, 32);

/// Scrolling page content that stays readable on wide screens:
/// forms about 640, chat about 760, workspace pages about 1320.
class ApScroll extends StatelessWidget {
  const ApScroll({super.key, required this.children, this.maxWidth = 1320, this.onRefresh});
  final List<Widget> children;
  final double maxWidth;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final scroll = SingleChildScrollView(
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: pageGutter(context), vertical: AP.s4),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ),
    );
    return onRefresh == null ? scroll : RefreshIndicator(onRefresh: onRefresh!, child: scroll);
  }
}

/// The round, light button the board uses beside a title.
class RoundBtn extends StatelessWidget {
  const RoundBtn({super.key, required this.icon, required this.tooltip, required this.onPressed, this.dot = false});
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool dot;
  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: Semantics(
      button: true,
      label: tooltip,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onPressed,
        child: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(color: AP.surf, shape: BoxShape.circle),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: 20, color: AP.t1),
              if (dot) Positioned(top: 12, right: 13, child: Container(width: 8, height: 8, decoration: BoxDecoration(color: AP.amber, shape: BoxShape.circle, border: Border.all(color: AP.surf, width: 1.5)))),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Phone header. On the first page of a tab: the company button, the title and the
/// company name, with search and the bell. On a page you went into: a back button and the title.
class PhoneHeader extends ConsumerWidget {
  const PhoneHeader({super.key, required this.title, required this.root, this.actions = const [], this.showSearch = true});
  final String title;
  final bool root;
  final bool showSearch;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final company = ref.watch(currentCompanyProvider);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 62),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
        child: Row(
          children: [
            if (!root || !_hasMark) ...[
              if (Navigator.of(context).canPop() || !root) RoundBtn(icon: TI.arrowLeft, tooltip: l.back, onPressed: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/home')),
              const SizedBox(width: 12),
              Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500))),
            ] else ...[
              Semantics(
                button: true,
                label: company?.name ?? title,
                excludeSemantics: true,
                child: GestureDetector(
                onTap: () => pickCompany(context, ref),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: AP.surf, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [AP.midSoft, AP.mid, AP.mid2]),
                      borderRadius: BorderRadius.circular(9),
                      boxShadow: const [BoxShadow(color: Color(0x4D2B5BE0), blurRadius: 10, offset: Offset(0, 4))],
                    ),
                    child: const Icon(TI.starFilled, size: 14, color: Colors.white),
                  ),
                ),
              ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => pickCompany(context, ref),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500, height: 1.1)),
                      if (company != null)
                        Row(
                          children: [
                            Flexible(child: Text(company.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: AP.t3))),
                            Icon(TI.chevronDown, size: 12, color: AP.t3),
                          ],
                        ),
                    ],
                  ),
                  ),
                ),
              ),
            ],
            if (actions.isNotEmpty)
              IconButtonTheme(
                data: IconButtonThemeData(style: IconButton.styleFrom(backgroundColor: AP.surf, foregroundColor: AP.t1, fixedSize: const Size(48, 48))),
                child: Row(mainAxisSize: MainAxisSize.min, children: [for (final a in actions) Padding(padding: const EdgeInsetsDirectional.only(start: 8), child: a)]),
              ),
            if (showSearch && actions.isEmpty) ...[
              const SizedBox(width: 8),
              RoundBtn(icon: TI.search, tooltip: l.navSearch, onPressed: () => context.go('/home/search')),
              const SizedBox(width: 8),
              RoundBtn(icon: TI.bell, tooltip: l.navNotifications, onPressed: () => context.go('/home/notifications'), dot: true),
            ],
          ],
        ),
      ),
    );
  }

  bool get _hasMark => true;
}

/// The row of sections inside one tab: a pill with the current one raised.
class SubTabBar extends StatelessWidget {
  const SubTabBar({super.key, required this.tabs, required this.location});
  final List<SubTab> tabs;
  final String location;

  /// Starts two before the current one, so it is always in view.
  static List<SubTab> _visible(List<SubTab> tabs, String location) {
    final i = tabs.indexWhere((s) => s.path == location);
    return i > 2 ? tabs.sublist(i - 2) : tabs;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
      child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final s in _visible(tabs, location))
                GestureDetector(
                  onTap: () => context.go(s.path),
                  child: Container(
                    margin: const EdgeInsetsDirectional.only(end: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                    decoration: BoxDecoration(
                      color: s.path == location ? (AP.dark ? AP.mid : AP.ink) : AP.surf2,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: s.path == location ? (AP.dark ? AP.mid : AP.ink) : AP.line3),
                    ),
                    child: Text(
                      s.label(l),
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: s.path == location ? Colors.white : AP.t2),
                    ),
                  ),
                ),
            ],
          ),
        ),
    );
  }
}
