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
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell, required this.location});
  final StatefulNavigationShell shell;
  final String location;

  @override
  Widget build(BuildContext context) => LegalWatcher(child: _frame(context));

  Widget _frame(BuildContext context) {
    final size = ScreenSize.of(context);
    final tab = tabOf(location);
    if (size == ScreenSize.phone) {
      return AppBackdrop(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: shell,
          bottomNavigationBar: _TabBar(current: tab, onTap: (i) => context.go(appTabs[i].path)),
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
  const _TabBar({required this.current, required this.onTap});
  final int current;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) {
    final bottom = math.max(MediaQuery.paddingOf(context).bottom, 10.0);
    return Padding(
      padding: EdgeInsets.only(bottom: bottom, top: 6),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xD1DEDEDA),
            borderRadius: BorderRadius.circular(999),
            boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 30, offset: Offset(0, 10))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < appTabs.length; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                appTabs[i].path == '/vi' ? _Orb(onTap: () => onTap(i)) : _Tab(tab: appTabs[i], selected: current == i, onTap: () => onTap(i)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.tab, required this.selected, required this.onTap});
  final AppTab tab;
  final bool selected;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final label = tab.label(context.l10n);
    final color = selected ? AP.t1 : const Color(0xFF5F5F5B);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          width: 58,
          height: 52,
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
            boxShadow: selected ? const [BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2))] : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? tab.selectedIcon : tab.icon, color: color, size: 20),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.clip,
                textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.1),
                style: TextStyle(fontSize: 10.5, height: 1.1, fontWeight: selected ? FontWeight.w600 : FontWeight.w500, color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.l10n.navVi,
    excludeSemantics: true,
    onTap: onTap,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: 52,
        height: 52,
        decoration: const BoxDecoration(
          color: AP.amber,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0x66F5A30F), blurRadius: 12, offset: Offset(0, 4))],
        ),
        child: const Icon(TI.starFilled, size: 22, color: AP.onAmber),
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
        decoration: const BoxDecoration(border: BorderDirectional(end: BorderSide(color: AP.line))),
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
    final color = selected ? AP.mid : AP.t3;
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
                      style: TextStyle(fontSize: 13.5, color: on ? AP.mid2 : AP.t2, fontWeight: on ? FontWeight.w600 : FontWeight.w500),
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
      decoration: const BoxDecoration(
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
      style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: AP.mid2),
      icon: Icon(icon, size: 20),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Material(
        color: Colors.transparent,
        child: SafeArea(
          bottom: false,
          child: SizedBox(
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
                                  foregroundColor: current == i ? AP.mid2 : AP.t2,
                                  backgroundColor: current == i ? Colors.white : null,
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
          ),
        ),
      ),
    );
  }
}
