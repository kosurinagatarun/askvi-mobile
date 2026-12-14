import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../design/chrome.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_repository.dart';
import 'device_lock.dart';
import '../../design/icons.dart';

/// Covers the whole app, dialogs included, until the device owner unlocks it.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate> {
  late final AppLifecycleListener _life;
  DateTime? _hiddenAt;

  /// Null until the setting has been read at start-up.
  bool? _locked;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    _life = AppLifecycleListener(onHide: () => _hiddenAt = DateTime.now(), onShow: _backAgain);
    _start();
  }

  Future<void> _start() async {
    final on = ref.read(signedInProvider) && await ref.read(deviceLockProvider).enabled();
    if (!mounted) return;
    setState(() => _locked = on);
    if (on) WidgetsBinding.instance.addPostFrameCallback((_) => _unlock());
  }

  Future<void> _backAgain() async {
    final since = _hiddenAt;
    _hiddenAt = null;
    if (since == null || !ref.read(signedInProvider) || DateTime.now().difference(since) < ref.read(lockAfterProvider)) return;
    if (await ref.read(deviceLockProvider).enabled() && mounted) {
      setState(() => _locked = true);
      _unlock();
    }
  }

  Future<void> _unlock() async {
    if (_asking || !mounted || _locked != true) return;
    _asking = true;
    final ok = await ref.read(deviceLockProvider).authenticate(context.l10n.unlockReason);
    _asking = false;
    if (ok && mounted) setState(() => _locked = false);
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(signedInProvider, (_, signedIn) {
      if (!signedIn && _locked == true) setState(() => _locked = false);
    });
    final signedIn = ref.watch(signedInProvider);
    final covered = signedIn && _locked != false;
    return Stack(children: [
      // Kept alive underneath, so a half-filled form is still there after unlocking.
      Offstage(offstage: covered, child: ExcludeFocus(excluding: covered, child: widget.child)),
      if (covered)
        _locked == null
            ? const ColoredBox(color: AP.canvas, child: SizedBox.expand())
            : ArtPage(
                ribbons: Ribbons.both,
                hero: 'lock',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(context.l10n.lockedTitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w300, letterSpacing: -.6)),
                    const SizedBox(height: 24),
                    ApButton(context.l10n.unlock, icon: TI.lockOpen, onPressed: _unlock),
                    const SizedBox(height: 8),
                    ApButton(context.l10n.signOut, icon: TI.signOut, kind: BtnKind.ghost, onPressed: () => ref.read(authRepositoryProvider).signOut()),
                  ],
                ),
              ),
    ]);
  }
}
