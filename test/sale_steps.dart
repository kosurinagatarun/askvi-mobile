import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/books/sale_form.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// The steps of an invoice, estimate or sales receipt, as a person takes them.

Future<void> _tap(WidgetTester t, Finder finder) async {
  await t.ensureVisible(finder.first);
  await t.pumpAndSettle();
  await t.tap(finder.first);
  await t.pumpAndSettle();
}

Finder _field(String label) => find.descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first, matching: find.byType(TextField)).first;

/// Types a customer's name and uses it as written.
Future<void> typeCustomer(WidgetTester t, AppLocalizations l, String name) async {
  await _tap(t, find.widgetWithText(AddCard, l.addCustomer));
  await t.enterText(find.widgetWithText(TextField, l.saleTypeName), name);
  await t.pumpAndSettle();
  await _tap(t, find.text(l.saleUse(name)));
}

/// Adds an item that is not a saved product: described, counted and priced by hand.
Future<void> addOneTime(WidgetTester t, AppLocalizations l, String what, {String quantity = '1', required String price}) async {
  await _tap(t, find.text(l.addProduct).evaluate().isEmpty ? find.text(l.saleAnother) : find.text(l.addProduct));
  await _tap(t, find.text(l.saleOneTime));
  await t.enterText(_field(l.lineDescription), what);
  await t.enterText(_field(l.lineQuantity), quantity);
  await t.enterText(_field('${l.linePrice} (AED)'), price);
  await t.pumpAndSettle();
  await _tap(t, find.widgetWithText(ApButton, l.saleAdd));
}
