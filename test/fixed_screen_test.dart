import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a long page scrolls but does not stretch or bounce past its ends', (tester) async {
    await tester.pumpWidget(MaterialApp(
      scrollBehavior: const FixedScrollBehavior(),
      home: ListView(children: [for (var i = 0; i < 60; i++) SizedBox(height: 50, child: Text('row $i'))]),
    ));
    final top = tester.getTopLeft(find.text('row 0'));
    final gesture = await tester.startGesture(const Offset(400, 100));
    await gesture.moveBy(const Offset(0, 300));
    await tester.pump();
    expect(tester.getTopLeft(find.text('row 0')), top);
    expect(find.byType(StretchingOverscrollIndicator), findsNothing);
    await gesture.moveBy(const Offset(0, -500));
    await tester.pump();
    expect(tester.state<ScrollableState>(find.byType(Scrollable)).position.pixels, greaterThan(0));
    await gesture.up();
  });
}
