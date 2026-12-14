import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/main.dart';

void main() {
  testWidgets('welcome to demo sign-in to home', (t) async {
    await t.pumpWidget(const ProviderScope(child: AskViApp()));
    await t.pumpAndSettle();
    expect(find.text('Create account'), findsOneWidget);
    await t.tap(find.text('Sign in'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'sara@alnoor-trading.ae');
    await t.tap(find.text('Send code'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), '123456');
    await t.tap(find.text('Verify'));
    await t.pumpAndSettle();
    expect(find.text('What do you need today?'), findsOneWidget);
    expect(find.text('Payroll'), findsOneWidget);
  });

  testWidgets('button is disabled while loading', (t) async {
    var taps = 0;
    await t.pumpWidget(MaterialApp(home: Scaffold(body: ApButton('Go', loading: true, onPressed: () => taps++))));
    await t.tap(find.byType(ApButton));
    expect(taps, 0);
  });
}
