import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/chrome.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../books/money.dart';
import '../company/companies.dart';
import '../company/company_widgets.dart';
import '../workspace/labels.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'invitation_banner.dart';
import 'new_client.dart';
import '../../design/icons.dart';

/// Home's server read: deadlines everywhere, plus the chosen company's money figures.
String homePath(WidgetRef ref) {
  final id = ref.watch(currentCompanyProvider)?.id;
  return id == null ? '/home' : '/home?companyId=$id';
}

/// Home: a greeting with the ask box, dates that need attention, your companies.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phone = ScreenSize.of(context) == ScreenSize.phone;
    final l = context.l10n;
    final content = RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(remoteProvider(homePath(ref)));
        ref.invalidate(remoteProvider('/team/invitations'));
        ref.invalidate(companiesProvider);
        await ref.read(companiesProvider.future);
      },
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: phone ? 0 : pageGutter(context), vertical: AP.s4),
        children: const [
          Center(
            child: SizedBox(
              width: 1320,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_Hero(), IncomingInvitations(padded: true), _Body(), FreeMonthCelebration()]),
            ),
          ),
        ],
      ),
    );
    if (!phone) return Scaffold(backgroundColor: AP.canvasApp, body: ApSheet(rounded: false, child: content));
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            PhoneHeader(title: l.navHome, root: true),
            Expanded(child: ApSheet(child: content)),
          ],
        ),
      ),
    );
  }
}

String _greeting(AppLocalizations l) {
  final h = DateTime.now().hour;
  return h < 12 ? l.handMorning : (h < 18 ? l.handAfternoon : l.handEvening);
}

class _Hero extends StatelessWidget {
  const _Hero();
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: ScreenSize.of(context) == ScreenSize.phone ? AP.s4 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 6),
          ApHero(script: _greeting(l), title: l.homeTitle, size: 40),
          const SizedBox(height: 18),
          GestureDetector(
            onTap: () => context.go('/vi'),
            child: Container(
              height: 60,
              padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 6, 0),
              // Light, like the Vi chat box (owner, 2026-12-15).
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AP.tint2),
                boxShadow: const [BoxShadow(color: Color(0x140F172A), blurRadius: 18, offset: Offset(0, 6))],
              ),
              child: Row(
                children: [
                  const Icon(TI.starFilled, size: 18, color: AP.amber),
                  const SizedBox(width: AP.s3),
                  Expanded(child: Text(l.askViHint, style: const TextStyle(color: AP.t2, fontSize: 15))),
                  const CircleAvatar(radius: 24, backgroundColor: AP.amber, child: Icon(TI.arrowForward, color: AP.ink, size: 20)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AP.s2),
        ],
      ),
    );
  }
}

/// The most urgent dates across every company.
class _Attention extends ConsumerWidget {
  const _Attention();
  static const _shown = 4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final home = ref.watch(remoteProvider(homePath(ref)));
    final data = home.value;
    final Widget body;
    if (data == null) {
      body = home.hasError && !home.isLoading
          ? ApCard(
              child: ApRow(
                title: describeError(l, home.error!).$1,
                subtitle: l.retry,
                icon: TI.refresh,
                onTap: () => ref.invalidate(remoteProvider(homePath(ref))),
              ),
            )
          : const ApLoading();
    } else {
      final rows = rowsOf(data['attention']);
      body = rows.isEmpty
          // An unread company must not look like "all clear".
          ? (data['partial'] == true
              ? ApRow(title: l.partialData, icon: TI.error, amber: true)
              : ApRow(title: l.allClear, subtitle: l.allClearBody, icon: TI.checkCircle))
          : Column(children: [for (final r in rows.take(_shown)) ...[const Divider(height: 1, color: AP.line), DeadlineRow(r)]]);
    }
    final first = data == null ? null : rowsOf(data['attention']).firstOrNull;
    final days = first?['days'];
    return ApCard(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.needsAttention, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w500)),
                    Text(l.soonestFirst, style: const TextStyle(fontSize: 13.5, color: AP.t3)),
                  ],
                ),
              ),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.go('/company/compliance'),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(color: AP.tint, borderRadius: BorderRadius.circular(999)),
                  child: Text(l.seeAll, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AP.mid)),
                ),
              ),
            ],
          ),
          if (days is int && days >= 0) ...[
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('$days', style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w300, letterSpacing: -2.5, height: .9)),
                const SizedBox(width: 10),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.daysUntil, style: const TextStyle(fontSize: 13, color: AP.t3)),
                        Text(deadlineLabel(l, first!['kind'], first['title']), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _Ruler(days: days),
          ],
          const SizedBox(height: 10),
          body,
        ],
      ),
    );
  }
}

