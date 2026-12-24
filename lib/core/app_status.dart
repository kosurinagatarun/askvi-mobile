import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../design/adaptive/states.dart';
import '../design/icons.dart';
import '../design/tokens.dart';
import '../design/widgets.dart';
import '../l10n/l10n.dart';
import 'env.dart';
import 'prefs.dart';

enum AppBlock { none, update, maintenance }

/// The server's answer: whether the app is stopped, and the newest build in this phone's store
/// when it is newer than this one (0 = nothing newer).
class AppCheck {
  const AppCheck(this.block, [this.newer = 0]);
  static const fine = AppCheck(AppBlock.none);
  final AppBlock block;
  final int newer;
}

/// Asks the server whether this version may carry on. Anything unclear means yes:
/// a server problem must never lock people out.
Future<AppCheck> fetchAppStatus({Dio? dio, int? build}) async {
  try {
    final client = dio ?? Dio(BaseOptions(baseUrl: Env.apiBase, connectTimeout: const Duration(seconds: 6), receiveTimeout: const Duration(seconds: 6)));
    final res = await client.get<Map<String, dynamic>>('/api/mobile/v1/status');
    if (res.data?['maintenance'] == true) return const AppCheck(AppBlock.maintenance);
    // iPhone and Android count their builds differently, so each can have its own number.
    final phone = defaultTargetPlatform == TargetPlatform.iOS ? 'Ios' : 'Android';
    final oldest = res.data?['minBuild$phone'] ?? res.data?['minBuild'];
    final newest = res.data?['latest$phone'];
    final mine = build ?? int.tryParse((await PackageInfo.fromPlatform()).buildNumber);
    if (mine == null) return AppCheck.fine;
    if (oldest is int && mine < oldest) return const AppCheck(AppBlock.update);
    return newest is int && mine < newest ? AppCheck(AppBlock.none, newest) : AppCheck.fine;
  } catch (_) {
    return AppCheck.fine;
  }
}

final appStatusProvider = Provider<Future<AppCheck> Function()>(
  (ref) => Env.hasApi ? fetchAppStatus : () async => AppCheck.fine,
);

/// AskVi's page in the phone's own store, or null where there is no store.
Uri? storePage() => switch (defaultTargetPlatform) {
  TargetPlatform.android => Uri.parse('https://play.google.com/store/apps/details?id=ae.askvi.app'),
  TargetPlatform.iOS => Uri.parse('https://apps.apple.com/app/id6849455274'),
  _ => null,
};

final openStoreProvider = Provider<Future<void> Function(Uri)>(
  (ref) => (uri) async {
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  },
);

/// How long opening the app may wait for the answer. Without one the app opens: a slow
/// connection must not lock people out, and the block still appears when the answer comes.
const statusWait = Duration(seconds: 4);

/// Puts "Update needed" or "Under maintenance" over the app. Asked at start, before any
/// screen is shown, and again on return. A newer version that is not required is offered
/// in a small card, at most once a day.
class StatusGate extends ConsumerStatefulWidget {
  const StatusGate({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<StatusGate> createState() => _StatusGateState();
}

class _StatusGateState extends ConsumerState<StatusGate> {
  AppBlock _block = AppBlock.none;
  int _newer = 0;
  bool _waiting = Env.hasApi;
  Timer? _patience;
  late final _life = AppLifecycleListener(onResume: _ask);

  @override
  void initState() {
    super.initState();
    _life;
    if (_waiting) _patience = Timer(statusWait, _open);
    _ask().whenComplete(_open);
  }

  void _open() {
    _patience?.cancel();
    if (mounted && _waiting) setState(() => _waiting = false);
  }

  Future<void> _ask() async {
    final check = await ref.read(appStatusProvider)();
    if (!mounted) return;
    final offer = check.newer > 0 && storePage() != null && ref.read(appPrefsProvider).mayOfferUpdate(check.newer, DateTime.now()) ? check.newer : 0;
    if (check.block != _block || offer != _newer) {
      setState(() {
        _block = check.block;
        _newer = offer;
      });
    }
  }

  /// Later, or off to the store: quiet until tomorrow either way.
  void _answered({bool update = false}) {
    ref.read(appPrefsProvider).updateOffered(_newer, DateTime.now());
    setState(() => _newer = 0);
    if (update) ref.read(openStoreProvider)(storePage()!);
  }

  @override
  void dispose() {
    _patience?.cancel();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_waiting) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    // The app keeps its place in the tree, so typed text stays when the card comes and goes.
    if (_block == AppBlock.none) {
      return Stack(children: [widget.child, if (_newer > 0) _UpdateCard(onLater: _answered, onUpdate: () => _answered(update: true))]);
    }
    final update = _block == AppBlock.update;
    final store = update ? storePage() : null;
    return Scaffold(
      body: SafeArea(
        child: ApMessage(
          title: update ? l.updateNeededTitle : l.maintenanceTitle,
          body: update ? l.updateNeededBody : l.maintenanceBody,
          icon: update ? TI.download : TI.settings,
          action: store == null ? l.retry : l.updateNow,
          onAction: store == null ? _ask : () => ref.read(openStoreProvider)(store),
        ),
      ),
    );
  }
}

/// "A new version is ready", over whatever is on screen.
class _UpdateCard extends StatelessWidget {
  const _UpdateCard({required this.onLater, required this.onUpdate});
  final VoidCallback onLater;
  final VoidCallback onUpdate;
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Positioned.fill(
      child: BlockSemantics(
        child: Material(
          color: Colors.black54,
          child: SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AP.s4),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: OutlineCard(
                    padding: const EdgeInsets.all(AP.s5),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l.updateReadyTitle, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Text(l.updateReadyBody, style: TextStyle(color: AP.t2, height: 1.45, fontSize: 14.5)),
                        const SizedBox(height: AP.s4),
                        ApButton(l.updateNow, icon: TI.download, onPressed: onUpdate),
                        const SizedBox(height: 8),
                        ApButton(l.updateLater, kind: BtnKind.secondary, onPressed: onLater),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
