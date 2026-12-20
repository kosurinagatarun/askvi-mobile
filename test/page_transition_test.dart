import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:askvi_app/design/chrome.dart' show AppBackdrop;
import 'package:askvi_app/design/theme.dart';

void main() {
  testWidgets('Android: the old screen is not visible through the new one while it opens', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(),
      home: Builder(
        builder: (context) => Scaffold(
          backgroundColor: Colors.transparent,
          body: TextButton(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => const Scaffold(backgroundColor: Colors.transparent, body: Text('NEW')),
            )),
            child: const Text('OLD'),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('OLD'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    // The new page sits fully opaque (no fade) and carries its own ground.
    final fades = find.ancestor(of: find.text('NEW'), matching: find.byType(FadeTransition));
    for (final element in fades.evaluate()) {
      expect((element.widget as FadeTransition).opacity.value, 1.0);
    }
    expect(find.ancestor(of: find.text('NEW'), matching: find.byType(AppBackdrop)), findsWidgets);
    await tester.pumpAndSettle();
    expect(find.text('NEW'), findsOneWidget);
    debugDefaultTargetPlatformOverride = null;
  });
}
