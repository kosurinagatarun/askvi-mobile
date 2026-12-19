import 'package:askvi_app/features/support/help_billing_screens.dart';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workspace_test.dart' as ws show start, tap;

final l = lookupAppLocalizations(const Locale('en'));
Finder field(String label) => find.descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first, matching: find.byType(TextField)).first;

void main() {
  batch2();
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

  testWidgets('the subscription is view only: plan, status and usage, no card, invoices or prices', (t) async {
    await ws.start(t, '/more/billing');
    expect(find.text('AskVi ${BillingScreen.planName(l, 'business')}'), findsWidgets);
    expect(find.text(l.planActive), findsOneWidget);
    expect(find.text(l.usageAiRequests), findsWidgets);
    expect(find.text(l.paymentMethodTitle), findsNothing);
    expect(find.textContaining('4417'), findsNothing);
    expect(find.text('AV-2026-0112'), findsNothing);
    expect(find.textContaining('AED'), findsNothing);
  });
}

void batch2() {
  testWidgets('payroll settings are saved with the employer WPS ID, and a role can be changed', (t) async {
    final fake = await ws.start(t, '/books/payroll/settings');
    expect(find.text('accounts@alnoor.example'), findsOneWidget);
    await t.enterText(field(l.employerWpsId), '9876543210123');
    await t.drag(find.byType(Scrollable).last, const Offset(0, -1500));
    await t.pumpAndSettle();
    await ws.tap(t, find.text(l.save));
    final saved = fake.posts.single;
    expect(saved.$1, endsWith('/settings'));
    expect(saved.$2['employerWpsId'], '9876543210123');
    expect(saved.$2['divisor'], '30');
  });

  testWidgets('a payroll team role is changed through the settings route', (t) async {
    final fake = await ws.start(t, '/books/payroll/settings');
    await ws.tap(t, find.text('accounts@alnoor.example'));
    await ws.tap(t, find.widgetWithText(ApButton, l.save).last);
    expect(fake.posts.single.$2, {'action': 'team', 'userId': 'u2', 'role': 'finance_reviewer'});
  });

  testWidgets('an approved payroll can be flagged for correction with a reason', (t) async {
    final fake = await ws.start(t, '/books/payroll/runs/run-1');
    await t.drag(find.byType(Scrollable).last, const Offset(0, -1500));
    await t.pumpAndSettle();
    await ws.tap(t, find.widgetWithText(ApButton, l.markCorrection));
    await t.enterText(field(l.whatToCorrect), 'Wrong bonus');
    await ws.tap(t, find.widgetWithText(ApButton, l.markCorrection).last);
    expect(fake.posts.single.$2, {'action': 'correction', 'reason': 'Wrong bonus'});
  });

  testWidgets('a controlled revision is asked for first', (t) async {
    final fake = await ws.start(t, '/books/payroll/runs/run-1');
    await t.drag(find.byType(Scrollable).last, const Offset(0, -1500));
    await t.pumpAndSettle();
    await ws.tap(t, find.widgetWithText(ApButton, l.createRevision));
    expect(fake.posts, isEmpty);
    await ws.tap(t, find.widgetWithText(ApButton, l.createRevision).last);
    expect(fake.posts.single.$2, {'action': 'revise'});
  });

  testWidgets('a payment shows its proof file', (t) async {
    await ws.start(t, '/books/payroll/runs/run-1/payments');
    await t.drag(find.byType(Scrollable).last, const Offset(0, -1500));
    await t.pumpAndSettle();
    expect(find.textContaining('transfer-confirmation.pdf'), findsOneWidget);
  });
}
