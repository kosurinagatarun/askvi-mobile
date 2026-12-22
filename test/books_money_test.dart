import 'package:askvi_app/features/books/estimate_screens.dart';
import 'package:askvi_app/features/books/spend_screens.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workspace_test.dart' as ws show Fake, start, tap;

final l = lookupAppLocalizations(const Locale('en'));

class Books extends ws.Fake {
  final puts = <Json>[];
  @override
  Future<Json> put(String path, Json body) {
    puts.add(body);
    return super.put(path, body);
  }
}

Finder field(String label) => find.descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first, matching: find.byType(TextField)).first;

void main() {
  test('VAT inside or on top of an amount, and estimate numbers', () {
    expect(spendAmounts(21000, 'standard', true), (20000, 1000));
    expect(spendAmounts(10000, 'standard', false), (10000, 500));
    expect(spendAmounts(10000, 'exempt', true), (10000, 0));
    expect(nextEstimateNumber(const []), 'EST-1001');
    expect(nextEstimateNumber(const [{'number': 'EST-1007'}, {'number': 'other'}]), 'EST-1008');
    expect(estimateTotal(const {'discount': {}, 'lines': []}), isNull);
  });

  testWidgets('a payment cannot exceed what is owed, and is posted to the open period', (t) async {
    final fake = await ws.start(t, '/books/invoices/inv-1');
    await ws.tap(t, find.text(l.recordPayment));
    await t.enterText(field('${l.amountLabel} (AED)'), '9,999');
    await ws.tap(t, find.text(l.recordPayment).last);
    expect(fake.posts, isEmpty);
    await t.enterText(field('${l.amountLabel} (AED)'), '250.50');
    await ws.tap(t, find.text(l.recordPayment).last);
    final (path, body) = fake.posts.single;
    expect(path, endsWith('/journals'));
    expect(body['op'], 'post_payment');
    expect(body['direction'], 'customer');
    expect(body['amountMinor'], '25050');
    expect(body['periodId'], 'period-1');
    expect(body['cashAccountCode'], isNotEmpty);
  });

  testWidgets('an issued invoice offers its PDF', (t) async {
    await ws.start(t, '/books/invoices/inv-1');
    expect(find.text(l.lightPreview), findsOneWidget);
  });

  testWidgets('a scanned receipt fills the form, and saves with its VAT', (t) async {
    final fake = await ws.start(t, '/books/bills/new');
    await ws.tap(t, find.text(l.chooseReceipt));
    expect(find.text('City Stationery'), findsOneWidget);
    await ws.tap(t, find.text(l.saveBill));
    // City Stationery is new, so it is added as a supplier before the bill.
    expect(fake.posts.first.$1, endsWith('/contacts'));
    expect((fake.posts.first.$2['contact'] as Map)['defaultExpenseCategory'], isNotNull);
    final (path, body) = fake.posts[1];
    expect(path, endsWith('/spend/drafts'));
    expect(body['partyId'], 'sup-new');
    final payload = body['payload'] as Map;
    expect(payload['netMinor'], 20000);
    expect(payload['taxMinor'], 1000);
    expect(payload['grossMinor'], 21000);
    expect(payload['paymentAccount'], isNull);
  });

  testWidgets('a journal must balance before it is posted', (t) async {
    final fake = await ws.start(t, '/books/journals');
    await ws.tap(t, find.text(l.newJournal));
    await ws.tap(t, find.text(l.postJournal));
    expect(find.text(l.journalIncomplete), findsOneWidget);
    expect(fake.posts, isEmpty);
  });

  testWidgets('a sent estimate is accepted', (t) async {
    final fake = await ws.start(t, '/books/estimates', fake: Books()) as Books;
    await ws.tap(t, find.text('Gulf Star Supplies LLC'));
    await ws.tap(t, find.text(l.markAccepted));
    expect(fake.puts.single['status'], 'accepted');
  });
}
