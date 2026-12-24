import 'package:askvi_app/core/app_status.dart';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workspace_test.dart' as ws;

void main() {
  testWidgets('profile: a short mobile number is refused, a good one is saved', (t) async {
    final fake = await ws.start(t, '/more/profile');
    await t.enterText(find.byType(TextField).last, '12');
    await ws.tap(t, find.widgetWithText(ApButton, ws.l.save));
    expect(fake.posts, isEmpty);
    expect(find.text(ws.l.errMobile), findsOneWidget);
    await t.enterText(find.byType(TextField).last, '+971 50 765 4321');
    await ws.tap(t, find.widgetWithText(ApButton, ws.l.save));
    expect(fake.posts.single.$1, '/profile');
    expect(fake.posts.single.$2, {'name': 'Sara Mansour', 'phone': '+971 50 765 4321'});
  });

  testWidgets('switching one kind of notice off saves all three choices', (t) async {
    final fake = await ws.start(t, '/more/alerts');
    await ws.tap(t, find.text(ws.l.noticeTickets));
    expect(fake.posts.single.$1, '/notification-settings');
    expect(fake.posts.single.$2, {'requests': true, 'tickets': false, 'dates': true});
  });

  testWidgets('maintenance covers the app until a retry says it is over', (t) async {
    var block = AppBlock.maintenance;
    await t.pumpWidget(ProviderScope(overrides: [appStatusProvider.overrideWithValue(() async => AppCheck(block))], child: const AskViApp()));
    await t.pumpAndSettle();
    expect(find.text(ws.l.maintenanceTitle), findsOneWidget);
    block = AppBlock.none;
    await t.tap(find.text(ws.l.retry));
    await t.pumpAndSettle();
    expect(find.text(ws.l.maintenanceTitle), findsNothing);
  });
}
