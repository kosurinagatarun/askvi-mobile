// Pictures of the plan limit: SHOTS=1 SHOT_DIR=/some/dir flutter test test/shots_upgrade_test.dart
import 'dart:io';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart';
import 'upgrade_test.dart' as up;
import 'workspace_test.dart' as ws show Fake;

void main() {
  for (final dark in [false, true]) {
    final tag = dark ? 'dark' : 'light';
    Future<void> start(WidgetTester t, String path, ws.Fake fake) async {
      Directory(dir).createSync(recursive: true);
      await loadFonts();
      t.view.physicalSize = const Size(780, 1688);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      if (dark) t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
      await t.pumpWidget(RepaintBoundary(key: shotKey, child: ProviderScope(overrides: [workspaceProvider.overrideWithValue(fake)], child: const AskViApp())));
      await t.pumpAndSettle();
      await signInDemo(t);
      GoRouter.of(t.element(find.byType(Scaffold).first)).go(path);
      await t.pumpAndSettle();
    }

    testWidgets('shots subscription $tag', (t) async {
      await start(t, '/more/billing', up.Billing(up.company(plan: up.plan('canceled'))));
      await shot(t, '$tag-subscription');
      await t.ensureVisible(find.widgetWithText(ApButton, up.l.upgradePlan));
      await t.pumpAndSettle();
      await t.tap(find.widgetWithText(ApButton, up.l.upgradePlan));
      await shot(t, '$tag-upgrade');
    }, skip: !on);

    testWidgets('shots chat limit $tag', (t) async {
      await start(t, '/vi', up.Limited());
      await t.enterText(find.byType(TextField).last, 'How much VAT do I owe?');
      await t.pumpAndSettle();
      await t.tap(find.byTooltip(up.l.viSend).last);
      await shot(t, '$tag-chat');
    }, skip: !on);
  }
}
