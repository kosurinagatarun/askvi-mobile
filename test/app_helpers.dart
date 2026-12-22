import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/auth/auth_layout.dart';
import 'package:askvi_app/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// From the welcome screen to Home in demo mode, in any language.
Future<void> signInDemo(WidgetTester t) async {
  // Welcome is the login page: type the email, then Continue.
  await t.enterText(find.byType(TextField), 'sara@alnoor-trading.ae');
  final go = find.widgetWithText(ApButton, lookupAppLocalizations(Localizations.localeOf(t.element(find.byType(TextField)))).continueLabel);
  await t.ensureVisible(go);
  await t.pumpAndSettle();
  await t.tap(go);
  await t.pumpAndSettle();
  // The form is a sheet over the welcome screen, so look for its buttons only.
  final sheetButton = find.descendant(of: find.byType(AuthPage), matching: find.byType(ApButton)).first;
  await t.enterText(find.byType(TextField), '123456');
  await t.ensureVisible(sheetButton);
  await t.pumpAndSettle();
  await t.tap(sheetButton);
  await t.pumpAndSettle();
}
