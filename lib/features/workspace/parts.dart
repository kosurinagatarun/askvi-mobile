import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../company/companies.dart';
import '../company/company_widgets.dart';
import 'labels.dart';
import 'workspace.dart';

/// Rows in one white card, divided by hairlines.
class CardList extends StatelessWidget {
  const CardList(this.rows, {super.key});
  final List<Widget> rows;
  @override
  Widget build(BuildContext context) => ApCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < rows.length; i++) ...[if (i > 0) const Divider(height: 1, color: AP.line2), rows[i]],
      ],
    ),
  );
}

String dayText(BuildContext context, Object? iso) {
  final day = DateTime.tryParse(iso is String ? iso : '');
  return day == null ? context.l10n.notRecorded : formatDay(context, day);
}

/// Keeps an English name and an Arabic date from scrambling each other on one line.
String joined(Iterable<Object?> parts) =>
    parts.where((p) => p != null && '$p'.isNotEmpty).map((p) => '\u2068$p\u2069').join(' · ');

/// One deadline from the home list: tap to open its company.
class DeadlineRow extends ConsumerWidget {
  const DeadlineRow(this.row, {super.key});
  final Json row;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final days = row['days'];
    final company = row['companyId'] as String?;
    return ApRow(
      title: deadlineLabel(l, row['kind'], row['title']),
      subtitle: joined([row['companyName'], row['person'], if (row['dueDate'] != null) dayText(context, row['dueDate']) else row['detail']]),
      icon: TI.calendarEvent,
      amber: row['band'] != 'upcoming' && row['band'] != 'next',
      trailing: days is int ? licenceBadge(l, days) : null,
      onTap: company == null
          ? null
          : () {
              ref.read(selectedCompanyIdProvider.notifier).select(company);
              context.go('/company');
            },
    );
  }
}

/// A page about the chosen company: handles loading companies, none yet, and the switcher.
class CompanyPage extends ConsumerWidget {
  const CompanyPage({super.key, required this.title, required this.body, this.actions});
  final String title;
  final Widget Function(Company company) body;
  final List<Widget> Function(Company company)? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final companies = ref.watch(companiesProvider);
    final company = ref.watch(currentCompanyProvider);
    return ApPage(
      title: title,
      actions: company == null ? const [] : actions?.call(company) ?? const [],
      child: ApAsync<List<Company>>(
        value: companies,
        onRetry: () => ref.invalidate(companiesProvider),
        data: (_) => company == null
            ? ApMessage(
                title: l.noCompanyTitle,
                body: l.noCompanyBody,
                icon: TI.company,
                action: l.addCompany,
                onAction: () => context.go('/company/add'),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: KeyedSubtree(key: ValueKey(company.id), child: body(company))),
                ],
              ),
      ),
    );
  }
}
