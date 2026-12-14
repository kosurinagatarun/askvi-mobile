import 'dart:async';

import 'package:askvi_app/core/push.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_helpers.dart';
import 'workspace_test.dart' as ws show Fake;

class FakePush implements Push {
  final taps = StreamController<PushTarget>.broadcast();
  final notes = StreamController<PushNote>.broadcast();
  int started = 0;
  int stopped = 0;
  @override
  Future<String?> start() async {
    started++;
    return 'phone-address-1234567890';
  }

  @override
  Stream<String> get changed => const Stream.empty();
  @override
  Stream<PushTarget> get opened => taps.stream;
  @override
  Stream<PushNote> get arrived => notes.stream;
  @override
  Future<void> stop() async => stopped++;
}

void main() {
  testWidgets('the phone registers after sign-in only, and a tapped notice opens', (t) async {
    final push = FakePush();
    final fake = ws.Fake();
    await t.pumpWidget(
      ProviderScope(
        overrides: [pushProvider.overrideWithValue(push), workspaceProvider.overrideWithValue(fake)],
        child: const AskViApp(),
      ),
    );
    await t.pumpAndSettle();
    expect(push.started, 0);
    await signInDemo(t);
    expect(push.started, 1);
    expect(fake.posts.single.$1, '/push');
    expect(fake.posts.single.$2['token'], 'phone-address-1234567890');

    push.taps.add((kind: 'ticket', id: 'tkt-1'));
    await t.pumpAndSettle();
    expect(find.text('inv-0007.pdf'), findsOneWidget);
    expect(push.stopped, 0);
    expect(find.byType(Scaffold), findsWidgets);
  });

  testWidgets('a notice while the app is open sounds once, shows and opens', (t) async {
    final push = FakePush();
    var chimes = 0;
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          pushProvider.overrideWithValue(push),
          workspaceProvider.overrideWithValue(ws.Fake()),
          chimeProvider.overrideWithValue(() async => chimes++),
        ],
        child: const AskViApp(),
      ),
    );
    await t.pumpAndSettle();
    await signInDemo(t);
    push.notes.add((title: 'New reply on AV-TKT-1', body: 'The AskVi team replied.', target: (kind: 'ticket', id: 'tkt-1')));
    await t.pumpAndSettle();
    expect(chimes, 1);
    expect(find.text('New reply on AV-TKT-1'), findsOneWidget);
    await t.tap(find.byType(SnackBarAction));
    await t.pumpAndSettle();
    expect(find.text('inv-0007.pdf'), findsOneWidget);
  });
}
