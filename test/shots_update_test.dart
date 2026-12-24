// Pictures of the update card: SHOTS=1 SHOT_DIR=/some/dir flutter test test/shots_update_test.dart
import 'dart:io';
import 'package:askvi_app/core/app_status.dart';
import 'package:askvi_app/core/prefs.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart';
import 'workspace_test.dart' as ws show Fake;

void main() {
  for (final (tag, dark, lang) in [('light', false, 'en'), ('dark', true, 'en'), ('arabic', false, 'ar')]) {
    testWidgets('shots update $tag', (t) async {
      Directory(dir).createSync(recursive: true);
      await loadFonts();
      t.view.physicalSize = const Size(780, 1688);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      if (dark) t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
      final prefs = AppPrefs();
      var newer = 0;
      await t.pumpWidget(RepaintBoundary(
        key: shotKey,
        child: ProviderScope(overrides: [
          workspaceProvider.overrideWithValue(ws.Fake()),
          appPrefsProvider.overrideWithValue(prefs),
          appStatusProvider.overrideWithValue(() async => AppCheck(AppBlock.none, newer)),
        ], child: const AskViApp()),
      ));
      await t.pumpAndSettle();
      await signInDemo(t);
      prefs.useLanguage(lang);
      GoRouter.of(t.element(find.byType(Scaffold).first)).go('/more/company-settings');
      await t.pumpAndSettle();
      await shot(t, '$tag-company-settings');
      newer = 51;
      for (final s in [AppLifecycleState.inactive, AppLifecycleState.hidden, AppLifecycleState.paused, AppLifecycleState.hidden, AppLifecycleState.inactive, AppLifecycleState.resumed]) {
        t.binding.handleAppLifecycleStateChanged(s);
      }
      await t.pumpAndSettle();
      await shot(t, '$tag-update');
    }, skip: !on);
  }
}
