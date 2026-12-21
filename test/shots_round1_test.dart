// Pictures of Round 1 (welcome, bar, quick actions, hold menu). SHOTS=1 SHOT_DIR=... flutter test test/shots_round1_test.dart
import 'dart:io';
import 'package:askvi_app/design/widgets.dart';
import 'dart:ui' as ui;
import 'package:askvi_app/design/icons.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart' show loadFonts;

final _dir = Platform.environment['SHOT_DIR'] ?? '/tmp/shots-r1';
final _key = GlobalKey();

Future<void> _shot(WidgetTester t, String name) async {
  await t.pump(const Duration(milliseconds: 400));
  await t.runAsync(() async {
    final b = _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 2);
    final d = await img.toByteData(format: ui.ImageByteFormat.png);
    File('$_dir/$name.png').writeAsBytesSync(d!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('round 1 shots', (t) async {
    Directory(_dir).createSync(recursive: true);
    await loadFonts();
    t.view.physicalSize = const Size(390, 844) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(key: _key, child: const ProviderScope(child: AskViApp())));
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 600)));
    await t.pump();
    await _shot(t, 'welcome');
    await t.tap(find.byType(ApButton).first);
    await t.pumpAndSettle();
    await _shot(t, 'sheet');
    GoRouter.of(t.element(find.byType(Scaffold).first)).pop();
    await t.pumpAndSettle();
    await signInDemo(t);
    await _shot(t, 'home');
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/books');
    await t.pumpAndSettle();
    await _shot(t, 'books-top');
    // Scroll down: the bar should get small.
    final list = find.byWidgetPredicate((w) => w is Scrollable && w.axis == Axis.vertical).first;
    await t.drag(list, const Offset(0, -300));
    await t.pump(const Duration(milliseconds: 500));
    await _shot(t, 'books-scrolled');
    // Scroll back up: the bar returns.
    await t.drag(list, const Offset(0, 200));
    await t.pump(const Duration(milliseconds: 500));
    await _shot(t, 'books-up');
    // The plus opens quick actions.
    await t.tap(find.byIcon(TI.plus).last);
    await t.pump(const Duration(milliseconds: 500));
    await _shot(t, 'quick-actions');
    await t.tapAt(const Offset(195, 60));
    await t.pump(const Duration(milliseconds: 500));
    // Holding the Books tab shows its places.
    await t.longPress(find.byIcon(TI.booksFilled).first);
    await t.pump(const Duration(milliseconds: 500));
    await _shot(t, 'hold-books');
  }, skip: Platform.environment['SHOTS'] != '1');
}
