import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/books/sale_form.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'workspace_test.dart' as ws show start, tap;

// A bill and an expense, filled in one step at a time.

final l = lookupAppLocalizations(const Locale('en'));
Finder field(String label) => find.descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first, matching: find.byType(TextField)).first;

Future<void> item(WidgetTester t, String category, String price, {String? what, String? quantity}) async {
  await ws.tap(t, find.text(l.spendAddItem).evaluate().isEmpty ? find.text(l.spendAnother) : find.text(l.spendAddItem));
  await ws.tap(t, find.text(category));
  if (what != null) await t.enterText(field(l.lineDescription), what);
  if (quantity != null) await t.enterText(field(l.lineQuantity), quantity);
  await t.enterText(field('${l.linePrice} (AED)'), price);
  await t.pumpAndSettle();
  await ws.tap(t, find.widgetWithText(ApButton, l.saleAdd));
}

Future<void> number(WidgetTester t, String title, String text) async {
  await ws.tap(t, find.text(title));
  await t.enterText(field(l.supplierReference), text);
  await ws.tap(t, find.widgetWithText(ApButton, l.lightSave));
}

void main() {
  testWidgets('a bill starts with the supplier, then its items, and saves both VAT ways', (t) async {
    final fake = await ws.start(t, '/books/bills/new');
    expect(find.widgetWithText(AddCard, l.salesAddSupplier), findsOneWidget);
    expect(find.text(l.spendAddItem), findsNothing);
    await ws.tap(t, find.text(l.saveBill));
    expect(find.text(l.spendNeedSupplier), findsOneWidget);

    await ws.tap(t, find.text(l.salesAddSupplier));
    await ws.tap(t, find.text('Marina Print House'));
    await ws.tap(t, find.text(l.saveBill));
    expect(find.text(l.spendNeedItem), findsOneWidget);

    await item(t, 'Printing', '105', quantity: '2');
    await item(t, 'Other', '50', what: 'Courier');
    expect(find.text(l.spendItemsCount(2)), findsOneWidget);
    await ws.tap(t, find.text(l.saveBill));
    expect(find.text(l.referenceRule), findsOneWidget);
    expect(fake.posts, isEmpty);

    // VAT on top for the second item.
    await ws.tap(t, find.text('Courier'));
    await ws.tap(t, find.byType(Switch));
    await ws.tap(t, find.widgetWithText(ApButton, l.lightSave));
    await number(t, l.spendBillDetails, 'MPH-77');
    await ws.tap(t, find.text(l.saveBill));

    // The supplier was chosen from the list, so no second one is made.
    final (path, body) = fake.posts.first;
    expect(path, endsWith('/spend/drafts'));
    expect(body['partyId'], 'sup-2');
    final payload = body['payload'] as Map;
    expect(payload['supplierName'], 'Marina Print House');
    expect(payload['supplierInvoiceNumber'], 'MPH-77');
    expect(payload['paymentAccount'], isNull);
    expect(payload['lines'], [
      {'description': 'Printing', 'quantity': 2, 'unitMinor': 10500, 'taxMinor': 1000, 'category': 'Printing', 'vatTreatment': 'standard', 'amountMode': 'inclusive'},
      {'description': 'Courier', 'quantity': 1, 'unitMinor': 5000, 'taxMinor': 250, 'category': 'Other', 'vatTreatment': 'standard', 'amountMode': 'exclusive'},
    ]);
    expect(payload['netMinor'], 25000);
    expect(payload['taxMinor'], 1250);
    expect(payload['grossMinor'], 26250);
  });

  testWidgets('an expense: an item is left alone on cancel, removed on Remove, and saved with its account', (t) async {
    final fake = await ws.start(t, '/books/expenses/new');
    await ws.tap(t, find.text(l.salesAddSupplier));
    await t.enterText(find.widgetWithText(TextField, l.saleTypeName), 'Clifton Bakery');
    await t.pumpAndSettle();
    await ws.tap(t, find.text(l.saleUse('Clifton Bakery')));
    await item(t, 'Meals and entertainment', '42');
    await item(t, 'Training', '900');

    await ws.tap(t, find.text('Meals and entertainment'));
    await t.enterText(field('${l.linePrice} (AED)'), '9999');
    await t.pumpAndSettle();
    await ws.tap(t, find.byTooltip('Close'));
    expect(find.textContaining('9,999'), findsNothing);
    await ws.tap(t, find.text('Training'));
    await ws.tap(t, find.widgetWithText(ApButton, l.removeLabel));
    expect(find.text(l.spendItemsCount(1)), findsOneWidget);

    await number(t, l.spendExpenseDetails, 'R-15');
    expect(find.text(l.spendNumber('R-15')), findsOneWidget);
    await ws.tap(t, find.text(l.saveExpense));
    // A typed name that is not on file becomes a supplier first, as before.
    expect((fake.posts.first.$2['contact'] as Map)['legalName'], 'Clifton Bakery');
    final payload = fake.posts[1].$2['payload'] as Map;
    expect(payload['spendKind'], 'expense');
    expect(payload['paymentAccount'], isNotNull);
    expect(payload['grossMinor'], 4200);
  });

  testWidgets('a part quantity is refused on the item page', (t) async {
    await ws.start(t, '/books/bills/new');
    await ws.tap(t, find.text(l.salesAddSupplier));
    await ws.tap(t, find.text('Marina Print House'));
    await item(t, 'Printing', '10', quantity: '1.5');
    expect(find.text(l.spendWholeQuantity), findsOneWidget);
  });

  testWidgets('a new supplier goes straight on the bill', (t) async {
    final fake = await ws.start(t, '/books/bills/new');
    await ws.tap(t, find.text(l.salesAddSupplier));
    await ws.tap(t, find.text(l.spendNewSupplier));
    await t.enterText(field(l.supplierName), 'Bennett Studio');
    await t.enterText(field(l.addressLabel), 'Deira, Dubai');
    await ws.tap(t, find.text(l.save));
    expect(find.text('Bennett Studio'), findsOneWidget);
    expect(find.text(l.spendAddItem), findsOneWidget);
    expect(fake.posts.length, 1);
  });

  testWidgets('every step fits a small phone with text twice the size', (t) async {
    await ws.start(t, '/books/expenses/new');
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await t.pumpAndSettle();
    Future<void> go(Finder f) async {
      await t.scrollUntilVisible(f.first, 120, scrollable: find.byType(Scrollable).last);
      await ws.tap(t, f.first);
      expect(t.takeException(), isNull);
    }

    await go(find.text(l.salesAddSupplier));
    await go(find.text('Marina Print House'));
    await go(find.text(l.spendAddItem));
    await go(find.text('Printing'));
    await t.enterText(field('${l.linePrice} (AED)'), '1234567.89');
    await go(find.widgetWithText(ApButton, l.saleAdd));
    await go(find.text(l.spendExpenseDetails));
  });
}
