import 'package:askvi_app/core/env.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<int> ribbons(WidgetTester t, String base) async {
    await t.pumpWidget(Directionality(textDirection: TextDirection.ltr, child: TestServerMark(apiBase: base, child: const SizedBox())));
    return find.byWidgetPredicate((w) => w is Banner && w.message == 'TEST').evaluate().length;
  }

  testWidgets('only a build for another server carries the TEST ribbon', (t) async {
    expect(await ribbons(t, 'https://partners-test.askvi.ae/app-x'), 1);
    expect(await ribbons(t, Env.live), 0);
    expect(await ribbons(t, ''), 0);
  });
}
