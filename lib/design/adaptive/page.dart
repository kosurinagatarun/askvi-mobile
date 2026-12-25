import 'package:flutter/material.dart';
import '../../l10n/l10n.dart';
import '../chrome.dart';
import '../tokens.dart';
import 'package:go_router/go_router.dart';
import '../../features/company/company_widgets.dart' show pickCompany;
import '../../features/company/companies.dart';
import '../../features/company/firm_access.dart';
import '../../features/shell/nav.dart';
import '../icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'breakpoints.dart';

/// One screen. Phone: dark app bar over the light sheet. Tablet and desktop:
/// the shell has the dark header, so only a large heading sits on the sheet.
/// [child] fills the rest and does its own scrolling (see [ApScroll]).
class ApPage extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    if (ScreenSize.of(context) == ScreenSize.phone) {
      // This page's own address, not the app's current one: a page kept underneath (opened before
      // the one on top) would otherwise highlight the tab of the page above it.
      final location = _ownLocation(context);
      final tabs = subTabsFor(location, firmOf(ref));
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              PhoneHeader(title: title, location: location, company: tabs != null || location == '/vi' || location == '/books/reports', actions: actions, showSearch: showSearch && !isFullForm(location)),
              // Books, Payroll and Compliance are opened from Menu and have their own places; the row is on the pages inside.
              if (tabs != null && location != '/books' && location != '/books/payroll' && location != '/company/compliance') SubTabBar(tabs: tabs, location: location),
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
      // The page runs behind the phone's floating menu; its end can still be scrolled clear of it.
      padding: EdgeInsets.fromLTRB(pageGutter(context), AP.s4, pageGutter(context), AP.s4 + MediaQuery.paddingOf(context).bottom),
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
  const RoundBtn({super.key, required this.icon, required this.tooltip, required this.onPressed, this.dot = false, this.plain = false});
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool dot;

  /// Just the icon, without the round ground: the header of an inner page.
  final bool plain;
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
          decoration: BoxDecoration(color: plain ? Colors.transparent : AP.surf, shape: BoxShape.circle),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, size: plain ? 22 : 20, color: AP.t1),
              if (dot) Positioned(top: 12, right: 13, child: Container(width: 8, height: 8, decoration: BoxDecoration(color: AP.amber, shape: BoxShape.circle, border: Border.all(color: AP.surf, width: 1.5)))),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Phone header: a back arrow (not on Ask Vi and Menu, which are tabs), the title, on a section page
/// the company it is about, then the page's own buttons or search and the bell.
class PhoneHeader extends ConsumerWidget {
  const PhoneHeader({super.key, required this.title, required this.location, this.company = false, this.actions = const [], this.showSearch = true});
  final String title;

  /// This page's own address; empty for a screen opened by hand over another.
  final String location;
  final bool company;
  final bool showSearch;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final current = company ? ref.watch(currentCompanyProvider) : null;
    final tab = phoneTabs.any((t) => t.path == location);
    void back() {
      if (sectionRoots.contains(location)) return context.go(lastPhoneRoot);
      Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/home');
    }

    final heading = Text(
      title,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: tab && !company ? 22 : 17, fontWeight: FontWeight.w600, height: 1.15, letterSpacing: context.tight(-.2)),
    );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(tab ? 20 : 6, 4, 6, 4),
        child: Row(
          children: [
            if (!tab) RoundBtn(plain: true, icon: isFullForm(location) ? TI.close : TI.chevronBack, tooltip: l.back, onPressed: back),
            if (!tab) const SizedBox(width: 2),
            Expanded(
              child: current == null
                  ? heading
                  : GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => pickCompany(context, ref),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            heading,
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Flexible(child: Text(current.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, color: AP.t3))),
                                const SizedBox(width: 3),
                                Icon(TI.chevronDown, size: 13, color: AP.t3),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
            if (actions.isNotEmpty)
              IconButtonTheme(
                data: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: AP.t1, fixedSize: const Size(48, 48), iconSize: 22)),
                // Words in the header shrink before they push the title out.
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * .5),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [for (final a in actions) a is TextButton ? Flexible(child: a) : a]),
                ),
              )
            else if (showSearch) ...[
              RoundBtn(plain: true, icon: TI.search, tooltip: l.navSearch, onPressed: () => context.go('/home/search')),
              RoundBtn(plain: true, icon: TI.bell, tooltip: l.navNotifications, onPressed: () => context.go('/home/notifications'), dot: true),
            ],
          ],
        ),
      ),
    );
  }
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
                      borderRadius: BorderRadius.circular(AP.chipRadius),
                      border: Border.all(color: s.path == location ? (AP.dark ? AP.mid : AP.ink) : AP.t1),
                    ),
                    child: Text(
                      s.label(l),
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: s.path == location ? Colors.white : AP.t1),
                    ),
                  ),
                ),
            ],
          ),
        ),
    );
  }
}
