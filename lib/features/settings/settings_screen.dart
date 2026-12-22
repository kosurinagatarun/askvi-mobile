import 'package:flutter/material.dart';
import '../workspace/parts.dart';
import 'package:go_router/go_router.dart';
import '../../design/chrome.dart';
import '../books/forms.dart' show confirmFirst;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/adaptive/page.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_repository.dart';
import '../lock/device_lock.dart';
import 'company_contact.dart';
import 'delete_account.dart';

final _lockStateProvider = FutureProvider.autoDispose<(bool, bool)>((ref) async {
  final lock = ref.watch(deviceLockProvider);
  return (await lock.available(), await lock.enabled());
});

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final (available, enabled) = ref.watch(_lockStateProvider).value ?? (false, false);

    // Turning it on or off both need the device owner.
    Future<void> change(bool on) async {
      final lock = ref.read(deviceLockProvider);
      if (!await lock.authenticate(l.unlockReason)) return;
      await lock.setEnabled(on);
      ref.invalidate(_lockStateProvider);
    }

    return ApPage(
      title: l.navSettings,
      child: ApScroll(maxWidth: 640, children: [
        ApHero(title: l.navSettings),
        const SizedBox(height: AP.s3),
        ApSectionTitle(l.groupSecurity),
        ApCard(
          child: SwitchListTile(
            secondary: Icon(TI.lockOpen, color: AP.link2),
            title: Text(l.appLock, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            subtitle: Text(available ? l.appLockBody : l.appLockUnavailable, style: TextStyle(fontSize: 12.5, color: AP.t2)),
            value: enabled,
            onChanged: available ? change : null,
          ),
        ),
        const SizedBox(height: AP.s4),
        ApSectionTitle(l.groupAccount),
        CardList([ApRow(title: l.lightSettingsProfile, icon: TI.people, trailing: Icon(TI.chevronForward, color: AP.t3), onTap: () => context.go('/more/profile')), ApRow(title: l.navSecurity, icon: TI.lock, onTap: () => context.go('/more/security')), ApRow(title: l.inboxTitle, icon: TI.mail, onTap: () => context.go('/more/inbox'))]),
        const SizedBox(height: AP.s4),
        ApSectionTitle(l.groupApp),
        CardList([ApRow(title: l.navNotifications, icon: TI.bell, trailing: Icon(TI.chevronForward, color: AP.t3), onTap: () => context.go('/more/alerts')), ApRow(title: l.navLanguage, icon: TI.language, trailing: Icon(TI.chevronForward, color: AP.t3), onTap: () => context.go('/more/language'))]),
        const SizedBox(height: AP.s4),
        CardList([ApRow(title: l.legalTitle, icon: TI.documents, trailing: Icon(TI.chevronForward, color: AP.t3), onTap: () => context.push('/legal'))]),
        const CompanyContact(),
        const SizedBox(height: AP.s4),
        ApButton(l.signOut, icon: TI.signOut, kind: BtnKind.secondary, onPressed: () async { if (await confirmFirst(context, title: l.signOutAsk, body: l.signOutBody, action: l.signOut, icon: TI.signOut)) { ref.read(authRepositoryProvider).signOut(); } }),
        const SizedBox(height: AP.s6),
        const DeleteAccountButton(),
      ]),
    );
  }
}
