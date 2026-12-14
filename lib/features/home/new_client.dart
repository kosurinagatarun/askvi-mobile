import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/env.dart';
import '../../core/prefs.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../support/help_billing_screens.dart' show BillingScreen;
import '../workspace/workspace.dart';

/// Home for someone who has not added a company yet (same as the website's new-client dashboard):
/// what to do first, the free month of Business, and three simple steps.
class NewClientWelcome extends StatelessWidget {
  const NewClientWelcome({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final phone = ScreenSize.of(context) == ScreenSize.phone;
    final pad = EdgeInsets.symmetric(horizontal: phone ? AP.s4 : 0);
    return Padding(
      padding: pad,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: AP.s4),
          Container(
            padding: EdgeInsets.all(phone ? AP.s5 : AP.s8),
            decoration: BoxDecoration(gradient: AP.gradHero, borderRadius: BorderRadius.circular(phone ? AP.rXl : AP.rMoment)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.ncEyebrow.toUpperCase(), style: const TextStyle(color: AP.onBlue2, fontSize: 11.5, fontWeight: FontWeight.w600, letterSpacing: 1)),
                const SizedBox(height: AP.s2),
                Text(l.ncTitle, style: TextStyle(color: AP.onBlue, fontSize: phone ? 30 : 40, fontWeight: FontWeight.w700, height: 1.1, letterSpacing: -0.8)),
                const SizedBox(height: AP.s3),
                Text(l.ncLede, style: const TextStyle(color: AP.onBlue2, fontSize: 15.5, height: 1.5)),
                const SizedBox(height: AP.s4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: AP.s3),
                  decoration: BoxDecoration(color: AP.amberSoft, borderRadius: BorderRadius.circular(AP.rLg)),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(TI.starFilled, size: 16, color: AP.amberInk),
                      const SizedBox(width: AP.s2),
                      Expanded(child: Text(l.ncOffer, style: const TextStyle(color: AP.amberInk, fontSize: 14, height: 1.4, fontWeight: FontWeight.w500))),
                    ],
                  ),
                ),
                const SizedBox(height: AP.s5),
                ApButton(l.ncAddCompany, icon: TI.arrowForward, kind: BtnKind.amber, onPressed: () => context.go('/company/add')),
                const SizedBox(height: AP.s3),
                ApButton(l.ncNewCompany, kind: BtnKind.ghostOnBlue, onPressed: () => context.go('/vi')),
              ],
            ),
          ),
          const SizedBox(height: AP.s4),
          ApCard(
            padding: const EdgeInsets.all(AP.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  for (final label in [l.ncCompanies, l.ncInvoices, l.ncEmployees])
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(label, style: const TextStyle(color: AP.t2, fontSize: 12.5)),
                        const SizedBox(height: 2),
                        const Text('0', style: TextStyle(color: AP.t4, fontSize: 24, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                ]),
                const SizedBox(height: AP.s3),
                Text(l.ncNothingYet, style: const TextStyle(color: AP.t2, fontSize: 13)),
              ],
            ),
          ),
          const SizedBox(height: AP.s4),
          _Step(number: 1, title: l.ncStep1, body: l.ncStep1Body, now: true, action: l.ncStartNow, onTap: () => context.go('/company/add')),
          _Step(number: 2, title: l.ncStep2, body: l.ncStep2Body),
          _Step(number: 3, title: l.ncStep3, body: l.ncStep3Body),
          const SizedBox(height: AP.s2),
          ApButton(l.ncAskFirst, icon: TI.chat, kind: BtnKind.secondary, onPressed: () => context.go('/vi')),
          const SizedBox(height: AP.s6),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title, required this.body, this.now = false, this.action, this.onTap});
  final int number;
  final String title;
  final String body;
  final bool now;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AP.s3),
    child: Material(
      color: now ? AP.tint : AP.canvas,
      borderRadius: BorderRadius.circular(AP.rLg),
      child: InkWell(
        borderRadius: BorderRadius.circular(AP.rLg),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AP.s4),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(AP.rLg), border: Border.all(color: now ? AP.tint2 : AP.line)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: now ? AP.mid : AP.surf3,
                child: Text('$number', style: TextStyle(color: now ? AP.onBlue : AP.t2, fontSize: 13, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: AP.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(body, style: const TextStyle(color: AP.t2, fontSize: 14, height: 1.45)),
                  if (action != null) ...[
                    const SizedBox(height: AP.s2),
                    Text(action!, style: const TextStyle(color: AP.mid2, fontWeight: FontWeight.w600)),
                  ],
                ]),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// Shows the "Business is yours, free" welcome once per company on this device, the first time the
/// home screen sees that company on its free month (same as the website's confetti card).
class FreeMonthCelebration extends ConsumerStatefulWidget {
  const FreeMonthCelebration({super.key});
  @override
  ConsumerState<FreeMonthCelebration> createState() => _FreeMonthCelebrationState();
}

class _FreeMonthCelebrationState extends ConsumerState<FreeMonthCelebration> {
  bool _showing = false;

  @override
  Widget build(BuildContext context) {
    // Real accounts only: demo mode and tests have sample companies that are not new.
    if (!Env.hasApi) return const SizedBox.shrink();
    final billing = ref.watch(remoteProvider('/billing')).value;
    if (billing != null && !_showing) {
      final prefs = ref.read(appPrefsProvider);
      for (final c in rowsOf(billing['companies'])) {
        final plan = c['plan'] as Map?;
        final id = '${c['id']}';
        final end = c['trialEndsAt'] ?? (plan != null && plan['store'] == 'trial' ? plan['periodEnd'] : null);
        if (end == null || prefs.freeMonthSeen.contains(id) || BillingScreen.daysLeft(end) <= 0) continue;
        _showing = true;
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          prefs.freeMonthShown(id);
          if (mounted) await showFreeMonthWelcome(context, company: '${c['name']}', endsAt: '$end');
        });
        break;
      }
    }
    return const SizedBox.shrink();
  }
}

