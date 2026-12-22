import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../books/forms.dart' show confirmFirst;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/chrome.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_repository.dart';
import '../company/company_widgets.dart';
import 'nav.dart';
import '../legal/legal_watcher.dart';
import '../vi/vi_screen.dart';
import '../../design/icons.dart';

/// Phone: bottom tabs with the amber Vi button. Tablet and desktop: a dark
/// header over a light sheet, with a slim menu (tablet) or a full one (desktop).
class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.shell, required this.location});
  final StatefulNavigationShell shell;
  final String location;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  StatefulNavigationShell get shell => widget.shell;
  String get location => widget.location;

  /// The bottom bar gets small while you scroll down and comes back when you scroll up.
  bool _compact = false;

  @override
  void didUpdateWidget(AppShell old) {
    super.didUpdateWidget(old);
    if (old.location != widget.location && _compact) _compact = false;
  }

  bool _onScroll(ScrollNotification n) {
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;
    if (n is ScrollUpdateNotification) {
      final delta = n.scrollDelta ?? 0;
      final next = n.metrics.pixels <= 24
          ? false
          : delta > 3
          ? true
          : delta < -3
          ? false
          : _compact;
      if (next != _compact) setState(() => _compact = next);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => LegalWatcher(child: _frame(context));

  Widget _frame(BuildContext context) {
    final size = ScreenSize.of(context);
    final tab = tabOf(location);
    if (size == ScreenSize.phone) {
      return AppBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          // A quick swipe sideways from anywhere on the page goes back (lists that scroll sideways keep their own swipe).
          body: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (d) {
              final v = d.primaryVelocity ?? 0;
              if (v.abs() < 700) return;
              final rtl = Directionality.of(context) == TextDirection.rtl;
              final toRight = rtl ? v < 0 : v > 0; // finger moved towards the right edge
              final router = GoRouter.of(context);
              // Pages that sit in a row of tabs (Books, Payroll, Company): swipe moves along the row.
              final tabs = subTabsFor(location);
              final at = tabs?.indexWhere((t) => t.path == location) ?? -1;
              if (tabs != null && at >= 0) {
                final to = toRight ? at - 1 : at + 1;
                if (to >= 0 && to < tabs.length) {
                  HapticFeedback.selectionClick();
                  context.go(tabs[to].path);
                  return;
                }
              }
              if (toRight && router.canPop()) {
                HapticFeedback.selectionClick();
                router.pop();
              }
            },
            child: NotificationListener<ScrollNotification>(onNotification: _onScroll, child: shell),
          ),
          bottomNavigationBar: _TabBar(
            current: tab,
            compact: _compact,
            onTap: (i) {
              HapticFeedback.selectionClick();
              context.go(appTabs[i].path);
            },
          ),
        ),
      );
    }
    final area = navAreas[shell.currentIndex];
    return AppBackdrop(child: Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          _TopBar(current: tab, onTap: (i) => context.go(appTabs[i].path), areas: size == ScreenSize.desktop),
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AP.rMoment)),
              child: ColoredBox(
                color: AP.canvasApp,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (size == ScreenSize.desktop)
                      _Panel(area: area, location: location)
                    else
                      _Rail(current: tab, onTap: (i) => context.go(appTabs[i].path)),
                    Expanded(child: MediaQuery.removePadding(context: context, removeTop: true, child: shell)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ));
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.current, required this.onTap, this.compact = false});
  final int current;
  final bool compact;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) {
    final bottom = math.max(MediaQuery.paddingOf(context).bottom, 10.0);
    final still = MediaQuery.disableAnimationsOf(context);
    final small = compact && !still;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      padding: EdgeInsets.only(bottom: small ? math.max(bottom - 6, 8) : bottom, top: 6),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: EdgeInsets.all(small ? 4 : 6),
          decoration: BoxDecoration(
            color: AP.dark ? const Color(0xF2151E33) : const Color(0xF2F3F3F0),
            borderRadius: BorderRadius.circular(999),
            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 30, offset: Offset(0, 10))],
          ),
          // Shrinks, rather than being cut off, on a very narrow phone.
          child: FittedBox(fit: BoxFit.scaleDown, child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < appTabs.length; i++) ...[
                if (i > 0) SizedBox(width: small ? 2 : 4),
                appTabs[i].path == '/vi'
                    ? _Orb(onViScreen: current == i, small: small, onAsk: () => onTap(i))
                    : _Tab(tab: appTabs[i], index: i, selected: current == i, small: small, onTap: () => onTap(i)),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.tab, required this.index, required this.selected, required this.onTap, this.small = false});
  final AppTab tab;
  final int index;
  final bool selected;
  final bool small;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final label = tab.label(context.l10n);
    final color = selected ? AP.t1 : AP.t2;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: () => _holdMenu(context, tab, index),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: () => _holdMenu(context, tab, index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: small ? 46 : 58,
          height: small ? 40 : 52,
          decoration: BoxDecoration(
            color: selected ? AP.card : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
            boxShadow: selected ? const [BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2))] : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // The icon pops a little when it is picked.
              TweenAnimationBuilder<double>(
                key: ValueKey(selected),
                tween: Tween(begin: selected ? .82 : 1, end: 1),
                duration: const Duration(milliseconds: 320),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Icon(selected ? tab.selectedIcon : tab.icon, color: color, size: 20),
              ),
              if (!small) ...[
                const SizedBox(height: 3),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.1),
                  style: TextStyle(fontSize: 10.5, height: 1.1, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: color),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The Ask Vi tab: filled amber, the same height as the other tabs and inside the same bar, so it reads as
