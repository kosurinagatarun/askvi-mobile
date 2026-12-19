import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../books/forms.dart' show confirmFirst;
import '../company/companies.dart';
import '../workspace/labels.dart';
import '../workspace/parts.dart';
import '../workspace/workspace.dart';

const _path = '/team/invitations';

/// Invitations waiting for the signed-in person's email, with Accept and Decline, so nobody needs the website to join.
/// Shows nothing when there are none (or the server cannot say).
class IncomingInvitations extends ConsumerStatefulWidget {
  const IncomingInvitations({super.key, this.padded = false});

  /// Home lays its sections out edge to edge on a phone; this adds the side gutter there.
  final bool padded;
  @override
  ConsumerState<IncomingInvitations> createState() => _IncomingInvitationsState();
}

class _IncomingInvitationsState extends ConsumerState<IncomingInvitations> {
  String? _busy;

  Future<void> _answer(Json invite, bool accept) async {
    final l = context.l10n;
    final company = '${invite['companyName']}';
    if (!accept) {
      final sure = await confirmFirst(context, title: l.teamDeclineTitle, body: l.teamDeclineBody(company), action: l.teamDecline, icon: TI.mail, danger: true);
      if (!sure || !mounted) return;
    }
    setState(() => _busy = '${invite['id']}');
    String? companyId;
    final done = await attempt(context, () async {
      final answer = await ref.read(workspaceProvider).post('$_path/${invite['id']}', {'action': accept ? 'accept' : 'decline'});
      companyId = answer['companyId'] as String?;
    });
    if (!mounted) return;
    setState(() => _busy = null);
    if (!done) return;
    ref.invalidate(remoteProvider);
    if (accept) {
      // The company now opens like any other.
      ref.invalidate(companiesProvider);
      if (companyId != null) ref.read(selectedCompanyIdProvider.notifier).select(companyId!);
    }
    toast(context, accept ? l.teamAcceptedToast(company) : l.teamDeclinedToast);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final data = ref.watch(remoteProvider(_path)).value;
    final invites = rowsOf(data?['invitations']);
    if (invites.isEmpty) return const SizedBox.shrink();
    final open = data?['acceptanceEnabled'] == true;
    final gutter = widget.padded && ScreenSize.of(context) == ScreenSize.phone ? AP.s4 : 0.0;
    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, 0, gutter, AP.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ApSectionTitle(l.teamYourInvites),
          for (final i in invites)
            Padding(
              padding: const EdgeInsets.only(bottom: AP.s2),
              child: ApCard(
                padding: const EdgeInsets.all(AP.s4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: const BoxDecoration(color: AP.amberSoft, shape: BoxShape.circle),
                          child: const Icon(TI.mail, size: 19, color: AP.amberInk),
                        ),
                        const SizedBox(width: AP.s3),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(l.teamInviteTo('${i['companyName']}'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                              Text(
                                joined([i['email'], i['role'] == 'staff' ? l.teamRoleStaff : roleLabel(l, i['role']), i['permissions'], if (i['expiresAt'] != null) l.teamExpires(dayText(context, '${i['expiresAt']}'.split('T').first))]),
                                style: const TextStyle(fontSize: 12.5, color: AP.t3),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AP.s3),
                    if (!open)
                      Text(l.teamAcceptClosed, style: const TextStyle(fontSize: 13, color: AP.t2))
                    else
                      Row(
                        children: [
                          Expanded(child: ApButton(l.teamAccept, icon: TI.check, loading: _busy == '${i['id']}', onPressed: _busy == null ? () => _answer(i, true) : null)),
                          const SizedBox(width: AP.s2),
                          Expanded(child: ApButton(l.teamDecline, kind: BtnKind.secondary, onPressed: _busy == null ? () => _answer(i, false) : null)),
                        ],
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
