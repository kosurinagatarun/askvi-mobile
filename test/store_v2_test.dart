// Raw phone pictures for the Play Store listing (1.0.6). Runs only with SHOTS=1:
//   SHOTS=1 SHOT_DIR=/some/dir flutter test test/store_v2_test.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:askvi_app/features/company/intake.dart';
import 'package:askvi_app/features/vi/vi_screen.dart' show viAskProvider, viFilePickerProvider, viPhotoPickerProvider;
import 'package:askvi_app/l10n/l10n.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart' show loadFonts, shot, dir, on, shotKey;

class _Camera implements LicencePicker {
  @override
  Future<PickedDocument?> gallery() async => null;
  @override
  bool get hasCamera => true;
  @override
  Future<PickedDocument?> camera() async => null;
  @override
  Future<PickedDocument?> file() async => null;
}

void main() {
  Future<void> start(WidgetTester t) async {
    Directory(dir).createSync(recursive: true);
    await loadFonts();
    t.view.physicalSize = const Size(1170, 2532); // 390 x 844 points
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(
      key: shotKey,
      child: ProviderScope(
        overrides: [
          licencePickerProvider.overrideWithValue(_Camera()),
          viFilePickerProvider.overrideWithValue(() async => PickedDocument('Quotation-Gulf-Star.pdf', Uint8List(2000))),
          viPhotoPickerProvider.overrideWithValue(() async => PickedDocument('IMG-quotation.jpg', Uint8List(2000))),
        ],
        child: const AskViApp(),
      ),
    ));
    await t.pumpAndSettle();
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/welcome');
    await t.pumpAndSettle();
    await signInDemo(t);
  }

  Future<void> go(WidgetTester t, String route) async {
    GoRouter.of(t.element(find.byType(Scaffold).first)).go(route);
    await t.pumpAndSettle();
  }

  Future<void> ask(WidgetTester t, String text) async {
    ProviderScope.containerOf(t.element(find.byType(Scaffold).first)).read(viAskProvider.notifier).ask(text);
    await go(t, '/vi');
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
  }

  testWidgets('store home', (t) async {
    await start(t);
    await go(t, '/home');
    await shot(t, 'store-1-home');
  }, skip: !on);

  testWidgets('store approve', (t) async {
    await start(t);
    await go(t, '/home');
    await ask(t, 'Add a customer called Gulf Star Trading LLC');
    await shot(t, 'store-2-approve');
  }, skip: !on);

  testWidgets('store figures', (t) async {
    await start(t);
    await go(t, '/home');
    await ask(t, 'What was my profit this year?');
    await shot(t, 'store-3-figures');
  }, skip: !on);

  testWidgets('store attach', (t) async {
    await start(t);
    await go(t, '/vi');
    await t.enterText(find.byType(TextField).last, 'Create an invoice from this quotation for Gulf Star Trading LLC');
    await t.pumpAndSettle();
    final l = lookupAppLocalizations(const Locale('en'));
    await t.tap(find.byTooltip(l.viAttachMenu).last);
    await t.pumpAndSettle();
    await shot(t, 'store-4-attach');
  }, skip: !on);

  testWidgets('store inbox', (t) async {
    await start(t);
    await go(t, '/home/inbox');
    await shot(t, 'store-5-inbox');
  }, skip: !on);
}