/// one of the tabs. A tap opens the chat; holding it shows the quick actions. When the bar is small it keeps
/// just the chat bubble with Vi's star.
class _Orb extends StatelessWidget {
  const _Orb({required this.onViScreen, required this.onAsk, this.small = false});
  final bool onViScreen;
  final bool small;
  final VoidCallback onAsk;
  @override
  Widget build(BuildContext context) {
    void open() {
      HapticFeedback.lightImpact();
      onAsk();
    }

    void hold() {
      HapticFeedback.mediumImpact();
      _quickActions(context);
    }

    final label = context.l10n.navVi;
    return Semantics(
      button: true,
      selected: onViScreen,
      label: label,
      excludeSemantics: true,
      onTap: open,
      onLongPress: hold,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: open,
        onLongPress: hold,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: small ? 46 : 84,
          height: small ? 40 : 52,
          decoration: BoxDecoration(
            color: AP.amber,
            borderRadius: BorderRadius.circular(26),
            border: onViScreen ? Border.all(color: AP.card, width: 2) : null,
            boxShadow: const [BoxShadow(color: Color(0x44F5A30F), blurRadius: 10, offset: Offset(0, 3))],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TweenAnimationBuilder<double>(
                key: ValueKey(onViScreen),
                tween: Tween(begin: onViScreen ? .82 : 1, end: 1),
                duration: const Duration(milliseconds: 320),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: const SizedBox(width: 24, height: 24, child: CustomPaint(painter: _ChatStar(AP.onAmber, AP.amber))),
              ),
              if (!small) ...[
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.clip,
                  textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.1),
                  style: const TextStyle(fontSize: 10.5, height: 1.1, fontWeight: FontWeight.w700, color: AP.onAmber),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A speech bubble with Vi's four-point star inside it.
class _ChatStar extends CustomPainter {
  const _ChatStar(this.bubble, this.star);
  final Color bubble;
  final Color star;
  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 48;
    canvas.save();
    canvas.scale(k);
    final b = Path()
      ..moveTo(8, 10)
      ..lineTo(40, 10)
      ..arcToPoint(const Offset(44, 14), radius: const Radius.circular(4))
      ..lineTo(44, 30)
      ..arcToPoint(const Offset(40, 34), radius: const Radius.circular(4))
      ..lineTo(22, 34)
      ..lineTo(13, 42)
      ..lineTo(13, 34)
      ..lineTo(8, 34)
      ..arcToPoint(const Offset(4, 30), radius: const Radius.circular(4))
      ..lineTo(4, 14)
      ..arcToPoint(const Offset(8, 10), radius: const Radius.circular(4))
      ..close();
    canvas.drawPath(b, Paint()..color = bubble);
    final c = const Offset(24, 22);
    const r = 9.0;
    final sp = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + 1.2, c.dy - 1.2, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + 1.2, c.dy + 1.2, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - 1.2, c.dy + 1.2, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - 1.2, c.dy - 1.2, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(sp, Paint()..color = star);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ChatStar old) => old.bubble != bubble || old.star != star;
}

class _Shortcut {
  const _Shortcut(this.label, this.icon, this.path);
  final String label;
  final IconData icon;
  final String path;
}

/// Holding the Ask Vi tab: the four things people do most, one tap away.
void _quickActions(BuildContext context) {
  final l = context.l10n;
  final items = [
    _Shortcut(l.navVi, TI.starFilled, '/vi'),
    _Shortcut(l.newInvoice, TI.invoices, '/books/invoices/new'),
    _Shortcut(l.addExpense, TI.expenses, '/books/expenses/new'),
    _Shortcut(l.uploadDocument, TI.documents, '/company/documents'),
  ];
  _shortcutSheet(context, items);
}

/// Holding a tab shows the places inside it.
void _holdMenu(BuildContext context, AppTab tab, int index) {
  final l = context.l10n;
  List<NavPage> pages(String area, [List<String>? only]) {
    final a = navAreas.firstWhere((x) => x.path == area);
    final all = routedPages(a);
    return only == null ? a.pages : [for (final p in only) all.firstWhere((x) => x.path == p)];
  }

  final list = switch (tab.path) {
    '/home' => pages('/home'),
    '/books' => pages('/books').take(5).toList(),
    '/books/payroll' => pages('/books', ['/books/payroll', '/books/gratuity']),
    '/more' => pages('/more', ['/more/settings', '/more/help', '/more/refer', '/more/language']),
    _ => const <NavPage>[],
  };
  if (list.isEmpty) return;
  HapticFeedback.mediumImpact();
  _shortcutSheet(context, [for (final p in list) _Shortcut(p.label(l), p.icon, p.path)]);
}

void _shortcutSheet(BuildContext context, List<_Shortcut> items) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x33000000),
    builder: (sheet) => SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(color: AP.canvasApp, borderRadius: BorderRadius.circular(28), boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 40, offset: Offset(0, 12))]),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final item in items)
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(sheet).pop();
                  context.go(item.path);
                },
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(color: item.path == '/vi' ? AP.amber : AP.surf, shape: BoxShape.circle),
                          child: Icon(item.icon, size: 19, color: item.path == '/vi' ? AP.onAmber : AP.t1),
                        ),
                        const SizedBox(width: 14),
                        Expanded(child: Text(item.label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500))),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Rail extends StatelessWidget {
  const _Rail({required this.current, required this.onTap});
  final int current;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: AP.glass,
    child: SafeArea(
      top: false,
      right: Directionality.of(context) == TextDirection.rtl,
      left: Directionality.of(context) == TextDirection.ltr,
      child: Container(
        width: 88,
        decoration: BoxDecoration(border: BorderDirectional(end: BorderSide(color: AP.line))),
        // Scrolls on a sideways phone, which is wide but short.
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: AP.s3),
          child: Column(
            children: [
              for (var i = 0; i < appTabs.length; i++) _RailItem(tab: appTabs[i], selected: current == i, onTap: () => onTap(i)),
            ],
          ),
        ),
      ),
    ),
  );
}