/// A ruler of the next 60 days, with what has passed lit in amber.
class _Ruler extends StatelessWidget {
  const _Ruler({required this.days});
  final int days;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      SizedBox(
        height: 30,
        child: CustomPaint(painter: _RulerPainter((days / 60).clamp(0, 1).toDouble()), size: const Size(double.infinity, 30)),
      ),
      const SizedBox(height: 6),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [for (final s in [context.l10n.today, '30', '60']) Text(s, style: const TextStyle(fontSize: 11.5, color: AP.t3))],
      ),
    ],
  );
}

class _RulerPainter extends CustomPainter {
  _RulerPainter(this.share);
  final double share;
  @override
  void paint(Canvas canvas, Size size) {
    final grey = Paint()..color = const Color(0xFFD3D3CF)..strokeWidth = 1;
    final amber = Paint()..color = AP.amber..strokeWidth = 1.5;
    final lit = size.width * (1 - share).clamp(.05, .95) * .2;
    for (double x = 0; x < size.width; x += 5) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), x < lit ? amber : grey);
    }
    final mark = Paint()..color = const Color(0xFF8A8A86);
    canvas.drawLine(Offset(size.width * .84, -4), Offset(size.width * .84, size.height), mark..strokeWidth = 1.5);
    canvas.drawCircle(Offset(size.width * .84, -4), 3.5, mark);
  }

  @override
  bool shouldRepaint(_RulerPainter old) => old.share != share;
}

class _Body extends ConsumerWidget {
  const _Body();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final companies = ref.watch(companiesProvider);
    final all = companies.value;
    if (all == null) {
      if (companies.hasError && !companies.isLoading) {
        final (title, body, icon) = describeError(l, companies.error!);
        return ApMessage(title: title, body: body, icon: icon, action: l.retry, onAction: () => ref.invalidate(companiesProvider));
      }
      return const ApLoading();
    }
    // Nothing added yet: the new-client welcome, as on the website.
    if (all.isEmpty) return const NewClientWelcome();

    Widget card(List<Widget> rows) => CardList(rows);
    const attention = _Attention();
    final yours = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApSectionTitle(l.yourCompanies),
        card([
          for (final c in all)
            ApRow(
              title: c.name,
              subtitle: c.jurisdiction,
              icon: TI.company,
              trailing: licenceStatusBadge(l, c.licenceDaysLeft(DateTime.now().toUtc().add(const Duration(hours: 4)))),
              onTap: () {
                ref.read(selectedCompanyIdProvider.notifier).select(c.id);
                context.go('/company');
              },
            ),
        ]),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (companies.hasError && !companies.isLoading)
          Padding(
            padding: const EdgeInsets.all(AP.s3),
            child: Row(
              children: [
                Expanded(
                  child: Text(describeError(l, companies.error!).$1, style: const TextStyle(color: AP.warn)),
                ),
                TextButton(onPressed: () => ref.invalidate(companiesProvider), child: Text(l.retry)),
              ],
            ),
          ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: ScreenSize.of(context) == ScreenSize.phone ? AP.s4 : 0),
          child: LayoutBuilder(
            builder: (context, box) => box.maxWidth >= 900
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: attention),
                      const SizedBox(width: AP.s5),
                      Expanded(child: yours),
                    ],
                  )
                : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [attention, yours]),
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: ScreenSize.of(context) == ScreenSize.phone ? AP.s4 : 0),
          child: const _Money(),
        ),
        const SizedBox(height: AP.s6),
      ],
    );
  }
}

/// The website dashboard's money strip for the chosen company: posted books only, nothing made up.
class _Money extends ConsumerWidget {
  const _Money();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final company = ref.watch(currentCompanyProvider);
    final data = ref.watch(remoteProvider(homePath(ref))).value;
    if (company == null || data == null) return const SizedBox.shrink();
    final figures = data['money'] is Map ? data['money'] as Json : null;
    Widget figure(Object? fils) => Text(fils is num ? money(fils) : '–', textDirection: TextDirection.ltr);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApSectionTitle(l.homeMoneyTitle),
        ApStats([
          (l.homeOwedToYou, figure(figures?['owedToYou'])),
          (l.homeYouOwe, figure(figures?['youOwe'])),
          (l.homeCash, figure(figures?['cash'])),
          (l.homeProfitYear, figure(figures?['profitThisYear'])),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(AP.s1, AP.s2, AP.s1, 0),
          child: Text(figures == null ? l.homeMoneyEmpty : l.homeMoneyNote(company.name), style: const TextStyle(fontSize: 12.5, color: AP.t3)),
        ),
      ],
    );
  }
}

