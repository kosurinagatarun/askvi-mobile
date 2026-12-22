import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/books/books_screens.dart';
import 'package:askvi_app/features/books/money.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workspace_test.dart' as ws show Fake, start, tap;

final l = lookupAppLocalizations(const Locale('en'));

void main() {
  test('money, typed prices, VAT and quarters', () {
    expect(money(525000), 'AED 5,250.00');
    expect(money(-5), '-AED 0.05');
    expect(cleanPrice('1,500.5'), '1500.5');
    expect(cleanPrice('١٢٫٥'), '12.5');
    expect(cleanPrice('01'), isNull);
    expect(cleanPrice('-2'), isNull);
    expect(filsOf('1500.5'), 150050);
    expect(vatOf(10, 'standard'), 1); // half a fils goes up, as on the server
    expect(vatOf(100000, 'exempt'), 0);
    expect(recentQuarters(DateTime(2026, 2, 10)).take(2), [('2026-01-01', '2026-03-31'), ('2025-10-01', '2025-12-31')]);
  });

  testWidgets('a new invoice is checked, totalled and sent once with its key', (t) async {
    final fake = await ws.start(t, '/books/invoices/new');
    await ws.tap(t, find.widgetWithText(ApButton, l.issueInvoice));
    expect(find.text(l.invoiceIncomplete), findsOneWidget);
    expect(fake.posts, isEmpty);

    Finder field(String label) => find.descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first, matching: find.byType(TextField)).first;
    await t.enterText(field(l.customerName), 'Gulf Star Supplies LLC');
    await t.enterText(field(l.lineDescription), 'Consulting');
    await t.enterText(field(l.lineQuantity), '2');
    await t.enterText(field('${l.linePrice} (AED)'), '1,000');
    await t.pumpAndSettle();
    expect(find.text('AED 2,100.00'), findsOneWidget);

    await ws.tap(t, find.widgetWithText(ApButton, l.issueInvoice));
    final (path, body) = fake.posts.single;
    expect(path, endsWith('/invoices'));
    expect(body['key'], startsWith('app-'));
    expect(body['lines'], [
      {'description': 'Consulting', 'quantity': 2, 'price': '1000', 'vat': 'standard'},
    ]);
    expect(find.text('Consulting, November'), findsOneWidget); // the saved invoice
  });

  testWidgets('issuing asks first', (t) async {
    final fake = await ws.start(t, '/books/invoices/inv-1', fake: Saved());
    await ws.tap(t, find.text(l.issueInvoice));
    await ws.tap(t, find.text(l.cancel));
    expect(fake.posts, isEmpty);
    await ws.tap(t, find.text(l.issueInvoice));
    await ws.tap(t, find.text(l.issueInvoice).last);
    expect(fake.posts.single.$2, {'confirmed': true});
  });

  testWidgets('a customer is added with the details the website expects', (t) async {
    final fake = await ws.start(t, '/books/customers');
    await ws.tap(t, find.text(l.addCustomer));
    await t.enterText(find.byType(TextField).first, 'New Client LLC');
    await ws.tap(t, find.text(l.save));
    expect(fake.posts, isEmpty); // the address is required
    await t.enterText(find.byType(TextField).at(1), 'Deira, Dubai');
    await ws.tap(t, find.text(l.save));
    final contact = fake.posts.single.$2['contact'] as Map;
    expect(contact['legalName'], 'New Client LLC');
    expect(contact['roles'], 'customer');
    expect(contact['country'], 'AE');
  });
}

class Saved extends ws.Fake {
  @override
  Future<Json> get(String path) async {
    final data = await super.get(path);
    return path.endsWith('/invoices/inv-1') ? {...data, 'status': 'saved', 'number': null} : data;
  }
}
