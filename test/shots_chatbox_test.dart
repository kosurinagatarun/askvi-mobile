// Pictures of the Vi chat box for the owner. Runs only with SHOTS=1:
//   SHOTS=1 SHOT_DIR=/some/dir flutter test test/shots_chatbox_test.dart
import 'dart:io';
import 'dart:typed_data';
import 'package:askvi_app/features/company/intake.dart';
import 'package:askvi_app/features/vi/vi_screen.dart' show viFilePickerProvider, viPhotoPickerProvider;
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
  Future<PickedDocument?> camera() async => PickedDocument('IMG-20261215-WA0004.jpg', Uint8List(2000));
  @override
  Future<PickedDocument?> file() async => null;
}

void main() {
  testWidgets('Vi chat box', (t) async {
    Directory(dir).createSync(recursive: true);
    await loadFonts();
    // A common Android phone: 360 x 800 points.
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(
      key: shotKey,
      child: ProviderScope(
        overrides: [
          licencePickerProvider.overrideWithValue(_Camera()),
          viFilePickerProvider.overrideWithValue(() async => PickedDocument('Quotation-Gulf-Star.pdf', Uint8List(2000))),
          viPhotoPickerProvider.overrideWithValue(() async => PickedDocument('IMG-20261207-WA0027.jpg', Uint8List(2000))),
        ],
        child: const AskViApp(),
      ),
    ));
    await t.pumpAndSettle();
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/welcome');
    await t.pumpAndSettle();
    await signInDemo(t);
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/vi');
    await t.pumpAndSettle();
    final l = lookupAppLocalizations(const Locale('en'));
    await shot(t, 'new-1-empty');
    await t.enterText(find.byType(TextField).last, 'Please create an invoice for Gulf Star Trading LLC for consulting AED 1,500 plus VAT, due in 30 days, and email it to them');
    await t.pumpAndSettle();
    await shot(t, 'new-2-long-message');
    await t.tap(find.byTooltip(l.viAttachMenu).last);
    await t.pumpAndSettle();
    await shot(t, 'new-3-attach-menu');
    await t.tap(find.text(l.viAttachUploadPhoto).last);
    await t.pumpAndSettle();
    await t.tap(find.byTooltip(l.viAttachMenu).last);
    await t.pumpAndSettle();
    await t.tap(find.text(l.viAttachFromDocs).last);
    await t.pumpAndSettle();
    await shot(t, 'new-4-documents-picker');
    await t.tap(find.byType(CheckboxListTile).first);
    await t.pumpAndSettle();
    await t.tap(find.text(l.viDocsAttach(1)).last);
    await t.pumpAndSettle();
    await t.pump(const Duration(seconds: 1));
    await t.pumpAndSettle();
    await shot(t, 'new-5-files-attached');
  }, skip: !on);
}
