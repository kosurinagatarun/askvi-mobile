import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/env.dart';
import '../../core/prefs.dart';
import '../../l10n/l10n.dart';
import '../auth/auth_repository.dart';
import '../support/in_app_page.dart';
import '../workspace/workspace.dart' show toast;

/// Demo mode sends nothing anywhere, so it never asks.
final aiConsentNeededProvider = Provider<bool>((ref) => Env.hasApi);

/// Who the permission belongs to: the account id inside the access token.
Future<String> aiUserKey(WidgetRef ref) async {
  try {
    final token = await ref.read(authRepositoryProvider).accessToken();
    final part = token!.split('.')[1];
    final claims = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(part)))) as Map;
    return '${claims['sub']}';
  } catch (_) {
    return 'device';
  }
}

/// Asks, the first time, before anything goes to a third-party AI provider.
/// Nothing is allowed until the person taps Allow.
Future<bool> aiAllowed(BuildContext context, WidgetRef ref) async {
  if (!ref.read(aiConsentNeededProvider)) return true;
  final prefs = ref.read(appPrefsProvider);
  final key = await aiUserKey(ref);
  if (prefs.aiAllowed.contains(key)) return true;
  if (!context.mounted) return false;
  final l = context.l10n;
  final ok = await showDialog<bool>(
    context: context,
    useRootNavigator: true,
    builder: (dialog) => AlertDialog(
      title: Text(l.aiConsentTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.aiConsentBody),
            TextButton(
              onPressed: () => openAskViPage(dialog, ref, 'https://askvi.ae/privacy'),
              child: Text(l.privacyPolicy),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialog).pop(false), child: Text(l.notNow)),
        FilledButton(onPressed: () => Navigator.of(dialog).pop(true), child: Text(l.aiAllow)),
      ],
    ),
  );
  if (ok == true) {
    prefs.allowAi(key);
    return true;
  }
  if (context.mounted) toast(context, l.aiNotAllowed);
  return false;
}
