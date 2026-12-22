import 'package:askvi_app/design/tokens.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('follows the phone when it changes, and typed words stay', (t) async {
    addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
    await t.pumpWidget(const ProviderScope(child: AskViApp()));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, 'sara@example.com');
    Color ground() => Theme.of(t.element(find.byType(Scaffold).first)).scaffoldBackgroundColor;
    final light = ground();
    t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await t.pumpAndSettle();
    expect(AP.dark, true);
    expect(ground(), isNot(light));
    expect(find.text('sara@example.com'), findsOneWidget);
    t.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await t.pumpAndSettle();
    expect(ground(), light);
  });
}
