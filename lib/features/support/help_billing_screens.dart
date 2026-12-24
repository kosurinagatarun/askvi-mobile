import 'package:flutter/material.dart';
import '../../design/chrome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'in_app_page.dart';
import 'upgrade.dart';

Future<void> _web(BuildContext context, WidgetRef ref, String url) async {
  final l = context.l10n;
  if (!await ref.read(linkOpenerProvider)(Uri.parse(url)) && context.mounted) toast(context, l.cannotOpen);
}

class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    ApRow go(String title, String subtitle, IconData icon, String path) =>
        ApRow(title: title, subtitle: subtitle, icon: icon, onTap: () => context.go(path));
    ApRow link(String title, String page) =>
        ApRow(title: title, icon: TI.documents, onTap: () => openAskViPage(context, ref, 'https://askvi.ae/$page'));
    return ApPage(
      title: l.navHelp,
      child: ApScroll(
        maxWidth: 640,
        children: [
          ApHero(script: l.handHelp, title: l.navHelp),
          const SizedBox(height: AP.s3),
          ApSectionTitle(l.yourAdvisor),
          CardList([
            go('AskVi', l.helpAdvisorBody, TI.advisor, '/company/requests'),
            ApRow(
              title: l.messageOnWhatsApp,
              subtitle: '+971 4 589 6885',
              icon: TI.chat,
              onTap: () => _web(context, ref, 'https://wa.me/97145896885'),
            ),
            go(l.newTicket, l.helpTicketBody, TI.tickets, '/more/support/new'),
            ApRow(
              title: l.callUs,
              subtitle: '+971 4 589 6885',
              icon: TI.phone,
              onTap: () async {
                if (!await ref.read(linkOpenerProvider)(Uri.parse('tel:+97145896885')) && context.mounted) toast(context, l.cannotOpen);
              },
            ),
          ]),
          ApSectionTitle(l.askViTitle),
          CardList([go(l.helpAskVi, l.helpAskViBody, TI.star, '/vi')]),
          ApSectionTitle(l.aboutAskVi),
          CardList([link(l.contactUs, 'contact'), link(l.privacyPolicy, 'privacy'), link(l.termsOfUse, 'terms')]),
        ],
      ),
    );
  }
}

class BillingScreen extends ConsumerWidget {
  const BillingScreen({super.key});

