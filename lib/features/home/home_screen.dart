import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/chrome.dart';
import '../../design/wordmark.dart';
import '../vi/vi_agents.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../books/money.dart';
import '../books/payroll_screens.dart' show monthText;
import '../company/companies.dart';
import '../company/company_widgets.dart';
import '../company/firm_access.dart';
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
    final content = RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(remoteProvider(homePath(ref)));
        ref.invalidate(remoteProvider('/team/invitations'));
        final id = ref.read(currentCompanyProvider)?.id;
        if (id != null) ref.invalidate(remoteProvider('/payroll/$id'));
        ref.invalidate(companiesProvider);
        await ref.read(companiesProvider.future);
      },
      child: ListView(
        padding: EdgeInsets.only(left: phone ? 0 : pageGutter(context), right: phone ? 0 : pageGutter(context), bottom: AP.s4 + MediaQuery.paddingOf(context).bottom),
        children: [
          Center(
            child: SizedBox(
              width: 1320,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (phone) const RibbonCorner(),
                  const Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_Hero(), IncomingInvitations(padded: true), _Body(), FreeMonthCelebration()]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
    return Scaffold(backgroundColor: AP.canvasApp, body: SafeArea(bottom: false, child: ApSheet(rounded: false, child: content)));
  }
}

/// Everything waiting on this person, from real records only: a payroll to approve and the nearest dates.
class _Todo {
  const _Todo(this.agent, this.title, this.note, this.open);
  final ViAgent agent;
  final String title;
  final String note;
  final String open;
}

List<_Todo> _todos(BuildContext context, WidgetRef ref, Json? home) {
  final l = context.l10n;
  final company = ref.watch(currentCompanyProvider);
  final payroll = company == null || !pathOpen(company.firm, '/books/payroll') ? null : ref.watch(remoteProvider('/payroll/${company.id}')).value;
  return [
    for (final r in rowsOf(payroll?['runs']).where((r) => r['status'] == 'calculated').take(1))
      _Todo(ViAgent.raya, l.payrollToApprove(monthText(context, r['period'])), l.payrollReady(r['employees'] as int? ?? 0), '/books/payroll/runs/${r['id']}'),
    for (final r in rowsOf(home?['attention']).where((r) => (r['days'] as num? ?? 999) <= 60))
      _Todo(ViAgent.sarah, deadlineLabel(l, r['kind'], r['title']), '${r['companyName'] ?? ''} · ${_when(l, (r['days'] as num).toInt())}', '/company/compliance'),
  ];
}

String _when(AppLocalizations l, int days) => days < 0 ? l.overdueDays(-days) : l.dueWithin(days);

class _Hero extends ConsumerWidget {
  const _Hero();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final phone = ScreenSize.of(context) == ScreenSize.phone;
    final company = ref.watch(currentCompanyProvider);
    final home = ref.watch(remoteProvider(homePath(ref))).value;
    final name = '${ref.watch(remoteProvider('/profile')).value?['name'] ?? ''}'.trim().split(RegExp(r'\s+')).first;
    final h = DateTime.now().hour;
    final greeting = name.isEmpty
        ? (h < 12 ? l.greetMorningAlone : (h < 18 ? l.greetAfternoonAlone : l.greetEveningAlone))
        : '${h < 12 ? l.greetMorning : (h < 18 ? l.greetAfternoon : l.greetEvening)}\n$name.';
    final count = _todos(context, ref, home).length;
    return Padding(
      padding: EdgeInsets.fromLTRB(phone ? AP.s5 : 0, AP.s3, phone ? AP.s5 : 0, AP.s2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (phone)
            Row(
              children: [
                const Wordmark(),
                const Spacer(),
                RoundBtn(icon: TI.search, tooltip: l.navSearch, onPressed: () => context.go('/home/search')),
                const SizedBox(width: AP.s2),
                RoundBtn(icon: TI.bell, tooltip: l.navNotifications, onPressed: () => context.go('/home/notifications'), dot: true),
              ],
            ),
          if (company != null) ...[
            const SizedBox(height: AP.s3),
            Semantics(
              button: true,
              label: company.name,
              excludeSemantics: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => pickCompany(context, ref),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 48),
                  padding: const EdgeInsetsDirectional.only(start: 16, end: 12),
                  decoration: BoxDecoration(color: AP.surf2, borderRadius: BorderRadius.circular(999), border: Border.all(color: AP.line3)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: Text(company.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                      const SizedBox(width: 6),
                      const Icon(TI.chevronDown, size: 14),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: AP.s3),
          HandText(l.handNeverMiss),
          Text(greeting, style: const TextStyle(fontSize: 32, height: 1.15, fontWeight: FontWeight.w600, letterSpacing: -1)),
          if (home != null) ...[
            const SizedBox(height: AP.s2),
            SizedBox(width: 260, child: Text(count == 0 ? l.homeQuiet : l.homeNeeds(count), style: TextStyle(color: AP.t2, fontSize: 14.5, height: 1.45))),
          ],
        ],
      ),
    );
  }
}

/// The first few things waiting, each with the teammate who looks after it.
class _Attention extends ConsumerWidget {
  const _Attention();
  static const _shown = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final home = ref.watch(remoteProvider(homePath(ref)));
    final data = home.value;
    if (data == null) {
      return home.hasError && !home.isLoading
          ? ApCard(
              child: ApRow(
                title: describeError(l, home.error!).$1,
                subtitle: l.retry,
                icon: TI.refresh,
                onTap: () => ref.invalidate(remoteProvider(homePath(ref))),
              ),
            )
          : const ApLoading();
    }
    final todos = _todos(context, ref, data);
    return ApCard(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(l.needsAttention, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
              TextButton(
                onPressed: () => context.go('/company/compliance'),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: AP.link2),
                child: Text(l.seeAll),
              ),
            ],
          ),
          // An unread company must not look like "all clear".
          if (data['partial'] == true) ApRow(title: l.partialData, icon: TI.error, amber: true),
          if (todos.isEmpty && data['partial'] != true) ApRow(title: l.allClear, subtitle: l.allClearBody, icon: TI.checkCircle),
          for (final t in todos.take(_shown)) ...[
            Divider(height: 1, color: AP.line),
            _TodoRow(t),
          ],
        ],
      ),
    );
  }
}

