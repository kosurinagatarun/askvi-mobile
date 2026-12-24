// Pictures of the provider steps: SHOTS=1 SHOT_DIR=/some/dir flutter test test/shots_providers_test.dart
import 'dart:io';
import 'package:askvi_app/core/prefs.dart';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/shell/section_add.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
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
    testWidgets('shots providers $tag', (t) async {
      final l = lookupAppLocalizations(Locale(lang));
      Directory(dir).createSync(recursive: true);
      await loadFonts();
      t.view.physicalSize = const Size(780, 1688);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      if (dark) t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
      final prefs = AppPrefs();
      await t.pumpWidget(RepaintBoundary(
        key: shotKey,
        child: ProviderScope(overrides: [
          workspaceProvider.overrideWithValue(ws.Fake()..firm = null),
          appPrefsProvider.overrideWithValue(prefs),
        ], child: const AskViApp()),
      ));
      await t.pumpAndSettle();
      await signInDemo(t);
      prefs.useLanguage(lang);
      await t.pump();
      // The other language's words load outside the test's own clock.
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pumpAndSettle();
      Future<void> press(Finder f) async {
        await t.tap(f);
        await t.pumpAndSettle();
      }

      GoRouter.of(t.element(find.byType(Scaffold).first)).go('/company/compliance');
      await t.pumpAndSettle();
      await t.drag(find.byType(Scrollable).first, const Offset(0, -900));
      await t.pumpAndSettle();
      await shot(t, '$tag-1-compliance');
      await press(find.byType(SectionAdd));
      await shot(t, '$tag-2-plus');
      await press(find.widgetWithText(ActionButton, l.navRequests));
      await shot(t, '$tag-3-first');
      await press(find.widgetWithText(ApButton, l.provAdd).last);
      await t.enterText(find.byType(TextField).at(0), 'Harrington Business Setup');
      await t.enterText(find.byType(TextField).at(1), 'claire@harrington.example');
      await t.enterText(find.byType(TextField).at(2), '+971 50 000 0000');
      await t.pumpAndSettle();
      await shot(t, '$tag-4-form');
      await press(find.widgetWithText(ApButton, l.provSave));
      await shot(t, '$tag-5-ask');
      await press(find.widgetWithText(ApButton, l.provAsk));
      await t.pump(const Duration(seconds: 6));
      await t.pumpAndSettle();
      await shot(t, '$tag-6-requests');
    }, skip: !on);
  }
}
