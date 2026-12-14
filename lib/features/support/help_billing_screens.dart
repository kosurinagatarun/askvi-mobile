import 'package:flutter/foundation.dart';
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
import '../books/money.dart' show Money;
import '../workspace/workspace.dart';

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
        ApRow(title: title, icon: TI.externalLink, onTap: () => _web(context, ref, 'https://askvi.ae/$page'));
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    // The app stores' own builds sell nothing and never point to paying on the web.
    final fromStore = const {TargetPlatform.iOS, TargetPlatform.macOS, TargetPlatform.android}.contains(defaultTargetPlatform);
    return ApPage(
      title: l.navBilling,
      child: Remote(
        '/billing',
        builder: (data, refresh) {
          final companies = rowsOf(data['companies']);
          return ApScroll(
            maxWidth: 640,
            onRefresh: refresh,
            children: [
              ApHero(script: l.handPlan, title: l.navBilling),
              const SizedBox(height: AP.s3),
              if (companies.isEmpty) ApMessage(title: l.noCompanyTitle, icon: TI.billing),
              for (final c in companies) ...[
                Padding(padding: const EdgeInsets.only(bottom: AP.s3), child: _plan(context, c)),
                ..._cardAndInvoices(context, c),
              ],
              if (companies.isNotEmpty && !fromStore)
                ApButton(l.billingOnWebsite, icon: TI.externalLink, kind: BtnKind.secondary, onPressed: () => _web(context, ref, 'https://console.askvi.ae/app/billing')),
            ],
          );
        },
      ),
    );
  }

  /// The card and invoices exactly as the payment provider reports them; nothing when it reports none.
  List<Widget> _cardAndInvoices(BuildContext context, Json company) {
    final l = context.l10n;
    final card = company['card'] as Map?;
    final invoices = rowsOf(company['invoices']);
    String two(Object? n) => '$n'.padLeft(2, '0');
    return [
      if (card != null) ...[
        ApSectionTitle(l.paymentMethodTitle),
        CardList([
          ApRow(
            title: l.cardEnding(_brand('${card['brand']}'), '${card['last4']}'),
            subtitle: l.cardExpires(two(card['expMonth']), two((card['expYear'] as num).toInt() % 100)),
            icon: TI.billing,
          ),
        ]),
      ],
      if (invoices.isNotEmpty) ...[
        ApSectionTitle(l.invoicesFromAskVi),
        CardList([
          for (final i in invoices)
            ApRow(
              title: '${i['number'] ?? dayText(context, i['date'])}',
              subtitle: i['number'] == null ? null : dayText(context, i['date']),
              icon: TI.documents,
              trailing: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  i['currency'] == 'AED' ? Money(i['amountMinor'], bold: true) : Text('${i['currency']} ${((i['amountMinor'] as num) / 100).toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  switch (i['status']) {
                    'paid' => ApBadge(l.statusPaid, kind: BadgeKind.pos),
                    'open' => ApBadge(l.statusUnpaid, kind: BadgeKind.warn),
                    _ => ApBadge('${i['status']}'),
                  },
                ],
              ),
            ),
        ]),
      ],
      if (card != null || invoices.isNotEmpty) const SizedBox(height: AP.s3),
    ];
  }

  static String _brand(String b) => switch (b) {
    'visa' => 'Visa',
    'mastercard' => 'Mastercard',
    'amex' => 'American Express',
    _ => b.isEmpty ? b : b[0].toUpperCase() + b.substring(1),
  };

  /// Plan name the website uses (Free, Starter, Business, Premium).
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
    final planEnd = plan == null ? null : plan['periodEnd'];
    final trialEnd = company['trialEndsAt'] ?? (store == 'trial' ? planEnd : null);
    final planTier = plan == null ? null : plan['tier'];
    final onTrial = store == 'trial' || (trialEnd != null && planTier == 'starter');
    final paidActive = plan != null && plan['active'] == true;
    final tier = onTrial ? 'business' : (paidActive ? planTier : (usage == null ? null : usage['plan']));
    final badge = onTrial
        ? ApBadge(l.freeMonthBadge(daysLeft(trialEnd)), kind: BadgeKind.pos)
        : switch (plan?['state']) {
            null => ApBadge(l.noPaidPlan),
            'paid' => ApBadge(l.planActive, kind: BadgeKind.pos),
            'trial' => ApBadge(l.planTrial, kind: BadgeKind.pos),
            'ending' => ApBadge(l.planEnding, kind: BadgeKind.warn),
            'payment_retrying' => ApBadge(l.planPaymentFailed, kind: BadgeKind.neg),
            'canceled' || 'lapsed' => ApBadge(l.planEnded, kind: BadgeKind.neg),
            _ => ApBadge(l.planNotPaid, kind: BadgeKind.warn),
          };
    final end = plan?['periodEnd'];
    final name = 'AskVi ${planName(l, tier)}';
    return ApCard(
      padding: const EdgeInsets.all(AP.s4),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${company['name']}', style: const TextStyle(color: AP.t3, fontSize: 13)),
            const SizedBox(height: AP.s1),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AP.s2,
              runSpacing: AP.s1,
              children: [Text(name, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w300)), badge],
            ),
            if (onTrial && trialEnd != null) ...[
              const SizedBox(height: AP.s2),
              Text(l.freeMonthNote(dayText(context, trialEnd)), style: const TextStyle(color: AP.t2, fontSize: 13, height: 1.45)),
            ] else if (plan != null) ...[
              const SizedBox(height: AP.s2),
              Text(
                joined([
                  name,
                  if (plan['cycle'] == 'yearly') l.billedYearly,
                  if (plan['cycle'] == 'monthly') l.billedMonthly,
                  if (end != null) '${l.paidUntil} ${dayText(context, end)}',
                ]),
                style: const TextStyle(color: AP.t2, fontSize: 13),
              ),
              if (plan['paymentFailed'] == true) Text(l.updateCard, style: const TextStyle(color: AP.neg, fontSize: 13)),
            ],
            if (usage != null && usage['meterOn'] == true) ...[
              const SizedBox(height: AP.s4),
              Text(l.usageThisMonth, style: const TextStyle(color: AP.t2, fontSize: 12.5, fontWeight: FontWeight.w600)),
              const SizedBox(height: AP.s2),
              _meter(l, l.usageInvoices, usage['invoices']),
              _meter(l, l.usageAiRequests, usage['aiRequests']),
              _meter(l, l.usageAiActions, usage['aiActions']),
            ],
          ],
        ),
      ),
    );
  }

  /// One usage line: label, "used of limit" and a thin bar. Unlimited and not-included say so in words.
  Widget _meter(AppLocalizations l, String label, Object? raw) {
    final a = raw as Map? ?? const {};
    final used = (a['used'] as num?)?.toInt() ?? 0;
    final limit = (a['limit'] as num?)?.toInt();
    final text = limit == null ? l.usageUnlimited(used) : limit == 0 ? l.usageNotIncluded : l.usageOf(used, limit);
    final share = limit == null || limit == 0 ? 0.0 : (used / limit).clamp(0.0, 1.0);
    final full = limit != null && limit > 0 && used >= limit;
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
