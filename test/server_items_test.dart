import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workspace_test.dart' as ws show start, tap;

final l = lookupAppLocalizations(const Locale('en'));
Finder field(String label) => find.descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first, matching: find.byType(TextField)).first;

void main() {
  testWidgets('a pay figure changed for one month is sent; figures left as the record has them are not', (t) async {
    final fake = await ws.start(t, '/books/payroll/runs/run-1');
    await ws.tap(t, find.text('Priya Menon'));
    // The record's own figures are filled in.
    expect(t.widget<TextField>(field('${l.basicPay} (AED)')).controller!.text, '8000.00');
    await t.enterText(field('${l.basicPay} (AED)'), '8,500');
    await t.drag(find.byType(SingleChildScrollView).last, const Offset(0, -700));
    await t.pumpAndSettle();
    await ws.tap(t, find.text(l.save));
    final body = fake.posts.single.$2;
    expect(body['salaryOverride'], {'basic': '8500', 'housing': '', 'transport': ''});
  });

  testWidgets('the gratuity figure is typed in by the owner and sent as typed', (t) async {
    final fake = await ws.start(t, '/books/gratuity');
    expect(find.text(l.setAsideLabel), findsWidgets);
    await ws.tap(t, find.text(l.recordSetAside));
    await t.enterText(field('${l.setAsideLabel} (AED)'), '25,000.50');
    await ws.tap(t, find.text(l.save));
    expect(fake.posts.single.$1, endsWith('/gratuity'));
    expect(fake.posts.single.$2, {'amount': '25000.50'});
  });

  testWidgets('a credit note takes a typed amount and works the VAT out from it', (t) async {
    final fake = await ws.start(t, '/books/invoices/inv-1');
    await ws.tap(t, find.text(l.creditNote));
    await t.enterText(field('${l.amountBeforeVat} (AED)'), '1000');
    await t.enterText(field(l.creditReason), 'Site visit cancelled');
    await t.pumpAndSettle();
    // The demo invoice is AED 5,000 plus AED 250 VAT: 1,000 carries 50.
    expect(find.text('AED 1,050.00'), findsWidgets);
    await ws.tap(t, find.widgetWithText(ApButton, l.issueCreditNote));
    await ws.tap(t, find.widgetWithText(ApButton, l.issueCreditNote).last);
    final draft = fake.posts.firstWhere((p) => p.$1.endsWith('documents/drafts')).$2;
    final payload = draft['payload'] as Map;
    expect(payload['netMinor'], 100000);
    expect(payload['taxMinor'], 5000);
    expect(payload['details'], {'notes': 'Site visit cancelled'});
    expect((payload['lines'] as List).single['unitMinor'], 100000);
  });

  testWidgets('more than the invoice cannot be credited', (t) async {
    final fake = await ws.start(t, '/books/invoices/inv-1');
    await ws.tap(t, find.text(l.creditNote));
    await t.enterText(field('${l.amountBeforeVat} (AED)'), '9000');
    await ws.tap(t, find.widgetWithText(ApButton, l.issueCreditNote));
    expect(find.text(l.creditTooMuch), findsOneWidget);
    expect(fake.posts, isEmpty);
  });

  testWidgets('billing shows the card and invoices the server reports', (t) async {
    await ws.start(t, '/more/billing');
    expect(find.text(l.paymentMethodTitle), findsOneWidget);
    expect(find.textContaining('4417'), findsOneWidget);
    expect(find.text('AV-2026-0112'), findsOneWidget);
  });
}
