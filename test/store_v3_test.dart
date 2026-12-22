// Raw app screens for the 1.0.6 store pictures (phone p, 7-inch s, 10-inch t). Runs only with SHOTS=1:
//   SHOTS=1 SHOT_DIR=/some/dir flutter test test/store_v3_test.dart
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:askvi_app/features/company/intake.dart';
import 'package:askvi_app/features/vi/vi_screen.dart' show viAskProvider, viFilePickerProvider, viPhotoPickerProvider;
import 'package:askvi_app/l10n/l10n.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart' show loadFonts, dir, on, shotKey;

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
  final l = lookupAppLocalizations(const Locale('en'));
  for (final (tag, size, ratio, top) in [('p', const Size(390, 844), 3.0, 40.0), ('s', const Size(600, 940), 2.0, 30.0), ('t', const Size(800, 1230), 2.0, 30.0)]) {
    Future<void> setUp(WidgetTester t) async {
      Directory(dir).createSync(recursive: true);
      await loadFonts();
      t.view.physicalSize = size * ratio;
      t.view.devicePixelRatio = ratio;
      t.view.padding = FakeViewPadding(top: top * ratio);
      t.view.viewPadding = FakeViewPadding(top: top * ratio);
      addTearDown(t.view.reset);
      await t.pumpWidget(RepaintBoundary(
        key: shotKey,
        child: ProviderScope(
          overrides: [
            licencePickerProvider.overrideWithValue(_Camera()),
            viFilePickerProvider.overrideWithValue(() async => PickedDocument('Quotation.pdf', Uint8List(2000))),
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

    Future<void> shot(WidgetTester t, String name) async {
      await t.pumpAndSettle();
      await t.runAsync(() async {
        final b = shotKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: ratio);
        final d = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/$tag-$name.png').writeAsBytesSync(d!.buffer.asUint8List());
      });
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

    testWidgets('store $tag pages', (t) async {
      await setUp(t);
      for (final (name, route) in [('home', '/home'), ('books', '/books'), ('invoice', '/books/invoices/inv-1'), ('payroll', '/books/payroll'), ('compliance', '/company/compliance')]) {
        await go(t, route);
        await shot(t, name);
      }
    }, skip: !on);

    testWidgets('store $tag approve', (t) async {
      await setUp(t);
      await go(t, '/home');
      await ask(t, 'Add a customer called Gulf Star Trading LLC');
      await shot(t, 'approve');
    }, skip: !on);

    testWidgets('store $tag figures', (t) async {
      await setUp(t);
      await go(t, '/home');
      await ask(t, 'What was my profit this year?');
      await shot(t, 'figures');
    }, skip: !on);

    testWidgets('store $tag attach', (t) async {
      await setUp(t);
      await go(t, '/vi');
      await t.enterText(find.byType(TextField).last, 'Create an invoice from this quotation for Gulf Star Trading LLC');
      await t.pumpAndSettle();
      await t.tap(find.byTooltip(l.viAttachMenu).last);
      await t.pumpAndSettle();
      await shot(t, 'attach');
    }, skip: !on);
  }
}
