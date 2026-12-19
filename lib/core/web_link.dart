import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../features/workspace/workspace.dart';
import '../l10n/l10n.dart';

/// Opens a page of the website, already signed in: the server makes a single-use
/// link (5 minutes) and the phone's browser opens it. Errors are shown plainly.
Future<void> openWebPage(BuildContext context, WidgetRef ref, String path) async {
  final l = context.l10n;
  final navigator = Navigator.of(context, rootNavigator: true);
  var showing = true;
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (_) => const PopScope(canPop: false, child: Center(child: CircularProgressIndicator())),
  ).whenComplete(() => showing = false);
  void closeBusy() {
    if (showing && navigator.mounted) navigator.pop();
  }

  var url = '';
  final ok = await attempt(context, () async {
    final answer = await ref.read(workspaceProvider).post('/links/web', {'path': path});
    url = '${answer['url'] ?? ''}';
  });
  closeBusy();
  if (!ok || !context.mounted) return;
  final uri = Uri.tryParse(url);
  if (uri == null || !(uri.isScheme('https') || uri.isScheme('http')) || !await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    if (context.mounted) toast(context, l.cannotOpen);
  }
}
