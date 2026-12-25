import '../../core/web_link.dart';
import '../company/companies.dart';
import '../workspace/workspace.dart';
import 'package:flutter/material.dart';
import '../books/forms.dart' show confirmFirst;
import '../company/firm_access.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../design/tokens.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/states.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_repository.dart';
import 'nav.dart';
import 'section_add.dart' show IconTile;
import '../../design/icons.dart';

/// Placeholder for screens not built yet; each is tracked in the plan.
class ComingSoon extends StatelessWidget {
  const ComingSoon(this.label, {super.key, this.menuOf});
  final Label label;

  /// An area path: on screens without a side panel, list its pages below.
  final String? menuOf;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final title = label(l);
    final message = ApMessage(title: l.comingSoon(title), icon: TI.tools);
    return ApPage(
      title: title,
      child: menuOf == null || ScreenSize.of(context) == ScreenSize.desktop
          ? message
          : ApScroll(maxWidth: 640, children: [message, AreaMenu(menuOf!)]),
    );
  }
}

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final phone = ScreenSize.of(context) == ScreenSize.phone;
    return ApPage(
    title: phone ? l.navMenu : l.navMore,
    child: ApScroll(
      maxWidth: 640,
      children: [
        if (phone) ...[
          const _Me(),
          const SizedBox(height: AP.s3),
          _MenuCard([for (final row in [
            (TI.books, l.navBooks, l.menuBooksSub, '/books'),
            (TI.payroll, l.navPayroll, l.menuPayrollSub, '/books/payroll'),
            (TI.compliance, l.navCompliance, l.menuComplianceSub, '/company/compliance'),
            (TI.reports, l.navReports, l.menuReportsSub, '/books/reports'),
            (TI.documents, l.navDocuments, l.menuDocumentsSub, '/company/documents'),
            (TI.settings, l.menuCompany, l.menuCompanySub, '/more/company-settings'),
            (TI.help, l.menuHelp, l.menuHelpSub, '/more/help-support'),
          ]) if (pathOpen(firmOf(ref), row.$4)) row]),
          if (offersReferrals(ref)) ...[
            const SizedBox(height: AP.s3),
            _MenuCard([(TI.gift, l.navRefer, l.moreRefer, '/more/refer')]),
          ],
        ] else if (ScreenSize.of(context) == ScreenSize.tablet) ...[const AreaMenu('/more'), const SizedBox(height: 16)],
        // On a phone, sign out is with your profile, at the top.
        if (!phone) ApButton(context.l10n.signOut, icon: TI.signOut, kind: BtnKind.secondary, onPressed: () async { if (await confirmFirst(context, title: context.l10n.signOutAsk, body: context.l10n.signOutBody, action: context.l10n.signOut, icon: TI.signOut)) { ref.read(authRepositoryProvider).signOut(); } }),
      ],
    ),
    );
  }
}

class _Me extends ConsumerWidget {
  const _Me();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(remoteProvider('/profile')).value;
    final name = '${me?['name'] ?? ''}'.trim();
    final l = context.l10n;
    final initials = name.isEmpty ? '' : name.split(RegExp(r'\s+')).take(2).map((w) => w.characters.first.toUpperCase()).join();
    return ApCard(
      onTap: () => context.go('/more/settings'),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          CircleAvatar(radius: 20, backgroundColor: AP.ink, child: name.isEmpty ? const Icon(TI.people, size: 19, color: Colors.white) : Text(initials, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600))),
          const SizedBox(width: AP.s3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name.isEmpty ? l.groupYou : name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                Text(l.menuYouSub, style: TextStyle(fontSize: 12.5, color: AP.t3)),
              ],
            ),
          ),
          Icon(TI.chevronForward, size: 18, color: AP.t3),
        ],
      ),
    );
  }
}

/// The phone's Menu rows: a small icon tile, the name and a line about what is inside.
class _MenuCard extends StatelessWidget {
  const _MenuCard(this.rows, {this.push = false, this.onOpen});
  final List<(IconData, String, String?, String)> rows;

  /// Pages of this same tab open over this page, so going back returns here.
  final bool push;

  /// Website pages: opens the path instead of an app screen, and the arrow says it leaves the app.
  final void Function(String path)? onOpen;
  @override
  Widget build(BuildContext context) => OutlineCard(
    child: Column(
      children: [
        for (final (i, (icon, title, sub, path)) in rows.indexed) ...[
          if (i > 0) Divider(height: 1, indent: 58, color: AP.line),
          InkWell(
            onTap: () => onOpen != null ? onOpen!(path) : push && (path.startsWith('/more/') || path == '/legal') ? context.push(path) : context.go(path),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  children: [
                    IconTile(icon),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600)),
                          if (sub != null) Text(sub, style: TextStyle(fontSize: 12.5, color: AP.t3)),
                        ],
                      ),
                    ),
                    const SizedBox(width: AP.s2),
                    Icon(onOpen != null ? TI.externalLink : TI.chevronForward, size: 18, color: AP.t3),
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

/// Menu, Company settings: everything about the company itself.
class CompanySettingsScreen extends ConsumerWidget {
  const CompanySettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ApPage(
      title: l.menuCompany,
      child: ApScroll(
        maxWidth: 640,
        children: [
          _MenuCard(push: true, [
            (TI.company, l.navCompany, null, '/company'),
            for (final (path, sub) in [
              ('/company/people', null),
              ('/more/team', l.moreTeam),
              ('/more/billing', l.lightSubscriptionSub),
              ('/more/reminders', null),
              ('/more/books-settings', null),
              ('/books/payroll/settings', null),
              ('/more/api-keys', null),
            ])
              if (pathOpen(firmOf(ref), path))
              path == '/books/payroll/settings' ? (TI.payroll, l.payrollSettings, sub, path) : (pageAt(path).icon, pageAt(path).label(l), sub, path),
          ]),
          // Their own licence, visa and tax companies are kept on the website; this opens it signed in.
          const SizedBox(height: AP.s3),
          _MenuCard(
            [(TI.people, l.myProviders, l.myProvidersSub, '/app/providers')],
            onOpen: (path) {
              final id = ref.read(currentCompanyProvider)?.id;
              openWebPage(context, ref, id == null ? path : '$path?company=$id');
            },
          ),
        ],
      ),
    );
  }
}

/// Menu, Help and support: a person, a ticket, the guides and the legal pages.
class HelpSupportScreen extends StatelessWidget {
  const HelpSupportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ApPage(
      title: l.menuHelp,
      child: ApScroll(
        maxWidth: 640,
        children: [
          _MenuCard(push: true, [
            (TI.help, l.navHelp, l.moreHelp, '/more/help'),
            (TI.tickets, l.navSupport, l.moreSupport, '/more/support'),
            (TI.requests, l.navRequests, null, '/company/requests'),
            (TI.documents, l.legalTitle, null, '/legal'),
            (TI.about, l.navAbout, l.moreAbout, '/more/about'),
          ]),
        ],
      ),
    );
  }
}