class _TodoRow extends StatelessWidget {
  const _TodoRow(this.todo);
  final _Todo todo;
  @override
  Widget build(BuildContext context) {
    // On a small phone or with large text the word goes under the others.
    final under = MediaQuery.sizeOf(context).width < 360 || MediaQuery.textScalerOf(context).scale(10) >= 13;
    final review = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(context.l10n.reviewLabel, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: AP.link2)),
        const SizedBox(width: 3),
        Icon(TI.chevronForward, size: 17, color: AP.link2),
      ],
    );
    // The whole row opens it.
    return Semantics(
      button: true,
      child: InkWell(
        onTap: () => context.go(todo.open),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              ViAgentFace(todo.agent, size: 42),
              const SizedBox(width: AP.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(todo.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    Text(todo.note, style: TextStyle(fontSize: 12.5, color: AP.t3)),
                    if (under) Padding(padding: const EdgeInsets.only(top: AP.s1), child: review),
                  ],
                ),
              ),
              if (!under) ...[const SizedBox(width: AP.s2), review],
            ],
          ),
        ),
      ),
    );
  }
}

/// The four daily jobs. A job the company's firm does makes room for another place.
class _Quick extends ConsumerWidget {
  const _Quick();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final firm = firmOf(ref);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AP.s4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, (label, icon, path)) in [
            (l.quickInvoice, TI.invoices, '/books/invoices/new'),
            (l.quickExpense, TI.expenses, '/books/expenses/new'),
            (l.quickScan, TI.camera, '/books/expenses/new?scan=1'),
            (l.navDocuments, TI.documents, '/company/documents'),
            (l.navCompliance, TI.compliance, '/company/compliance'),
            (l.navRequests, TI.requests, '/company/requests'),
            (l.navPeople, TI.people, '/company/people'),
          ].where((q) => pathOpen(firm, q.$3)).take(4).indexed) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: Semantics(
                button: true,
                label: label,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.go(path),
                  child: Column(
                    children: [
                      Container(
                        height: 56,
                        decoration: BoxDecoration(color: AP.surf, borderRadius: BorderRadius.circular(16), border: Border.all(color: AP.line2)),
                        alignment: Alignment.center,
                        child: Icon(icon, size: 22, color: AP.link),
                      ),
                      const SizedBox(height: 6),
                      Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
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
    // The four shortcuts are always on the first screen: on a short phone, with large text, or when an
    // invitation takes the room above, they come first.
    final invited = (ref.watch(remoteProvider('/team/invitations')).value?['invitations'] as List?)?.isNotEmpty == true;
    final short = invited || MediaQuery.sizeOf(context).height < 760 || MediaQuery.textScalerOf(context).scale(10) > 12;
    final attention = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: short ? const [_Quick(), _Attention(), SizedBox(height: AP.s4)] : const [_Attention(), _Quick()]);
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
                  child: Text(describeError(l, companies.error!).$1, style: TextStyle(color: AP.warn)),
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
                : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [attention, const _Money(), yours]),
          ),
        ),
        if (ScreenSize.of(context) != ScreenSize.phone) const _Money(),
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
    if (company == null || data == null || !seesTotals(company.firm)) return const SizedBox.shrink();
    final figures = data['money'] is Map ? data['money'] as Json : null;
    Widget figure(Object? fils) => Text(fils is num ? money(fils) : '–', textDirection: TextDirection.ltr);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApStats([
          (l.homeOwedToYou, figure(figures?['owedToYou'])),
          (l.homeYouOwe, figure(figures?['youOwe'])),
        ]),
        Padding(
          padding: const EdgeInsets.fromLTRB(AP.s1, AP.s2, AP.s1, 0),
          child: Text(figures == null ? l.homeMoneyEmpty : l.homeMoneyNote(company.name), style: TextStyle(fontSize: 12.5, color: AP.t3)),
        ),
      ],
    );
  }
}

