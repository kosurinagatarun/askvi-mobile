import 'package:flutter/material.dart';
import '../../design/chrome.dart';
import '../books/forms.dart' show confirmFirst;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/form_frame.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../home/invitation_banner.dart' show IncomingInvitations;
import '../vi/vi_chat.dart' show newViId;
import 'labels.dart';
import 'parts.dart';
import 'workspace.dart';

/// The roles the website can grant, in its order, when the server's list is not there.
const _fallbackRoles = ['partner', 'manager', 'accountant', 'compliance_manager', 'staff'];

String teamRoleName(AppLocalizations l, Object? role) => role == 'staff' ? l.teamRoleStaff : roleLabel(l, role);

String _roleNote(AppLocalizations l, String role) => switch (role) {
  'partner' => l.notePartner,
  'manager' => l.noteManager,
  'accountant' => l.noteAccountant,
  'staff' => l.teamNoteStaff,
  _ => l.noteCompliance,
};

/// Who can open this company, as the website's Team access shows it: your own invitations, active people, pending invitations.
class TeamScreen extends ConsumerWidget {
  const TeamScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return CompanyPage(
      title: l.navTeam,
      body: (company) => Remote(
        '/team?companyId=${company.id}',
        builder: (data, refresh) {
          final roles = rowsOf(data['roles']);
          final team = rowsOf(data['team']);
          // Older servers send no section: the website's rule is that invitations and "pending" rows wait.
          bool waiting(Json m) => m['section'] == 'pending' || (m['section'] == null && (m['kind'] == 'invitation' || m['status'] == 'pending'));
          final active = team.where((m) => !waiting(m)).toList();
          final pending = team.where(waiting).toList();

          Future<void> invite() async {
            final sent = await showApSheet<bool>(context, title: l.invitePerson, builder: (_) => _AccessForm(companyId: company.id, roles: roles));
            if (sent == true) await refresh();
          }

          Future<void> resend(Json member) async {
            var emailFailed = false;
            final done = await attempt(context, () async {
              final answer = await ref.read(workspaceProvider).post('/team', {
                'action': 'resend',
                'companyId': company.id,
                'id': member['id'],
                'email': member['email'],
                'role': member['accessRole'],
                'actions': member['actions'] ?? const <String>[],
              });
              emailFailed = answer['emailFailed'] == true;
            });
            if (!done || !context.mounted) return;
            toast(context, emailFailed ? l.inviteEmailFailed : l.teamResent);
            await refresh();
          }

          Future<void> end(Json member, {required bool invitation}) async {
            final who = '${member['displayName'] ?? member['email']}';
            final sure = await confirmFirst(
              context,
              title: invitation ? l.cancelInviteTitle : l.removeAccessTitle,
              body: invitation ? l.cancelInviteBody(who) : l.removeAccessBody(who, company.name),
              icon: invitation ? TI.mail : TI.people,
              action: invitation ? l.cancelInvite : l.removeAccess,
              danger: true,
            );
            if (!sure || !context.mounted) return;
            final done = await attempt(context, () async {
              await ref.read(workspaceProvider).post('/team', {
                'action': invitation ? 'revoke' : 'remove',
                'companyId': company.id,
                'id': member['id'],
                if (invitation) 'email': member['email'] else 'userId': member['userId'],
              });
            });
            if (done) await refresh();
          }

          String status(Json m) => switch (m['status']) {
            'active' || 'accepted' => l.teamActive,
            'pending' => l.teamPending,
            'expired' => l.teamExpired,
            _ => '${m['statusLabel'] ?? m['status']}',
          };

          Widget menu(Json m, {required bool invitation}) {
            final actions = <(String, IconData, VoidCallback, bool)>[
              if (invitation && m['canRevoke'] == true && data['invitationEnabled'] == true && _fallbackRoles.contains(m['accessRole'])) (l.teamResend, TI.send, () => resend(m), false),
              if (m['canRevoke'] == true && (invitation || m['userId'] != null)) (invitation ? l.cancelInvite : l.removeAccess, TI.close, () => end(m, invitation: invitation), true),
            ];
            final badge = ApBadge(status(m), kind: m['status'] == 'active' || m['status'] == 'accepted' ? BadgeKind.pos : BadgeKind.warn);
            if (actions.isEmpty) return badge;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: badge),
                PopupMenuButton<int>(
                  icon: Icon(TI.more, size: 18, color: AP.t2),
                  itemBuilder: (_) => [
                    for (var i = 0; i < actions.length; i++)
                      PopupMenuItem(
                        value: i,
                        child: Row(children: [Icon(actions[i].$2, size: 18, color: actions[i].$4 ? AP.neg : AP.t2), const SizedBox(width: AP.s2), Flexible(child: Text(actions[i].$1, style: TextStyle(color: actions[i].$4 ? AP.neg : null)))]),
                      ),
                  ],
                  onSelected: (i) => actions[i].$3(),
                ),
              ],
            );
          }

