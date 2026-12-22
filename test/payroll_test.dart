import 'package:askvi_app/features/shell/section_add.dart';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workspace_test.dart' as ws show start, tap;

final l = lookupAppLocalizations(const Locale('en'));
Finder field(String label) => find.descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first, matching: find.byType(TextField)).first;

void main() {
  testWidgets('payroll is approved only after confirming', (t) async {
    final fake = await ws.start(t, '/books/payroll/runs/run-1');
    await ws.tap(t, find.text(l.approvePayroll));
    expect(find.textContaining('AED 12,500.00'), findsWidgets);
    await ws.tap(t, find.text(l.cancel));
    expect(fake.posts, isEmpty);
    await ws.tap(t, find.text(l.approvePayroll));
    await ws.tap(t, find.text(l.approvePayroll).last);
    expect(fake.posts.single.$2, {'action': 'approve', 'confirmed': true});
  });

  testWidgets('starting a month opens its run', (t) async {
    final fake = await ws.start(t, '/books/payroll');
    await ws.tap(t, find.byType(SectionAdd));
    await ws.tap(t, find.text(l.startPayroll));
    await ws.tap(t, find.text(l.notStarted).last);
    expect(fake.posts.single.$1, endsWith('/runs'));
    expect(find.text(l.netPay), findsOneWidget);
  });

  testWidgets('bonus and overtime are saved for one person', (t) async {
    final fake = await ws.start(t, '/books/payroll/runs/run-1');
    await ws.tap(t, find.text('Priya Menon'));
    await t.enterText(field(l.dayOvertime), '3');
    await t.enterText(field('${l.bonusLabel} (AED)'), '1,250.50');
    await ws.tap(t, find.text(l.save));
    final (path, body) = fake.posts.single;
    expect(path, endsWith('/runs/run-1/inputs'));
    expect(body['employeeId'], 'emp-1');
    expect(body['dayOtHours'], 3);
    expect(body['bonus'], '1250.50');
  });

  testWidgets('a payment needs the declaration before it is recorded', (t) async {
    final fake = await ws.start(t, '/books/payroll/runs/run-1/payments');
    await ws.tap(t, find.text(l.recordPayment));
    await t.enterText(field(l.bankOrExchange), 'Emirates NBD');
    await t.enterText(field(l.paymentReference), 'SAL-12');
    await ws.tap(t, find.text(l.recordPayment).last);
    expect(find.text(l.declareFirst), findsOneWidget);
    expect(fake.posts, isEmpty);
    await ws.tap(t, find.text(l.paymentDeclaration));
    await ws.tap(t, find.text(l.recordPayment).last);
    expect(fake.posts.single.$2['amount'], '12500.00');
    expect(fake.posts.single.$2['marks'], {'emp-1': 'paid'});
  });

  testWidgets('the gratuity calculator works from a person on the list', (t) async {
    final fake = await ws.start(t, '/books/gratuity');
    await ws.tap(t, find.text(l.calculateOne));
    expect(t.widget<ApButton>(find.widgetWithText(ApButton, l.calculate)).onPressed, isNull);
    await ws.tap(t, find.byType(DropdownButton<int>));
    await ws.tap(t, find.text('Priya Menon').last);
    await ws.tap(t, find.text(l.calculate));
    expect(find.text(l.serviceLabel), findsOneWidget);
    expect(find.text(l.done), findsOneWidget);
    expect(fake.gets.any((p) => p.contains('basic=8000')), isTrue);
  });
}
