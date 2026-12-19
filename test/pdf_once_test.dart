import 'dart:typed_data';

import 'package:askvi_app/features/books/sales_actions.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_helpers.dart';
import 'light_app_test.dart' show open, tap;
import 'workspace_test.dart' as ws show Fake;

void main() {
  testWidgets('an invoice PDF is asked for once, however often it is opened', (t) async {
    final fake = ws.Fake();
    var opened = 0;
    await t.pumpWidget(ProviderScope(
      overrides: [
        workspaceProvider.overrideWithValue(fake),
        pdfWarmProvider.overrideWithValue(true),
        pdfOpenerProvider.overrideWithValue((String name, Uint8List bytes) async {
          opened++;
          return true;
        }),
      ],
      child: const AskViApp(),
    ));
    await t.pumpAndSettle();
    await signInDemo(t);
    await open(t, '/books/invoices/inv-1');
    int asked() => fake.posts.where((p) => p.$1.endsWith('/pdf')).length;
    expect(asked(), 1, reason: 'fetched while the page is read');
    for (var i = 0; i < 3; i++) {
      await tap(t, find.text('Preview'));
    }
    expect(opened, 3);
    expect(asked(), 1);
    await open(t, '/books/invoices');
    await open(t, '/books/invoices/inv-1');
    await tap(t, find.text('Preview'));
    expect(asked(), 1, reason: 'still kept after leaving and coming back');
  });
}
