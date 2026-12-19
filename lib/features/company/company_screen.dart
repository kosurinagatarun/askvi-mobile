import 'package:flutter/material.dart';
import '../../design/chrome.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/adaptive/page.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../shell/nav.dart';
import '../workspace/labels.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';
import 'companies.dart';
import 'company_widgets.dart';

/// One company: what is on record, its dates and activities.
class CompanyScreen extends ConsumerWidget {
  const CompanyScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return CompanyPage(
      title: l.navCompany,
      actions: (company) => [
        IconButton(tooltip: l.addCompany, icon: const Icon(TI.plus), onPressed: () => context.go('/company/add')),
        IconButton(
          tooltip: l.refresh,
          icon: const Icon(TI.refresh),
          onPressed: () {
            ref.invalidate(companiesProvider);
            ref.invalidate(remoteProvider('/companies/${company.id}'));
          },
        ),
      ],
      body: (company) => Remote(
        '/companies/${company.id}',
        builder: (data, refresh) {
          final c = data['company'] as Json? ?? const {};
          final deadlines = rowsOf(data['deadlines']);
          final activities = data['activities'] as List? ?? const [];
          String text(String key) => c[key] as String? ?? '';
          final facts = [
            (l.fieldLegalName, text('name')),
            (l.fieldPlace, text('jurisdiction')),
            (l.fieldLegalForm, text('legalForm')),
            (l.fieldLicenceNumber, text('licenceNumber')),
            (l.fieldRegistrationNumber, text('registrationNumber')),
            (l.fieldIssueDate, c['incorporationDate'] == null ? '' : dayText(context, c['incorporationDate'])),
            (l.fieldExpiry, c['licenceExpiry'] == null ? '' : dayText(context, c['licenceExpiry'])),
            (l.fieldEstablishmentNumber, text('establishmentNumber')),
            (l.fieldEstablishmentExpiry, c['establishmentCardExpiry'] == null ? '' : dayText(context, c['establishmentCardExpiry'])),
          ];
          return ApScroll(
            maxWidth: 860,
            onRefresh: refresh,
            children: [
              if (ScreenSize.of(context) == ScreenSize.phone) ...[
                ApHero(script: l.handCompany, title: text('name'), size: 32, sub: joined([text('jurisdiction'), text('legalForm')])),
                const SizedBox(height: AP.s3),
                Consumer(
                  builder: (context, ref, _) {
                    final documents = ref.watch(remoteProvider('/companies/${company.id}/documents')).value;
                    final requests = ref.watch(remoteProvider('/requests')).value;
                    final people = data['parties'] is List ? rowsOf(data['parties']) : rowsOf(data['people']);
                    final left = daysFromToday(c['licenceExpiry']);
                    final open = requests == null
                        ? null
                        : rowsOf(requests['requests']).where((r) => r['companyId'] == company.id && r['status'] != 'completed' && r['status'] != 'cancelled').length;
                    // As the website overview: how long the licence has, people, documents, open requests.
                    return ApStats([
                      (
                        left != null && left < 0 ? l.coLicenceExpired : l.coLicenceRenewsIn,
                        Text(left == null ? l.notRecorded : left < 0 ? l.coDaysAgo(-left) : left == 0 ? l.coToday : l.coDaysCount(left)),
                      ),
                      (l.fieldEstablishmentExpiry, Text(c['establishmentCardExpiry'] == null ? l.notRecorded : dayText(context, c['establishmentCardExpiry']))),
                      (l.navPeople, Text('${people.length}')),
                      if (documents != null) (l.navDocuments, Text('${rowsOf(documents['documents']).length}${documents['hasMore'] == true ? '+' : ''}')),
                      if (open != null) (l.coOpenRequests, Text('$open')),
                    ]);
                  },
                ),
                const SizedBox(height: AP.s2),
              ],
              if (deadlines.isNotEmpty) ...[
                ApSectionTitle(l.deadlines),
                CardList([
                  for (final d in deadlines)
                    ApRow(
                      title: deadlineLabel(l, d['kind']),
                      subtitle: joined([d['person'], dayText(context, d['dueDate'])]),
                      icon: TI.calendarEvent,
                      trailing: d['days'] is int ? licenceBadge(l, d['days'] as int) : null,
                    ),
                ]),
              ],
              if (licenceStatusBadge(l, daysFromToday(c['licenceExpiry'])) case final badge?) ...[
                ApSectionTitle(l.coLicenceStatus),
                CardList([
                  ApRow(
                    title: l.fieldExpiry,
                    subtitle: dayText(context, c['licenceExpiry']),
                    icon: TI.calendarEvent,
                    trailing: badge,
                  ),
                ]),
              ],
              ApSectionTitle(l.details),
              CardList([
                for (final (label, value) in facts)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AP.s4, vertical: AP.s3),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: Text(label, style: const TextStyle(fontSize: 12.5, color: AP.t2))),
                        const SizedBox(width: AP.s3),
                        Expanded(
                          flex: 3,
                          child: Text(
                            value.isEmpty ? l.notRecorded : value,
                            style: TextStyle(fontSize: 14, color: value.isEmpty ? AP.t3 : AP.t1),
                          ),
                        ),
                      ],
                    ),
                  ),
              ]),
              const SizedBox(height: AP.s3),
              ApButton(l.editDetails, icon: TI.pencil, kind: BtnKind.secondary, onPressed: () => context.go('/company/edit')),
              if (activities.isNotEmpty) ...[
                ApSectionTitle(l.activities),
                CardList([for (final a in activities) Padding(padding: const EdgeInsets.all(AP.s4), child: Text('$a'))]),
              ],
              if (ScreenSize.of(context) == ScreenSize.tablet) const AreaMenu('/company'),
            ],
          );
        },
      ),
    );
  }
}
