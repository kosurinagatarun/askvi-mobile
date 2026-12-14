import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/api_client.dart';
import '../../core/prefs.dart';
import '../../core/push.dart' show messengerKey;
import '../../l10n/l10n.dart';
import '../auth/auth_repository.dart';
import '../workspace/workspace.dart';
import 'referrals.dart';

/// What the Play Store says brought this install, e.g. `utm_source=referral&askvi_ref=AB12CD`.
/// Null off Android, or when the Play Store cannot say.
final installReferrerProvider = Provider<Future<String?> Function()>(
  (ref) => () async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      return await const MethodChannel('askvi/install').invokeMethod<String>('referrer').timeout(const Duration(seconds: 10));
    } catch (_) {
      return null;
    }
  },
);

/// The referral code in a Play Store referrer, cleaned the way the server cleans it.
String? referralCodeIn(String? referrer) {
  if (referrer == null || referrer.isEmpty) return null;
  Map<String, String> fields;
  try {
    fields = Uri.splitQueryString(referrer.contains('askvi_ref%3D') ? Uri.decodeComponent(referrer) : referrer);
  } catch (_) {
    return null;
  }
  final code = (fields['askvi_ref'] ?? '').trim().toUpperCase().replaceAll(RegExp(r'[\s-]'), '');
  return RegExp(r'^[A-Z0-9]{4,16}$').hasMatch(code) ? code : null;
}

/// On a new install opened from a referral link, links the account to the referrer once,
/// right after the first sign-in. Nothing is shown unless it worked.
class ReferrerGate extends ConsumerStatefulWidget {
  const ReferrerGate({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<ReferrerGate> createState() => _ReferrerGateState();
}

class _ReferrerGateState extends ConsumerState<ReferrerGate> {
  bool _running = false;

  @override
  void initState() {
    super.initState();
    ref.listenManual(signedInProvider, (_, signedIn) {
      if (signedIn) _check();
    }, fireImmediately: true);
  }

  Future<void> _check() async {
    final prefs = ref.read(appPrefsProvider);
    if (_running || !prefs.referrer) return;
    _running = true;
    try {
      final code = referralCodeIn(await ref.read(installReferrerProvider)());
      if (code == null) return prefs.referrerDone();
      final answer = await ref.read(workspaceProvider).post('$referralsPath/claim', {'code': code, 'platform': 'android'});
      prefs.referrerDone();
      if (answer['ok'] == true && mounted) {
        ref.invalidate(remoteProvider(referralsPath));
        final l = lookupAppLocalizations(Localizations.maybeLocaleOf(messengerKey.currentContext ?? context) ?? const Locale('en'));
        messengerKey.currentState?.showSnackBar(SnackBar(content: Text(l.referAutoLinked)));
      }
    } on ApiException catch (e) {
      // No network or a server hiccup: tried again next time the app opens. Anything else is final.
      if (e.error != ApiError.offline && e.error != ApiError.unavailable && e.error != ApiError.signedOut) ref.read(appPrefsProvider).referrerDone();
    } catch (_) {
      // Tried again next time.
    } finally {
      _running = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