Future<void> showFreeMonthWelcome(BuildContext context, {required String company, required String endsAt}) {
  final l = context.l10n;
  final end = DateTime.tryParse(endsAt)?.toLocal();
  final date = end == null ? endsAt : MaterialLocalizations.of(context).formatMediumDate(end);
  return showDialog<void>(
    context: context,
    builder: (context) => Dialog(
      insetPadding: const EdgeInsets.all(AP.s5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AP.rXl)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AP.s6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(gradient: AP.gradAmber, shape: BoxShape.circle),
                child: const Icon(TI.starFilled, color: AP.onAmber, size: 28),
              ),
              const SizedBox(height: AP.s3),
              ApBadge(l.celebrateBadge, kind: BadgeKind.warn),
              const SizedBox(height: AP.s3),
              Text(l.celebrateTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.2)),
              const SizedBox(height: AP.s3),
              Text(l.celebrateBody(company, date), textAlign: TextAlign.center, style: const TextStyle(color: AP.t2, fontSize: 14.5, height: 1.5)),
              const SizedBox(height: AP.s4),
              for (final f in [l.celebrateF1, l.celebrateF2, l.celebrateF3, l.celebrateF4, l.celebrateF5])
                Padding(
                  padding: const EdgeInsets.only(bottom: AP.s2),
                  child: Row(children: [
                    const Icon(TI.check, size: 18, color: AP.pos),
                    const SizedBox(width: AP.s2),
                    Expanded(child: Text(f, style: const TextStyle(fontSize: 14.5))),
                  ]),
                ),
              const SizedBox(height: AP.s4),
              ApButton(l.startExploring, onPressed: () => Navigator.of(context).pop()),
            ],
          ),
        ),
      ),
    ),
  );
}
