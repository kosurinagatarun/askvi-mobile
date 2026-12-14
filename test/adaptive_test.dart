import 'package:askvi_app/design/adaptive/list_detail.dart';
import 'package:askvi_app/design/adaptive/sheet.dart';
import 'package:askvi_app/design/adaptive/table.dart';
import 'package:askvi_app/design/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> show(WidgetTester t, Size size, Widget child) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(theme: buildTheme(), home: Scaffold(body: child)));
  await t.pumpAndSettle();
}

Widget listDetail() => ApListDetail<String>(
      items: const ['Licence', 'Lease'],
      idOf: (s) => s,
      titleOf: (s) => s,
      rowBuilder: (_, s, _) => Padding(padding: const EdgeInsets.all(16), child: Text(s)),
      detailBuilder: (_, s) => Text('About $s'),
      pickHint: 'Pick one',
    );

const table = ApTable(
  columns: [ApColumn('Invoice', flex: 2), ApColumn('Amount', numeric: true)],
  rows: [
    [Text('INV-1'), Text('AED 100.00')],
  ],
);

void main() {
  testWidgets('list and detail sit side by side when wide', (t) async {
    await show(t, const Size(1000, 700), listDetail());
    expect(find.text('Pick one'), findsOneWidget);
    await t.tap(find.text('Lease'));
    await t.pumpAndSettle();
    expect(find.text('About Lease'), findsOneWidget);
    expect(find.text('Licence'), findsOneWidget);
  });

  testWidgets('the detail opens on top when narrow', (t) async {
    await show(t, const Size(390, 700), listDetail());
    await t.tap(find.text('Lease'));
    await t.pumpAndSettle();
    expect(find.text('About Lease'), findsOneWidget);
    expect(find.text('Licence'), findsNothing);
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text('Licence'), findsOneWidget);
  });

  testWidgets('a table has headings when wide and labelled rows when narrow', (t) async {
    await show(t, const Size(900, 600), table);
    expect(t.getTopLeft(find.text('Amount')).dy, lessThan(t.getTopLeft(find.text('INV-1')).dy));
    await show(t, const Size(360, 600), table);
    expect(t.getTopLeft(find.text('Amount')).dy, greaterThan(t.getTopLeft(find.text('INV-1')).dy));
  });

  for (final (name, size, window, type) in [
    ('phone', const Size(390, 800), false, BottomSheet),
    ('desktop, as a drawer', const Size(1440, 900), false, ClipRRect),
    ('desktop, as a window', const Size(1440, 900), true, Dialog),
  ]) {
    testWidgets('a sheet on $name', (t) async {
      await show(
        t,
        size,
        Builder(builder: (c) => TextButton(onPressed: () => showApSheet<void>(c, title: 'Choose', window: window, builder: (_) => const Text('Body')), child: const Text('Open'))),
      );
      await t.tap(find.text('Open'));
      await t.pumpAndSettle();
      expect(find.byType(type), findsOneWidget);
      expect(find.text('Body'), findsOneWidget);
    });
  }
}