class _RailItem extends StatelessWidget {
  const _RailItem({required this.tab, required this.selected, required this.onTap});
  final AppTab tab;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final label = tab.label(context.l10n);
    final color = selected ? AP.link : AP.t3;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AP.rLg),
        child: Container(
          width: 72,
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 2),
          decoration: BoxDecoration(color: selected ? AP.tint : null, borderRadius: BorderRadius.circular(AP.rLg)),
          child: Column(
            children: [
              Icon(selected ? tab.selectedIcon : tab.icon, color: color, size: 22),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
                style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Panel extends ConsumerWidget {
  const _Panel({required this.area, required this.location});
  final NavArea area;
  final String location;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    Widget item(String path, String label, IconData icon) {
      final on = location == path;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 1),
        child: Material(
          color: on ? AP.tint : Colors.transparent,
          borderRadius: BorderRadius.circular(AP.rLg),
          child: InkWell(
            borderRadius: BorderRadius.circular(AP.rLg),
            onTap: () => context.go(path),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AP.s2, vertical: 6),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(color: on ? AP.mid : AP.surf3, borderRadius: BorderRadius.circular(9)),
                    child: Icon(icon, size: 16, color: on ? AP.onBlue : AP.t2),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(fontSize: 13.5, color: on ? AP.link2 : AP.t2, fontWeight: on ? FontWeight.w600 : FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: AP.glass,
        border: BorderDirectional(end: BorderSide(color: AP.line)),
      ),
      child: SafeArea(
        top: false,
        left: false,
        right: false,
        child: Padding(
          padding: const EdgeInsets.all(AP.s3),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(AP.s3),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2F6BEE), AP.mid2]),
                  borderRadius: BorderRadius.circular(AP.rXl),
                ),
                child: Row(
                  children: [
                    Icon(area.icon, color: AP.onBlue, size: 22),
                    const SizedBox(width: AP.s3),
                    Expanded(
                      child: Text(area.label(l), style: const TextStyle(color: AP.onBlue, fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AP.s2),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: [
                    if (area.pages.isNotEmpty) ...[item(area.path, l.navOverview, TI.overview), for (final p in area.pages) item(p.path, p.label(l), p.icon)],
                  ],
                ),
              ),
              ApButton(l.talkToAdvisor, icon: TI.advisor, kind: BtnKind.amber, onPressed: () => context.go('/more/help')),
              const SizedBox(height: AP.s2),
              ApButton(l.signOut, icon: TI.signOut, kind: BtnKind.ghost, onPressed: () async { if (await confirmFirst(context, title: l.signOutAsk, body: l.signOutBody, action: l.signOut, icon: TI.signOut)) { ref.read(authRepositoryProvider).signOut(); } }),
            ],
          ),
        ),
      ),
    );
  }
}

