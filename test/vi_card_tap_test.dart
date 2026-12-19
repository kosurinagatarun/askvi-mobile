import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'workspace_test.dart' as ws show Fake;

void main() {
  testWidgets('Vi box: a tap anywhere on the white card starts typing', (t) async {
    t.view.physicalSize = const Size(390, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(overrides: [workspaceProvider.overrideWithValue(ws.Fake())], child: const AskViApp()));
    await t.pumpAndSettle();
    await signInDemo(t);
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/vi');
    await t.pumpAndSettle();
    final field = find.byType(TextField);
    // Put something in the box, then put the keyboard away: the box stays open with its draft.
    await t.enterText(field, 'Draft');
    await t.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pumpAndSettle();
    expect(t.widget<TextField>(field).focusNode!.hasFocus, false);
    // Empty space of the card, under the text and between the buttons.
    final rect = t.getRect(field);
    await t.tapAt(Offset(rect.center.dx, rect.bottom + 26));
    await t.pumpAndSettle();
    expect(t.widget<TextField>(field).focusNode!.hasFocus, true);
  });
}
