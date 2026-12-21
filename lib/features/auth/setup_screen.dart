import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:record/record.dart';
import '../../core/prefs.dart';
import '../../core/push.dart';
import '../../design/adaptive/breakpoints.dart';
import '../../design/chrome.dart';
import '../../design/ring_icon.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../lock/device_lock.dart';
import '../workspace/parts.dart';
import '../referrals/referrals.dart' show showReferralCodeSheet;
import '../company/companies.dart' show companiesProvider;

enum _Step { notify, camera, lock, done }

/// After the first sign-in: notifications, app lock, then in.
class SetupScreen extends ConsumerStatefulWidget {
  const SetupScreen({super.key});
  @override
  ConsumerState<SetupScreen> createState() => _SetupState();
}

class _SetupState extends ConsumerState<SetupScreen> {
  /// Only phones can receive notifications.
  _Step _step = !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS)
      ? _Step.notify
      : _Step.lock;
  bool _canLock = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    ref.read(deviceLockProvider).available().then((can) {
      if (!mounted) return;
      setState(() {
        _canLock = can;
        if (!can && _step == _Step.lock) _step = _Step.done;
      });
    });
  }

  void _afterNotify() => setState(() => _step = _isPhone ? _Step.camera : (_canLock ? _Step.lock : _Step.done));

  void _afterCamera() => setState(() => _step = _canLock ? _Step.lock : _Step.done);

  static bool get _isPhone => !kIsWeb && (defaultTargetPlatform == TargetPlatform.android || defaultTargetPlatform == TargetPlatform.iOS);

  Future<void> _allowCamera() async {
    setState(() => _busy = true);
    try {
      await AudioRecorder().hasPermission(); // the phone asks for the microphone here
    } catch (_) {}
    if (!mounted) return;
    _busy = false;
    _afterCamera();
  }

  Future<void> _allow() async {
    setState(() => _busy = true);
    try {
      await ref.read(pushProvider).start(); // the phone asks here
    } catch (_) {}
    if (!mounted) return;
    _busy = false;
    _afterNotify();
  }

  Future<void> _turnOnLock() async {
    final lock = ref.read(deviceLockProvider);
    if (!await lock.authenticate(context.l10n.unlockReason)) return;
    await lock.setEnabled(true);
    if (mounted) setState(() => _step = _Step.done);
  }

  void _finish(String path) {
    final router = GoRouter.of(context);
    ref.read(appPrefsProvider).setupDone();
    router.go(path);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final hasCompanies = (ref.watch(companiesProvider).value ?? const []).isNotEmpty;
    final (icon, amber, title, body, buttons) = switch (_step) {
      _Step.notify => (
        TI.bell,
        true,
        l.setupNotifyTitle,
        l.setupNotifyBody,
        [
          ApButton(l.allowNotificationsLabel, loading: _busy, onPressed: _allow),
          ApButton(l.notNow, kind: BtnKind.ghost, onPressed: _afterNotify),
        ],
      ),
      _Step.camera => (
        TI.camera,
        false,
        l.setupCameraTitle,
        l.setupCameraBody,
        [
          ApButton(l.continueLabel, loading: _busy, onPressed: _allowCamera),
          ApButton(l.notNow, kind: BtnKind.ghost, onPressed: _afterCamera),
        ],
      ),
      _Step.lock => (
        TI.lockOpen,
        false,
        l.setupLockTitle,
        l.setupLockBody,
        [
          ApButton(l.turnOn, onPressed: _turnOnLock),
          ApButton(l.notNow, kind: BtnKind.ghost, onPressed: () => setState(() => _step = _Step.done)),
        ],
      ),
      // A returning client (new phone or reinstall) already has companies: send them home, not to Add company.
      _Step.done when hasCompanies => (
        TI.check,
        true,
        l.setupBackTitle,
        l.setupBackBody,
        [
          ApButton(l.goHome, kind: BtnKind.amber, onPressed: () => _finish('/home')),
        ],
      ),
      _Step.done => (
        TI.check,
        true,
        l.setupDoneTitle,
        l.setupDoneBody,
        [
          ApButton(l.addCompany, kind: BtnKind.amber, icon: TI.plus, onPressed: () => _finish('/company/add')),
          ApButton(l.goHome, kind: BtnKind.ghost, onPressed: () => _finish('/home')),
          ApButton(l.haveCodeTitle, kind: BtnKind.ghost, icon: TI.gift, onPressed: () => showReferralCodeSheet(context)),
        ],
      ),
    };
    final script = switch (_step) {
      _Step.notify => l.handSetupNotify,
      _Step.camera => l.handSetupCamera,
      _Step.lock => l.handSetupLock,
      _Step.done => l.handSetupDone,
    };
    final actions = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final (i, button) in buttons.indexed) ...[if (i > 0) const SizedBox(height: 6), button]],
    );
    final phone = ScreenSize.of(context) == ScreenSize.phone;
    return ArtPage(
      ribbons: Ribbons.both,
      logo: false,
      photo: phone ? null : const AssetImage('assets/photos/vi.jpg'),
      footer: phone ? actions : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (phone) const SizedBox(height: 40),
          Center(child: ApRingIcon(icon, amber: amber, key: ValueKey(_step))),
          const SizedBox(height: AP.s5),
          Center(child: HandText(script)),
          Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, height: 1.15, fontWeight: FontWeight.w300, letterSpacing: -.6)),
          const SizedBox(height: AP.s2),
          Text(body, textAlign: TextAlign.center, style: const TextStyle(color: AP.t2, fontSize: 15, height: 1.55)),
          if (_step == _Step.camera) ...[
            const SizedBox(height: AP.s4),
            CardList([
              ApRow(title: l.cameraRowLabel, subtitle: l.cameraRowSub, icon: TI.camera),
              ApRow(title: l.micRowLabel, subtitle: l.micRowSub, icon: TI.microphone),
            ]),
          ],
          if (!phone) ...[const SizedBox(height: AP.s5), actions],
        ],
      ),
    );
  }
}
