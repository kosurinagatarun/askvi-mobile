import 'package:askvi_app/design/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// From the welcome screen to Home in demo mode, in any language.
Future<void> signInDemo(WidgetTester t) async {
  // Welcome: Sign in is the first button.
  await t.ensureVisible(find.byType(ApButton).first);
  await t.tap(find.byType(ApButton).first);
  await t.pumpAndSettle();
  await t.enterText(find.byType(TextField), 'sara@alnoor-trading.ae');
  await t.ensureVisible(find.byType(ApButton).first);
  await t.pumpAndSettle();
  await t.tap(find.byType(ApButton).first); // the second is Google
  await t.pumpAndSettle();
  await t.enterText(find.byType(TextField), '123456');
  await t.ensureVisible(find.byType(ApButton).first);
  await t.pumpAndSettle();
  await t.tap(find.byType(ApButton).first); // the second is Google
  await t.pumpAndSettle();
}
