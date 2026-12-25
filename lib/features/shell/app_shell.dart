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
import '../company/companies.dart';
import '../company/company_widgets.dart';
import '../company/firm_access.dart';
import 'nav.dart';
import 'section_add.dart';
import '../legal/legal_watcher.dart';
import '../vi/vi_screen.dart';
import '../../design/icons.dart';

/// Phone: a floating menu of three tabs. Tablet and desktop: a dark
/// header over a light sheet, with a slim menu (tablet) or a full one (desktop).
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell, required this.location});
  final StatefulNavigationShell shell;
  final String location;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  StatefulNavigationShell get shell => widget.shell;
  String get location => widget.location;

  /// The bottom bar gets small while you scroll down and comes back when you scroll up.
  bool _compact = false;

  @override
  void initState() {
    super.initState();
    _remember();
    _life = AppLifecycleListener(onResume: _refreshCompanies);
  }

  late final AppLifecycleListener _life;
  DateTime _asked = DateTime.now();

  /// Back in the app after a while: ask again what is open, so a change by the firm shows without signing in again.
  /// Never while a form is open.
  void _refreshCompanies() {
    if (isFullForm(location) || DateTime.now().difference(_asked) < const Duration(minutes: 2)) return;
    _asked = DateTime.now();
    ref.invalidate(companiesProvider);
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  void _remember() {
    if (location == '/home' || location == '/more') lastPhoneRoot = location;
  }

  @override
  void didUpdateWidget(AppShell old) {
    super.didUpdateWidget(old);
    if (old.location != widget.location && _compact) _compact = false;
    _remember();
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
      final form = isFullForm(location);
      return AppBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          // The page runs on behind the menu, which floats over it.
          extendBody: true,
          floatingActionButton: SectionAdd.on(location) ? SectionAdd(location) : null,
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
              final tabs = subTabsFor(location, firmOf(ref));
              final at = tabs?.indexWhere((t) => t.path == location) ?? -1;
              if (tabs != null && at >= 0) {
                final to = toRight ? at - 1 : at + 1;
                if (to >= 0 && to < tabs.length) {
                  HapticFeedback.selectionClick();
                  context.go(tabs[to].path);
                  return;
                }
              }
              if (toRight && sectionRoots.contains(location)) {
                HapticFeedback.selectionClick();
                context.go(lastPhoneRoot);
                return;
              }
              if (toRight && router.canPop()) {
                HapticFeedback.selectionClick();
                router.pop();
              }
            },
            child: NotificationListener<ScrollNotification>(onNotification: _onScroll, child: shell),
          ),
          bottomNavigationBar: form ? null : _TabBar(
            current: phoneTabOf(location),
            compact: _compact,
            onTap: (i) {
              HapticFeedback.selectionClick();
              context.go(phoneTabs[i].path);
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

/// The phone's floating dark blue menu: Home, Ask Vi and Menu.
class _TabBar extends StatelessWidget {
  const _TabBar({required this.current, required this.onTap, this.compact = false});
  final int current;
  final bool compact;
  final ValueChanged<int> onTap;

  static const _height = 58.0;

  @override
  Widget build(BuildContext context) {
    final bottom = math.max(MediaQuery.paddingOf(context).bottom - 6, 10.0);
    final small = compact && !MediaQuery.disableAnimationsOf(context);
    // Always the same height for the page behind it, also when the pill itself shrinks.
    return SizedBox(
      height: _height + bottom + 6,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottom, top: 6),
        child: Align(
          alignment: Alignment.bottomCenter,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            height: small ? 48 : _height,
            padding: EdgeInsets.symmetric(horizontal: small ? 6 : 12),
            decoration: BoxDecoration(color: AP.mid3, borderRadius: BorderRadius.circular(999)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < phoneTabs.length; i++) _Tab(tab: phoneTabs[i], selected: current == i, small: small, onTap: () => onTap(i)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Tab extends ConsumerWidget {
  const _Tab({required this.tab, required this.selected, required this.onTap, this.small = false});
  final AppTab tab;
  final bool selected;
  final bool small;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final label = tab.label(context.l10n);
    final color = selected ? Colors.white : const Color(0xFFB4C2E4);
    void hold() => tab.path == '/vi' ? _quickActions(context, ref.read(currentCompanyProvider)?.firm) : _holdMenu(context, tab, ref.read(currentCompanyProvider)?.firm);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      onLongPress: hold,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        onLongPress: hold,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          width: small ? 56 : 76,
          height: small ? 48 : _TabBar._height,
          // Clipped while it shrinks, never overflowing.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // The icon pops a little when it is picked.
                TweenAnimationBuilder<double>(
                  key: ValueKey(selected),
                  tween: Tween(begin: selected ? .82 : 1, end: 1),
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.elasticOut,
                  builder: (_, v, child) => Transform.scale(scale: v, child: child),
                  child: CustomPaint(size: const Size.square(23), painter: _TabIcon(tab.path, color)),
                ),
                if (!small) ...[
                  const SizedBox(height: 5),
                  Text(
                    label,
                    maxLines: 1,
                    textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.1),
                    style: TextStyle(fontSize: 11.5, height: 1.1, letterSpacing: .2, fontWeight: FontWeight.w500, color: color),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The menu's three line icons, drawn on a 24 by 24 grid: a house with a door, a speech bubble with
/// Vi's star, and four rings.
class _TabIcon extends CustomPainter {
  const _TabIcon(this.path, this.color);
  final String path;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.9
      ..strokeJoin = StrokeJoin.miter;
    switch (path) {
      case '/home':
        canvas.drawPath(Path()..addPolygon(const [Offset(3.5, 10.2), Offset(12, 2.8), Offset(20.5, 10.2), Offset(20.5, 21), Offset(3.5, 21)], true), line);
        canvas.drawLine(const Offset(12, 21), const Offset(12, 15), line);
      case '/vi':
        canvas.drawPath(
          Path()..addPolygon(const [Offset(3, 3.5), Offset(21, 3.5), Offset(21, 17.5), Offset(11.5, 17.5), Offset(7.5, 21.3), Offset(7.5, 17.5), Offset(3, 17.5)], true),
          line,
        );
        canvas.drawPath(
          Path()
            ..moveTo(12, 6.3)
            ..cubicTo(12.4, 8.9, 13.6, 10.1, 16.2, 10.5)
            ..cubicTo(13.6, 10.9, 12.4, 12.1, 12, 14.7)
            ..cubicTo(11.6, 12.1, 10.4, 10.9, 7.8, 10.5)
            ..cubicTo(10.4, 10.1, 11.6, 8.9, 12, 6.3)
            ..close(),
          Paint()..color = color,
        );
      default:
        for (final x in const [6.8, 17.2]) {
          for (final y in const [6.8, 17.2]) {
            canvas.drawCircle(Offset(x, y), 3.4, line);
          }
        }
    }
  }

  @override
  bool shouldRepaint(_TabIcon old) => old.path != path || old.color != color;
}

class _Shortcut {
  const _Shortcut(this.label, this.icon, this.path);
  final String label;
  final IconData icon;
  final String path;
}

/// Holding the Ask Vi tab: the four things people do most, one tap away.
void _quickActions(BuildContext context, FirmAccess? firm) {
  HapticFeedback.mediumImpact();
  final l = context.l10n;
  final items = [
    _Shortcut(l.navVi, TI.starFilled, '/vi'),
    _Shortcut(l.newInvoice, TI.invoices, '/books/invoices/new'),
    _Shortcut(l.addExpense, TI.expenses, '/books/expenses/new'),
    _Shortcut(l.uploadDocument, TI.documents, '/company/documents'),
  ];
  _shortcutSheet(context, [for (final i in items) if (pathOpen(firm, i.path)) i]);
}

/// Holding a tab shows the places inside it.
void _holdMenu(BuildContext context, AppTab tab, FirmAccess? firm) {
  final l = context.l10n;
  final list = tab.path == '/home'
      ? [...navAreas.first.pages]
      : [
          for (final p in ['/books', '/books/payroll', '/company/compliance', '/company/documents', '/more/settings'])
            if (navAreas.where((a) => a.path == p).firstOrNull case final area?) NavPage(p, area.label, area.icon) else pageAt(p),
        ];
  list.removeWhere((p) => !pathOpen(firm, p.path));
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

class _Rail extends ConsumerWidget {
  const _Rail({required this.current, required this.onTap});
  final int current;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context, WidgetRef ref) => Material(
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
              for (var i = 0; i < appTabs.length; i++) if (pathOpen(firmOf(ref), appTabs[i].path)) _RailItem(tab: appTabs[i], selected: current == i, onTap: () => onTap(i)),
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
                    if (area.pages.isNotEmpty) ...[item(area.path, l.navOverview, TI.overview), for (final p in area.pages) if (pathOpen(firmOf(ref), p.path) && (p.path != '/more/refer' || offersReferrals(ref))) item(p.path, p.label(l), p.icon)],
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
class _TopBar extends ConsumerWidget {
  const _TopBar({required this.current, required this.onTap, required this.areas});
  final int current;
  final ValueChanged<int> onTap;
  final bool areas;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                            if (appTabs[i].path != '/vi' && pathOpen(firmOf(ref), appTabs[i].path))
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
