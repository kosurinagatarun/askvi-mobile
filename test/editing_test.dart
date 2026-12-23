import 'dart:typed_data';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/books/sales_actions.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workspace_test.dart' as ws show Fake, start, tap;

final l = lookupAppLocalizations(const Locale('en'));
Finder field(String label) => find.descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first, matching: find.byType(TextField)).first;

/// Records changes as well as posts, and offers a saved invoice to change.
class Editing extends ws.Fake {
  Editing({this.adjusted = false});
  final bool adjusted;
  final patches = <(String, Json)>[];
  final puts = <(String, Json)>[];

  @override
  Future<Json> get(String path) async {
    final answer = await super.get(path);
    if (!path.startsWith('/books/') || !path.endsWith('/invoices/inv-1')) return answer;
    if (adjusted) {
      return {
        ...answer, 'status': 'saved', 'editable': true, 'termsDays': 14, 'revision': 3, 'currency': 'USD', 'discounted': true,
        'foreign': {'net': 180000, 'tax': 9000, 'total': 189000, 'asOf': '2026-12-01', 'rate': 3.6725},
        'lines': [{'description': 'Consulting', 'quantity': 2, 'unit': 90000, 'tax': 9000, 'vat': 'standard'}],
        'form': {'discount': {'type': 'percent', 'value': '10'}, 'lines': [{'description': 'Consulting', 'quantity': 2, 'price': '1000.00', 'vat': 'standard'}]},
      };
    }
    return {...answer, 'status': 'saved', 'editable': true, 'termsDays': 14, 'revision': 3};
  }

  @override
  Future<Json> patch(String path, Json body) {
    patches.add((path, body));
    return super.patch(path, body);
  }

  @override
  Future<Json> put(String path, Json body) {
    puts.add((path, body));
    return super.put(path, body);
  }
}

void main() {
  testWidgets('a saved invoice with a discount and a foreign currency is changed, sending prices as typed and the discount', (t) async {
    final fake = await ws.start(t, '/books/invoices/inv-1', fake: Editing(adjusted: true)) as Editing;
    // The detail shows the invoice's own currency.
    expect(find.textContaining('USD 1,800.00'), findsWidgets);
    await ws.tap(t, find.text(l.editInvoice));
    // The item opens with its price as typed, in the invoice's own currency; leaving it changes nothing.
    await ws.tap(t, find.text('Consulting'));
    expect(find.text('${l.linePrice} (USD)'), findsOneWidget);
    expect(find.text('1000.00'), findsOneWidget);
    await ws.tap(t, find.widgetWithText(ApButton, l.lightSave));
    await t.enterText(field('${l.discountLabel} (%)'), '15');
    await t.drag(find.byType(Scrollable).last, const Offset(0, -1500));
    await t.pumpAndSettle();
    await ws.tap(t, find.widgetWithText(ApButton, l.issueInvoice));
    final (_, body) = fake.puts.single;
    expect(body['discount'], {'type': 'percent', 'value': '15'});
    expect(body['lines'], [
      {'description': 'Consulting', 'quantity': 2, 'price': '1000.00', 'vat': 'standard'},
    ]);
  });

  testWidgets('a saved invoice is changed at the revision it was read', (t) async {
    final fake = await ws.start(t, '/books/invoices/inv-1', fake: Editing()) as Editing;
    await ws.tap(t, find.text(l.editInvoice));
    expect(find.text('Consulting, November'), findsOneWidget);
    await ws.tap(t, find.text('Consulting, November'));
    await t.enterText(field(l.lineQuantity), '6');
    await t.pumpAndSettle();
    // Typing does not rebuild the form from scratch.
    expect(t.testTextInput.isVisible, isTrue);
    await ws.tap(t, find.widgetWithText(ApButton, l.lightSave));
    await ws.tap(t, find.widgetWithText(ApButton, l.issueInvoice));
    final (path, body) = fake.puts.single;
    expect(path, endsWith('/invoices/inv-1'));
    expect(body['revision'], 3);
    expect(body['termsDays'], 14);
    expect(body['lines'], [
      {'description': 'Consulting, November', 'quantity': 6, 'price': '1000.00', 'vat': 'standard'},
    ]);
  });

  testWidgets('a saved bill keeps its receipt when changed', (t) async {
    final fake = await ws.start(t, '/books/bills', fake: Editing()) as Editing;
    await ws.tap(t, find.text('Marina Print House'));
    await ws.tap(t, find.text(l.editLabel));
    // The item opens on its own page: its price, VAT included.
    await ws.tap(t, find.textContaining('1 ×'));
    await t.enterText(field('${l.linePrice} (AED)'), '630');
    await ws.tap(t, find.widgetWithText(ApButton, l.lightSave));
    await ws.tap(t, find.text(l.saveChanges));
    final (path, body) = fake.patches.single;
    expect(path, endsWith('/spend/b-2/draft'));
    expect(body['expectedRevision'], 1);
    final payload = body['payload'] as Map;
    expect(payload['attachmentName'], 'print.pdf');
    expect(payload['grossMinor'], 63000);
  });

  testWidgets('removing a bill asks first', (t) async {
    final fake = await ws.start(t, '/books/bills');
    await ws.tap(t, find.text('Marina Print House'));
    await ws.tap(t, find.text(l.removeLabel));
    await ws.tap(t, find.text(l.cancel));
    expect(fake.posts, isEmpty);
    await ws.tap(t, find.text('Marina Print House'));
    await ws.tap(t, find.text(l.removeLabel));
    await ws.tap(t, find.text(l.removeLabel).last);
    expect(fake.posts.single.$1, endsWith('/spend/b-2/archive'));
  });

  testWidgets('a customer is changed without losing the rest', (t) async {
    final fake = await ws.start(t, '/books/customers', fake: Editing()) as Editing;
    await ws.tap(t, find.text('Gulf Star Supplies LLC'));
    await t.enterText(find.byType(TextField).first, 'Gulf Star Trading LLC');
    await ws.tap(t, find.text(l.saveChanges));
    final (path, body) = fake.patches.single;
    expect(path, endsWith('/contacts/cus-1'));
    final contact = body['contact'] as Map;
    expect(contact['legalName'], 'Gulf Star Trading LLC');
    expect(contact['email'], 'accounts@example.com');
    expect(contact['addressLine'], 'Deira, Dubai');
  });

  testWidgets('a payslip is saved as a PDF', (t) async {
    final saved = <String>[];
    final fake = await ws.start(t, '/books/payroll/runs/run-1/payslips', overrides: [
      fileSaverProvider.overrideWithValue((String name, Uint8List bytes) async {
        saved.add(name);
        return true;
      }),
    ]);
    await ws.tap(t, find.text('Priya Menon'));
    expect(find.text(l.totalEarnings), findsOneWidget);
    await ws.tap(t, find.text(l.lightDownload));
    expect(fake.posts.single.$1, endsWith('/payslips/emp-1'));
    expect(saved, ['sample.pdf']);
  });
}