          String details(Json m) => joined([
            if (m['displayName'] != null) m['email'],
            m['kind'] == 'owner' ? l.roleOwner : teamRoleName(l, m['accessRole']),
            m['jobRole'],
          ]);

          return ApScroll(
            maxWidth: 720,
            onRefresh: refresh,
            children: [
              ApHero(title: l.navTeam, sub: l.teamSub),
              const SizedBox(height: AP.s3),
              // The website shows your own waiting invitations on this page too.
              const IncomingInvitations(),
              if (data['canManage'] != true)
                ApMessage(title: l.whoHasAccess, body: l.ownerOnly, icon: TI.lock)
              else ...[
                if (data['invitationEnabled'] == true) ...[ApButton(l.invitePerson, icon: TI.plus, onPressed: invite), const SizedBox(height: AP.s2)],
                ApSectionTitle(l.whoHasAccess),
                CardList([
                  if (active.isEmpty) ApRow(title: l.teamNoActive, icon: TI.team),
                  for (final m in active)
                    ApRow(
                      title: '${m['displayName'] ?? m['email']}',
                      subtitle: details(m),
                      icon: TI.team,
                      trailing: m['kind'] == 'owner' ? ApBadge(l.roleOwner, kind: BadgeKind.info) : menu(m, invitation: false),
                    ),
                ]),
                if (pending.isNotEmpty) ...[
                  ApSectionTitle(l.teamPendingTitle),
                  CardList([
                    for (final m in pending)
                      ApRow(title: '${m['email']}', subtitle: teamRoleName(l, m['accessRole']), icon: TI.mail, trailing: menu(m, invitation: true)),
                  ]),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Invite someone with a simple role. Detailed permissions stay on the website.
class _AccessForm extends ConsumerStatefulWidget {
  const _AccessForm({required this.companyId, required this.roles});
  final String companyId;
  final List<Json> roles;
  @override
  ConsumerState<_AccessForm> createState() => _AccessFormState();
}

class _AccessFormState extends ConsumerState<_AccessForm> {
  final _email = TextEditingController();
  String _role = 'manager';
  bool _busy = false;

  /// The same key goes with a retry, so one invitation is issued once.
  String _key = newViId();
  String _sent = '';

  List<String> get _roleIds => widget.roles.isEmpty ? _fallbackRoles : [for (final r in widget.roles) '${r['id']}'];

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l = context.l10n;
    final email = _email.text.trim().toLowerCase();
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) return toast(context, l.enterEmail);
    if ('$email $_role' != _sent) {
      _sent = '$email $_role';
      _key = newViId();
    }
    setState(() => _busy = true);
    var emailFailed = false;
    final done = await attempt(context, () async {
      final answer = await ref.read(workspaceProvider).post('/team', {
        'action': 'invite',
        'companyIds': [widget.companyId],
        'email': email,
        'assignments': [
          {'companyId': widget.companyId, 'role': _role, 'actions': const <String>[]},
        ],
        'idempotencyKey': _key,
      });
      emailFailed = answer['emailFailed'] == true;
    });
    if (!mounted) return;
    if (!done) return setState(() => _busy = false);
    toast(context, emailFailed ? l.inviteEmailFailed : l.inviteSent);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ApField(label: l.emailLabel, controller: _email, keyboard: TextInputType.emailAddress),
          const SizedBox(height: AP.s3),
          Text(l.accessLabel, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AP.t2)),
          const SizedBox(height: AP.s1),
          Wrap(
            spacing: AP.s2,
            runSpacing: AP.s2,
            children: [
              for (final role in _roleIds) ChoiceChip(label: Text(teamRoleName(l, role)), selected: _role == role, onSelected: (_) => setState(() => _role = role)),
            ],
          ),
          const SizedBox(height: AP.s2),
          Text(_roleNote(l, _role), style: TextStyle(color: AP.t2, fontSize: 13)),
          const SizedBox(height: AP.s2),
          Text(l.lightRolesOnWeb, style: TextStyle(color: AP.t3, fontSize: 12.5)),
          const SizedBox(height: AP.s4),
          FormFoot(main: ApButton(l.sendInvite, loading: _busy, onPressed: _send)),
        ],
      ),
    );
  }
}
