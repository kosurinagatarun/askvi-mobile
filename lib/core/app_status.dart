import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../design/adaptive/states.dart';
import '../design/icons.dart';
import '../l10n/l10n.dart';
import 'env.dart';

enum AppBlock { none, update, maintenance }

/// Asks the server whether this version may carry on. Anything unclear means yes:
/// a server problem must never lock people out.
Future<AppBlock> fetchAppBlock({Dio? dio, int? build}) async {
  try {
    final client = dio ?? Dio(BaseOptions(baseUrl: Env.apiBase, connectTimeout: const Duration(seconds: 6), receiveTimeout: const Duration(seconds: 6)));
    final res = await client.get<Map<String, dynamic>>('/api/mobile/v1/status');
    if (res.data?['maintenance'] == true) return AppBlock.maintenance;
    final oldest = res.data?['minBuild'];
    if (oldest is! int || oldest <= 0) return AppBlock.none;
    final mine = build ?? int.tryParse((await PackageInfo.fromPlatform()).buildNumber);
    return mine != null && mine < oldest ? AppBlock.update : AppBlock.none;
  } catch (_) {
    return AppBlock.none;
  }
}

final appStatusProvider = Provider<Future<AppBlock> Function()>(
  (ref) => Env.hasApi ? fetchAppBlock : () async => AppBlock.none,
);

/// Puts "Update needed" or "Under maintenance" over the app. Asked at start and on return.
class StatusGate extends ConsumerStatefulWidget {
  const StatusGate({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<StatusGate> createState() => _StatusGateState();
}

class _StatusGateState extends ConsumerState<StatusGate> {
  AppBlock _block = AppBlock.none;
  late final _life = AppLifecycleListener(onResume: _ask);

  @override
  void initState() {
    super.initState();
    _life;
    _ask();
  }

  Future<void> _ask() async {
    final block = await ref.read(appStatusProvider)();
    if (mounted && block != _block) setState(() => _block = block);
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    if (_block == AppBlock.none) return widget.child;
    final update = _block == AppBlock.update;
    return Scaffold(
      body: SafeArea(
        child: ApMessage(
          title: update ? l.updateNeededTitle : l.maintenanceTitle,
          body: update ? l.updateNeededBody : l.maintenanceBody,
          icon: update ? TI.download : TI.settings,
          action: l.retry,
          onAction: _ask,
        ),
      ),
    );
  }
}