  /// View only (Google Play billing rules): plan, status, usage and renewal. No prices, no buying, no links to pay:
  /// Upgrade only says to use the website.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ApPage(
      title: l.lightSubscription,
      child: Remote(
        '/billing',
        builder: (data, refresh) {
          final companies = rowsOf(data['companies']);
          return ApScroll(
            maxWidth: 640,
            onRefresh: refresh,
            children: [
              ApHero(script: l.handPlan, title: l.lightSubscription),
              const SizedBox(height: AP.s3),
              if (companies.isEmpty) ApMessage(title: l.noCompanyTitle, icon: TI.billing),
              for (final c in companies) Padding(padding: const EdgeInsets.only(bottom: AP.s3), child: _plan(context, c)),
            ],
          );
        },
      ),
    );
  }

  /// Plan name the website uses (Free, Starter, Business, Business Plus).
  static String planName(AppLocalizations l, Object? tier) => switch (tier) {
    'starter' => l.planStarterName,
    'business' || 'pro' => l.planBusinessName,
    'premium' => l.planPremiumName,
    _ => l.planFreeName,
  };

  /// Whole days left until [iso], at least 1 while it is in the future.
  static int daysLeft(Object? iso) {
    final end = DateTime.tryParse('$iso');
    if (end == null) return 0;
    final left = end.difference(DateTime.now()).inHours / 24;
    return left <= 0 ? 0 : left.ceil();
  }

  Widget _plan(BuildContext context, Json company) {
    final l = context.l10n;
    final plan = company['plan'] as Map?;
    final usage = company['usage'] as Map?;
    final store = plan == null ? null : plan['store'];
    // Paid by the company's firm: nothing to buy, upgrade or renew here, only who to ask.
    final firm = store == 'firm' ? '${plan!['firm'] ?? ''}'.trim() : null;
    final planEnd = plan == null ? null : plan['periodEnd'];
    final trialEnd = company['trialEndsAt'] ?? (store == 'trial' ? planEnd : null);
    final planTier = plan == null ? null : plan['tier'];
    final onTrial = store == 'trial' || (trialEnd != null && planTier == 'starter');
    final paidActive = plan != null && plan['active'] == true;
    final tier = onTrial ? 'business' : (paidActive ? planTier : (usage == null ? null : usage['plan']));
    final badge = firm != null
        ? ApBadge(plan!['state'] == 'paid' ? l.planActive : l.firmPlanPaused, kind: plan['state'] == 'paid' ? BadgeKind.pos : BadgeKind.warn)
        : onTrial
        ? ApBadge(l.freeMonthBadge(daysLeft(trialEnd)), kind: BadgeKind.pos)
        : switch (plan?['state']) {
            null => ApBadge(l.noPaidPlan),
            'paid' => ApBadge(l.planActive, kind: BadgeKind.pos),
            'trial' => ApBadge(l.planTrial, kind: BadgeKind.pos),
            'ending' => ApBadge(l.planEnding, kind: BadgeKind.warn),
            'payment_retrying' => ApBadge(l.planPaymentFailed, kind: BadgeKind.neg),
            // The old paid plan is over: the company is on Free now, and a line below says what happened.
            'canceled' || 'lapsed' => ApBadge(l.noPaidPlan),
            _ => ApBadge(l.planNotPaid, kind: BadgeKind.warn),
          };
    final end = plan?['periodEnd'];
    final over = plan != null && !onTrial && (plan['state'] == 'canceled' || plan['state'] == 'lapsed');
    // Staff are not stopped by plan limits; the server says so.
    final staff = company['staff'] == true;
    final name = firm != null ? l.firmPlanTitle : 'AskVi ${planName(l, tier)}';
    return ApCard(
      padding: const EdgeInsets.all(AP.s4),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${company['name']}', style: TextStyle(color: AP.t3, fontSize: 13)),
            const SizedBox(height: AP.s1),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AP.s2,
              runSpacing: AP.s1,
              children: [Text(name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w600)), badge],
            ),
            if (firm != null) ...[
              const SizedBox(height: AP.s2),
              Text(l.firmPlanNote(firm.isEmpty ? l.firmPlanYourFirm : firm), style: TextStyle(color: AP.t2, fontSize: 13, height: 1.45)),
            ] else if (onTrial && trialEnd != null) ...[
              const SizedBox(height: AP.s2),
              Text(l.lightFreeMonthNote(dayText(context, trialEnd)), style: TextStyle(color: AP.t2, fontSize: 13, height: 1.45)),
            ] else if (over) ...[
              const SizedBox(height: AP.s2),
              Text(
                // A cancelled plan stops at once, so its paid-until date would be wrong here.
                plan['state'] == 'lapsed' && end != null ? l.planWasEnded(planName(l, planTier), dayText(context, end)) : l.planWasCancelled(planName(l, planTier)),
                style: TextStyle(color: AP.t2, fontSize: 13),
              ),
            ] else if (plan != null && end != null) ...[
              const SizedBox(height: AP.s2),
              Text(
                plan['state'] == 'ending' ? l.lightEndsOn(dayText(context, end)) : l.lightRenewsOn(dayText(context, end)),
                style: TextStyle(color: AP.t2, fontSize: 13),
              ),
            ],
            if (usage != null && usage['meterOn'] == true) ...[
              const SizedBox(height: AP.s4),
              Text(l.usageThisMonth, style: TextStyle(color: AP.t2, fontSize: 12.5, fontWeight: FontWeight.w600)),
              const SizedBox(height: AP.s2),
              _meter(l, l.usageInvoices, usage['invoices'], staff: staff),
              _meter(l, l.usageAiRequests, usage['aiRequests'], staff: staff),
              _meter(l, l.usageAiActions, usage['aiActions'], staff: staff),
              if (staff)
                Text(l.usageStaffNote, style: TextStyle(color: AP.t2, fontSize: 13, height: 1.45))
              else if (_reached(usage) && usage['periodEnd'] != null)
                _limitNote(context, usage, top: firm != null || tier == 'premium'),
            ],
            if (firm == null && tier != 'premium') ...[
              const SizedBox(height: AP.s4),
              ApButton(l.upgradePlan, kind: BtnKind.amber, onPressed: () => showUpgrade(context)),
            ],
          ],
        ),
      ),
    );
  }

  /// At the limit: says what is used up, and that the person can still work by hand when only the AI is.
  Widget _limitNote(BuildContext context, Map usage, {required bool top}) {
    final l = context.l10n;
    // The month turns at midnight in the UAE, so name that day wherever the phone is (the server's sentence does too).
    final ends = DateTime.tryParse('${usage['periodEnd']}')?.toUtc().add(const Duration(hours: 4));
    final day = dayText(context, ends == null ? usage['periodEnd'] : ends.toIso8601String().substring(0, 10));
    final requests = _full(usage['aiRequests']);
    // With the invoices used up as well, "only the AI" would not be true.
    if (_full(usage['invoices'])) return Text(top ? l.usageResetsTop(day) : l.usageResets(day), style: TextStyle(color: AP.t1, fontSize: 13, height: 1.45));
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AP.s3),
      decoration: BoxDecoration(color: AP.tint, borderRadius: BorderRadius.circular(AP.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(requests ? l.aiOnlyUsedUp : l.aiActionsUsedUp, style: TextStyle(color: AP.t1, fontSize: 13.5, height: 1.45)),
          const SizedBox(height: AP.s1),
          Text(top ? l.aiResetsTop(day) : l.aiResets(day), style: TextStyle(color: AP.t2, fontSize: 13, height: 1.45)),
        ],
      ),
    );
  }

  static bool _full(Object? raw) {
    final a = raw as Map? ?? const {};
    final limit = (a['limit'] as num?)?.toInt();
    return limit != null && limit > 0 && ((a['used'] as num?)?.toInt() ?? 0) >= limit;
  }

  static bool _reached(Map usage) => _full(usage['aiRequests']) || _full(usage['aiActions']) || _full(usage['invoices']);

  /// One usage line: label, "used of limit" and a thin bar. Unlimited and not-included say so in words.
  Widget _meter(AppLocalizations l, String label, Object? raw, {bool staff = false}) {
    final a = raw as Map? ?? const {};
    final used = (a['used'] as num?)?.toInt() ?? 0;
    final limit = staff ? null : (a['limit'] as num?)?.toInt();
    final full = !staff && _full(raw);
    final text = staff ? l.usageStaff(used) : full ? l.usageAllUsed(limit!) : limit == null ? l.usageUnlimited(used) : limit == 0 ? l.usageNotIncluded : l.usageOf(used, limit);
    final share = limit == null || limit == 0 ? 0.0 : (used / limit).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: AP.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(spacing: AP.s2, runSpacing: 2, children: [
            Text(label, style: const TextStyle(fontSize: 13.5)),
            Text(text, style: TextStyle(fontSize: 13, color: full ? AP.neg : AP.t2, fontFeatures: const [FontFeature.tabularFigures()])),
          ]),
          if (limit != null && limit > 0) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(value: share, minHeight: 6, backgroundColor: AP.surf3, color: full ? AP.neg : AP.mid),
            ),
          ],
        ],
      ),
    );
  }
}
