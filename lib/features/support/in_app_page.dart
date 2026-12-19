import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../l10n/l10n.dart';
import '../workspace/workspace.dart';

/// Opens one of AskVi's own reading pages (help, privacy, terms, referral terms) inside the app,
/// in the phone's in-app browser view (Custom Tabs / Safari view), so nobody is sent out to the website.
final inAppPageOpenerProvider = Provider<Future<bool> Function(Uri)>((ref) {
  final outside = ref.watch(linkOpenerProvider);
  return (uri) async {
    try {
      if (await supportsLaunchMode(LaunchMode.inAppBrowserView)) return await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    } on Object {
      // No in-app view on this device: open it the usual way.
    }
    return outside(uri);
  };
});

Future<void> openAskViPage(BuildContext context, WidgetRef ref, String url) async {
  final l = context.l10n;
  if (!await ref.read(inAppPageOpenerProvider)(Uri.parse(url)) && context.mounted) toast(context, l.cannotOpen);
}