/// The dark header of tablet and desktop.
class _TopBar extends StatelessWidget {
  const _TopBar({required this.current, required this.onTap, required this.areas});
  final int current;
  final ValueChanged<int> onTap;
  final bool areas;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    Widget round(String tip, IconData icon, VoidCallback onPressed) => IconButton(
      tooltip: tip,
      onPressed: onPressed,
      style: IconButton.styleFrom(backgroundColor: AP.card, foregroundColor: AP.link2),
      icon: Icon(icon, size: 20),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AP.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Material(
        color: Colors.transparent,
        child: SafeArea(
          bottom: false,
          // A bar of fixed height: its text grows only so far, as the phone's own bars do.
          child: MediaQuery.withClampedTextScaling(maxScaleFactor: 1.3, child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AP.s4),
              child: Row(
                children: [
                  const ApLogo(height: 22, blue: true),
                  const SizedBox(width: AP.s4),
                  // One flexible part, so the company name gets all the room the menu leaves.
                  Expanded(
                    child: Row(
                      children: [
                        const Flexible(child: SizedBox(width: 250, child: CompanySwitcher())),
                        const SizedBox(width: AP.s3),
                        if (areas)
                          for (var i = 0; i < appTabs.length; i++)
                            if (appTabs[i].path != '/vi')
                              TextButton(
                                onPressed: () => onTap(i),
                                style: TextButton.styleFrom(
                                  foregroundColor: current == i ? AP.link2 : AP.t2,
                                  backgroundColor: current == i ? AP.card : null,
                                  shape: const StadiumBorder(),
                                ),
                                child: Text(appTabs[i].label(l)),
                              ),
                      ],
                    ),
                  ),
                  round(l.navSearch, TI.search, () => context.go('/home/search')),
                  const SizedBox(width: AP.s2),
                  round(l.navNotifications, TI.bell, () => context.go('/home/notifications')),
                  const SizedBox(width: AP.s3),
                  ApButton(
                    l.navVi,
                    icon: TI.starFilled,
                    kind: BtnKind.amber,
                    block: false,
                    // On Home and Ask Vi the full screen; elsewhere beside the page you are on.
                    onPressed: () => switch (appTabs[current].path) {
                      '/home' || '/vi' => context.go('/vi'),
                      _ => showApDrawer<void>(context, label: l.navVi, builder: (_) => const ViScreen()),
                    },
                  ),
                ],
              ),
            ),
          )),
        ),
      ),
    );
  }
}
