import 'package:askvi_app/features/vi/vi_table.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ViTableData _t(List<String> h, List<List<String>> r) => ViTableData(h, r);

void main() {
  test('splits prose and tables, leaves table-free text alone', () {
    expect(splitViBlocks('Just text\n\n- a\n- b').length, 1);
    final blocks = splitViBlocks('Intro\n\n| A | B |\n|---|---|\n| 1 | 2 |\n| 3 | 4 |\n\nAfter');
    expect(blocks.map((b) => b.table != null).toList(), [false, true, false]);
    expect(blocks[1].table!.rows, [['1', '2'], ['3', '4']]);
  });

  test('layout follows what the table holds', () {
    ViTableLayout of(List<String> h, List<List<String>> r) => classifyViTable(_t(h, r)).layout;
    expect(of(['Document', 'Expiry', 'Status'], [['Trade licence', '2027-03-01', 'Valid']]), ViTableLayout.cards);
    expect(of(['Employee', 'Designation', 'Visa expiry'], [['Emma Ashford', 'Accountant', '2027-01-02']]), ViTableLayout.cards);
    expect(of(['Obligation', 'Due date', 'Status'], [['VAT return', '2027-01-28', 'Due soon']]), ViTableLayout.cards);
    expect(of(['Invoice', 'Customer', 'Amount'], [['INV-1', 'Ashford', '1,200.00']]), ViTableLayout.compact);
    expect(of(['Account', 'Debit', 'Credit'], [['Cash', '10.00', '0.00']]), ViTableLayout.compact);
    expect(of(['Topic', 'Answer'], [['Zones', 'Several']]), ViTableLayout.table);
  });

  Future<void> pump(WidgetTester tester, ViTableData data, {List<String>? opened}) async {
    tester.view.physicalSize = const Size(375 * 2, 800 * 2);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(body: Padding(padding: const EdgeInsets.all(12), child: SingleChildScrollView(child: ViTableView(data: data, onOpen: opened?.add)))),
    ));
  }

  testWidgets('cards show title, badge and fields without overflow at 375 px', (tester) async {
    final opened = <String>[];
    await pump(
      tester,
      _t(['Document', 'Expiry', 'Status'], [
        ['[Trade licence – Ashford Trading LLC](/app/documents/1)', '2027-03-01', 'Valid'],
        ['Tenancy contract', '2026-12-30', 'Expiring soon'],
      ]),
      opened: opened,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Trade licence – Ashford Trading LLC'), findsOneWidget);
    expect(find.text('Valid'), findsOneWidget);
    expect(find.text('Expiry'), findsNWidgets(2));
    await tester.tap(find.text('Trade licence – Ashford Trading LLC'));
    expect(opened, ['/app/documents/1']);
  });

  testWidgets('a short table stays a table and wraps long text', (tester) async {
    await pump(
      tester,
      _t(['Customer', 'Amount', 'Status'], [
        ['Harrington Consulting Partners International', 'AED 3,150.50', 'Unpaid'],
      ]),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(Table), findsOneWidget);
    expect(find.byType(SingleChildScrollView).evaluate().length, 1); // only the test's own
    expect(find.text('Unpaid'), findsOneWidget);
  });

  testWidgets('on a phone a wide list becomes cards, never sliding sideways', (tester) async {
    final opened = <String>[];
    await pump(
      tester,
      _t(['Invoice', 'Customer', 'Issued', 'Due', 'Net', 'VAT', 'Total', 'Status'], [
        ['[INV-1](/app/invoices/1)', 'Ashford', '2026-11-01', '2026-12-01', '11,809.52', '590.48', '12,400.00', 'Overdue'],
      ]),
      opened: opened,
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(Table), findsNothing);
    expect(find.byType(SingleChildScrollView).evaluate().length, 1); // only the test's own
    expect(find.text('12,400.00'), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);
    await tester.tap(find.text('INV-1'));
    expect(opened, ['/app/invoices/1']);
  });
}
