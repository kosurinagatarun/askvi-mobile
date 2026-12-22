import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/sheet.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_repository.dart';
import '../books/forms.dart' show confirmFirst;
import '../workspace/workspace.dart';

/// "Delete account": says what goes, asks for a code from the account's email,
/// then erases and signs out.
class DeleteAccountButton extends StatelessWidget {
  const DeleteAccountButton({super.key});
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return TextButton.icon(
      icon: const Icon(TI.trash, size: 18),
      label: Text(l.deleteAccount),
      style: TextButton.styleFrom(foregroundColor: AP.neg),
      onPressed: () => showApSheet<void>(context, title: l.deleteAccount, builder: (_) => const _DeleteAccount()),
    );
  }
}

class _DeleteAccount extends ConsumerStatefulWidget {
  const _DeleteAccount();
  @override
  ConsumerState<_DeleteAccount> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends ConsumerState<_DeleteAccount> {
  final _code = TextEditingController();
  bool _sent = false;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    setState(() => _busy = true);
    final done = await attempt(context, () => ref.read(workspaceProvider).post('/account', {'action': 'code'}));
    if (!mounted) return;
    setState(() {
      _busy = false;
      _sent = _sent || done;
    });
  }

  /// Cancels the paid card plan here, as "Cancel plan" in Billing on the website: it runs to the end
  /// of the paid period and is not renewed. Nothing is bought. Then deletion can go on.
  Future<void> _cancelPlan() async {
    final l = context.l10n;
    final yes = await confirmFirst(context, title: l.cancelPlanTitle, body: l.cancelPlanBody, action: l.cancelPlanAction, danger: true);
    if (!yes || !mounted) return;
    setState(() => _busy = true);
    final done = await attempt(context, () => ref.read(workspaceProvider).post('/account', {'action': 'cancel_plans'}));
    if (!mounted) return;
    setState(() => _busy = false);
    if (!done) return;
    toast(context, l.cancelPlanDone);
    ref.invalidate(remoteProvider('/account'));
    ref.invalidate(remoteProvider('/billing'));
  }

  Future<void> _delete() async {
    final l = context.l10n;
    final code = _code.text.trim();
    if (!RegExp(r'^\d{6}$').hasMatch(code)) return toast(context, l.enterEmailCode);
    setState(() => _busy = true);
    final auth = ref.read(authRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final done = await attempt(context, () => ref.read(workspaceProvider).post('/account', {'action': 'delete', 'code': code}));
    if (!done) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    navigator.pop();
    await auth.signOut();
    messenger.showSnackBar(SnackBar(content: Text(l.accountDeleted)));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final note = TextStyle(color: AP.t2, fontSize: 13, height: 1.5);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ref
          .watch(remoteProvider('/account'))
          .when(
            loading: () => Text(l.loading, style: note),
            error: (_, _) => Column(
              children: [
                Text(l.deleteUnavailable, style: note),
                TextButton(onPressed: () => ref.invalidate(remoteProvider('/account')), child: Text(l.retry)),
              ],
            ),
            data: (data) {
              if (data['staff'] == true) return Text(l.deleteStaff, style: note);
              final erased = (data['erased'] as List? ?? const []).join('، ');
              final leaving = (data['leaving'] as List? ?? const []).join('، ');
              final plans = data['plans'] as Map? ?? const {};
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    erased.isEmpty ? l.deleteOnlyMe : l.deleteCompanies(erased),
                    style: note.copyWith(color: AP.neg, fontWeight: FontWeight.w600),
                  ),
                  if (leaving.isNotEmpty) ...[const SizedBox(height: AP.s2), Text(l.deleteLeaving(leaving), style: note)],
                  const SizedBox(height: AP.s2),
                  Text(l.deleteWarning, style: note),
                  // Neither payment stops by itself when the account goes.
                  if (plans['apple'] == true) ...[const SizedBox(height: AP.s2), Text(l.appleKeepsCharging, style: note.copyWith(color: AP.neg))],
                  if (plans['card'] == true) ...[const SizedBox(height: AP.s2), Text(l.cancelPlanFirst, style: note.copyWith(color: AP.neg))],
                  const SizedBox(height: AP.s4),
                  if (plans['card'] == true)
                    ApButton(l.cancelPlanAction, kind: BtnKind.secondary, loading: _busy, onPressed: _cancelPlan)
                  else if (_sent) ...[
                    ApField(label: l.emailCodeLabel, controller: _code, keyboard: TextInputType.number),
                    const SizedBox(height: AP.s3),
                    ApButton(l.deleteForGood, loading: _busy, onPressed: _delete),
                  ] else
                    ApButton(l.emailMeCode, kind: BtnKind.secondary, loading: _busy, onPressed: _sendCode),
                  const SizedBox(height: AP.s2),
                  ApButton(l.keepAccount, kind: BtnKind.ghost, onPressed: () => Navigator.pop(context)),
                ],
              );
            },
          ),
    );
  }
}
