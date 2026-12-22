import 'package:askvi_app/design/search_list.dart';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('money is found as typed, with or without the comma', () {
    expect(amountWords(125000), '1250.00 1,250.00');
    expect(amountWords(null), '');
  });

  testWidgets('a list is narrowed by words and by status, says when nothing is left, and comes back', (t) async {
    final l = lookupAppLocalizations(const Locale('en'));
    final rows = [
      {'name': 'Ashford Ltd', 'status': 'paid'},
      {'name': 'Harrington Ltd', 'status': 'unpaid'},
      {'name': 'Ashford Marine', 'status': 'unpaid'},
    ];
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SearchList(
          rows: rows,
          text: (r) => '${r['name']}',
          filters: [(l.statusUnpaid, (r) => r['status'] == 'unpaid'), (l.statusPaid, (r) => r['status'] == 'paid')],
          builder: (shown) => Column(children: [for (final r in shown) Text('${r['name']}')]),
        ),
      ),
    ));
    await t.enterText(find.byType(TextField), 'ltd ASH');
    await t.pumpAndSettle();
    expect(find.text('Ashford Ltd'), findsOneWidget);
    expect(find.text('Harrington Ltd'), findsNothing);
    await t.tap(find.text(l.statusUnpaid));
    await t.pumpAndSettle();
    expect(find.text(l.listNoMatch), findsOneWidget);
    await t.tap(find.widgetWithText(ApButton, l.listShowAll));
    await t.pumpAndSettle();
    expect(find.text('Ashford Ltd'), findsOneWidget);
    expect(find.text('Harrington Ltd'), findsOneWidget);
    await t.tap(find.text(l.statusUnpaid));
    await t.pumpAndSettle();
    expect(find.text('Ashford Ltd'), findsNothing);
    expect(find.text('Ashford Marine'), findsOneWidget);
  });
}
