import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/legal_signal.dart';
import '../workspace/workspace.dart';
import 'legal.dart';

/// Sits around the signed-in app: asks once after sign-in, and again whenever the
/// server refuses a request for want of an agreement.
class LegalWatcher extends ConsumerStatefulWidget {
  const LegalWatcher({super.key, required this.child});
  final Widget child;
  @override
  ConsumerState<LegalWatcher> createState() => _LegalWatcherState();
}

class _LegalWatcherState extends ConsumerState<LegalWatcher> {
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    legalRequired.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    legalRequired.removeListener(_check);
    super.dispose();
  }

  Future<void> _check() async {
    if (_busy || !mounted) return;
    _busy = true;
    try {
      final pending = await loadPending(ref.read(workspaceProvider), localeCode(context));
      if (pending.isNotEmpty && mounted) await context.push('/agreements');
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
