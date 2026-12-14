import 'package:flutter/material.dart';
import '../../design/chrome.dart';
import '../books/forms.dart' show confirmFirst;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/page.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/adaptive/states.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../vi/vi_chat.dart' show newViId;
import 'labels.dart';
import 'parts.dart';
import 'workspace.dart';

/// Staff access needs permissions picked one by one, which stays on the website.
const _roles = ['partner', 'manager', 'accountant', 'compliance_manager'];

String _roleNote(AppLocalizations l, String role) => switch (role) {
  'partner' => l.notePartner,
  'manager' => l.noteManager,
  'accountant' => l.noteAccountant,
  _ => l.noteCompliance,
};

/// Who can open this company; the owner invites and removes them.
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
          final team = rowsOf(data['team']);
          if (data['canManage'] != true) return ApMessage(title: l.whoHasAccess, body: l.ownerOnly, icon: TI.lock);

          Future<void> invite() async {
            final sent = await showApSheet<bool>(context, title: l.invitePerson, builder: (_) => _InviteForm(company.id));
            if (sent == true) await refresh();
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

          Widget? trailing(Json m) {
            final invitation = m['kind'] == 'invitation';
            final waiting = m['status'] != 'active' && m['status'] != 'accepted';
            final removable = m['canRevoke'] == true && (invitation ? m['status'] == 'pending' : m['userId'] != null);
            if (!waiting && !removable) return null;
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (waiting) ApBadge('${m['status']}', kind: BadgeKind.warn),
                if (removable)
                  IconButton(
                    tooltip: invitation ? l.cancelInvite : l.removeAccess,
                    icon: const Icon(TI.close, size: 18, color: AP.t2),
                    onPressed: () => end(m, invitation: invitation),
                  ),
              ],
            );
          }

          return ApScroll(
            maxWidth: 720,
            onRefresh: refresh,
            children: [
              ApHero(title: l.navTeam, sub: l.teamSub),
              const SizedBox(height: AP.s3),
              if (data['invitationEnabled'] == true) ...[ApButton(l.invitePerson, icon: TI.plus, onPressed: invite), const SizedBox(height: AP.s4)],
              ApSectionTitle(l.whoHasAccess),
              if (team.isNotEmpty)
                CardList([
                  for (final m in team)
                    ApRow(
                      title: '${m['displayName'] ?? m['email']}',
                      subtitle: joined([if (m['displayName'] != null) m['email'], roleLabel(l, m['accessRole']), m['jobRole']]),
                      icon: TI.team,
                      trailing: trailing(m),
                    ),
                ]),
              const SizedBox(height: AP.s3),
              Text(l.manageOnWeb, style: const TextStyle(color: AP.t2, fontSize: 12.5)),
            ],
          );
        },
      ),
    );
  }
}

class _InviteForm extends ConsumerStatefulWidget {
  const _InviteForm(this.companyId);
  final String companyId;
  @override
  ConsumerState<_InviteForm> createState() => _InviteFormState();
}

class _InviteFormState extends ConsumerState<_InviteForm> {
  final _email = TextEditingController();
  String _role = 'manager';
  bool _busy = false;

  /// The same key goes with a retry, so one invitation is issued once.
  String _key = newViId();
  String _sent = '';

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
          {'companyId': widget.companyId, 'role': _role, 'actions': <String>[]},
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
          Text(l.accessLabel, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500, color: AP.t2)),
          const SizedBox(height: AP.s1),
          Wrap(
            spacing: AP.s2,
            runSpacing: AP.s2,
            children: [
              for (final role in _roles)
                ChoiceChip(label: Text(roleLabel(l, role)), selected: _role == role, onSelected: (_) => setState(() => _role = role)),
            ],
          ),
          const SizedBox(height: AP.s2),
          Text(_roleNote(l, _role), style: const TextStyle(color: AP.t2, fontSize: 13)),
          const SizedBox(height: AP.s4),
          ApButton(l.sendInvite, loading: _busy, onPressed: _send),
        ],
      ),
    );
  }
}
