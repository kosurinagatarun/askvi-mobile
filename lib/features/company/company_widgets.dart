import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import 'companies.dart';
import '../../design/icons.dart';

/// "16 Jan 2027", with the same digits as the rest of the screen in both languages.
String formatDay(BuildContext context, DateTime d) =>
    (DateFormat('d MMM y', Localizations.localeOf(context).languageCode)..useNativeDigits = false).format(d);

ApBadge licenceBadge(AppLocalizations l, int days) =>
    days < 0 ? ApBadge(l.expired, kind: BadgeKind.neg) : ApBadge(l.daysLeft(days), kind: days <= 60 ? BadgeKind.warn : BadgeKind.info);

/// Licence state from the expiry date, the website's rule (src/lib/workspace/expiry-status.ts):
/// past the date Expired, within 30 days Renew soon, otherwise Active.
const renewSoonDays = 30;
ApBadge? licenceStatusBadge(AppLocalizations l, int? days) => days == null
    ? null
    : days < 0
    ? ApBadge(l.expired, kind: BadgeKind.neg)
    : days <= renewSoonDays
    ? ApBadge(l.coRenewSoon, kind: BadgeKind.warn)
    : ApBadge(l.activeLabel, kind: BadgeKind.pos);

/// Whole days from today (UAE) to an ISO date; negative once it has passed.
int? daysFromToday(Object? iso) {
  final d = DateTime.tryParse(iso is String ? iso : '');
  if (d == null) return null;
  final now = DateTime.now().toUtc().add(const Duration(hours: 4));
  return DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
}

Future<void> pickCompany(BuildContext context, WidgetRef ref) {
  final all = ref.read(companiesProvider).value ?? const [];
  final current = ref.read(currentCompanyProvider)?.id;
  final select = ref.read(selectedCompanyIdProvider.notifier);
  final router = GoRouter.of(context);
  return showApSheet<void>(
      window: true,
    context,
    title: context.l10n.chooseCompany,
    builder: (c) => Column(
      children: [
        for (final company in all)
          ApRow(
            title: company.name,
            subtitle: company.jurisdiction,
            icon: TI.company,
            trailing: company.id == current ? const Icon(TI.check, color: AP.mid2) : null,
            onTap: () {
              select.select(company.id);
              Navigator.of(c).pop();
            },
          ),
        ApRow(
          title: context.l10n.addCompany,
          icon: TI.plus,
          onTap: () {
            Navigator.of(c).pop();
            router.go('/company/add');
          },
        ),
      ],
    ),
  );
}

/// Current company name; opens the chooser. [dark] sits on the dark header.
class CompanySwitcher extends ConsumerWidget {
  const CompanySwitcher({super.key, this.dark = false});
  final bool dark;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final company = ref.watch(currentCompanyProvider);
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AP.s3, vertical: AP.s2),
      child: Row(
        children: [
          Icon(TI.company, size: 20, color: dark ? AP.onBlue : AP.mid2),
          const SizedBox(width: AP.s2),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  company?.name ?? context.l10n.noCompanyTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: dark ? AP.onBlue : null),
                ),
                if (!dark && company?.jurisdiction != null)
                  Text(company!.jurisdiction!, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AP.t2)),
              ],
            ),
          ),
          Icon(TI.selector, size: 18, color: dark ? AP.onInk2 : AP.t3),
        ],
      ),
    );
    if (!dark) return ApCard(onTap: () => pickCompany(context, ref), child: row);
    return Material(
      color: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AP.rLg),
        side: const BorderSide(color: AP.inkLine),
      ),
      child: InkWell(borderRadius: BorderRadius.circular(AP.rLg), onTap: () => pickCompany(context, ref), child: row),
    );
  }
}
