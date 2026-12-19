import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/books/ledger_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'light_app_test.dart' show boot, tap;

void main() {
  test('a typed code is tidied, never refused', () {
    expect(cleanCode('EST NEW'), 'EST-NEW');
    expect(cleanCode('  est.new_1 '), 'EST-NEW-1');
    expect(cleanCode('#'), '');
    expect(cleanCode('A' * 40).length, 24);
  });

  testWidgets('a product with a space in its code is saved', (t) async {
    final ws = await boot(t, size: const Size(360, 800), path: '/books/products');
    await tap(t, find.widgetWithText(ApButton, 'Add product or service').first);
    final fields = find.byType(TextField);
    await t.enterText(fields.at(0), 'Establishment card');
    await t.enterText(fields.at(1), '500');
    await t.enterText(fields.at(2), 'EST NEW');
    await t.enterText(fields.at(3), 'establishment card Processing Fee');
    await tap(t, find.widgetWithText(ApButton, 'Save').last);
    final sent = ws.posts.singleWhere((p) => p.$1.endsWith('/items')).$2['item'] as Map;
    expect(sent['sku'], 'EST-NEW');
    expect(sent['name'], 'Establishment card');
    expect(sent['sellingPrice'], '500');
  });
}
