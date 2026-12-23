import 'dart:typed_data';
import 'package:askvi_app/features/books/spend_screens.dart';
import 'package:askvi_app/features/company/intake.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart';
import 'workspace_test.dart' as ws show Fake, tap;

final l = lookupAppLocalizations(const Locale('en'));

/// A phone: camera, photos and files, each handing over a differently named file.
class Phone implements LicencePicker {
  final used = <String>[];
  Future<PickedDocument?> _give(String how, String name) async {
    used.add(how);
    return PickedDocument(name, Uint8List(10));
  }

  @override
  bool get hasCamera => true;
  @override
  Future<PickedDocument?> camera() => _give('camera', 'camera.jpg');
  @override
  Future<PickedDocument?> gallery() => _give('gallery', 'gallery.jpg');
  @override
  Future<PickedDocument?> file() => _give('file', 'invoice.pdf');
}

class Reader extends ws.Fake {
  Reader(this.extraction);
  final Json extraction;
  @override
  Future<Json> file(String path, PickedDocument document) async =>
      path.endsWith('/spend/extract') ? {'extraction': extraction} : await super.file(path, document);
}

Json read({Object? supplier, Object? number, Object? gross, Object? tax, String? currency = 'AED'}) => {
  'supplierName': {'value': supplier},
  'invoiceNumber': {'value': number},
  'grossMinor': {'value': gross},
  'taxMinor': {'value': tax},
  'lineDescription': {'value': supplier == null ? null : 'Copier paper'},
  'issueDate': {'value': supplier == null ? null : '2026-12-14'},
  'documentCurrency': currency,
};

Future<Phone> start(WidgetTester t, Json extraction, {bool dark = false}) async {
  final phone = Phone();
  if (on) await loadFonts();
  t.view.physicalSize = const Size(780, 1688);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  if (dark) t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
  addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
  await t.pumpWidget(RepaintBoundary(
    key: shotKey,
    child: ProviderScope(
      overrides: [workspaceProvider.overrideWithValue(Reader(extraction)), licencePickerProvider.overrideWithValue(phone)],
      child: const AskViApp(),
    ),
  ));
  await t.pumpAndSettle();
  await signInDemo(t);
  GoRouter.of(t.element(find.byType(Scaffold).first)).go('/books/expenses/new');
  await t.pumpAndSettle();
  return phone;
}

void main() {
  final good = read(supplier: 'Harrington Stationery LLC', number: 'HS/2026-0418', gross: 63000, tax: 3000);

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    for (final (label, how) in [(l.photographReceipt, 'camera'), (l.choosePhoto, 'gallery'), (l.chooseReceipt, 'file')]) {
      testWidgets('$how reads the receipt into the form', (t) async {
        final phone = await start(t, good);
        await ws.tap(t, find.text(label));
        expect(phone.used, [how]);
        expect(find.text('Harrington Stationery LLC'), findsOneWidget);
        expect(find.text(l.spendNumber('HS-2026-0418')), findsOneWidget);
        expect(find.text(l.receiptNotRead), findsNothing);
      }, variant: TargetPlatformVariant.only(platform));
    }
  }

  testWidgets('a file that could not be read says so, and does not claim it was', (t) async {
    await start(t, read());
    await ws.tap(t, find.text(l.choosePhoto));
    expect(find.text(l.receiptNotRead), findsOneWidget);
    expect(find.text(l.checkReading), findsNothing);
  });

  testWidgets('a foreign receipt asks for the amount in AED', (t) async {
    await start(t, read(supplier: 'Ashford Tools Inc', number: 'US-77', currency: 'USD'));
    await ws.tap(t, find.text(l.choosePhoto));
    expect(find.text(l.receiptForeign('USD')), findsOneWidget);
  });

  test('no VAT on the receipt means none is claimed', () {
    expect(readVat(good), 'standard');
    expect(readVat(read(gross: 5000, tax: 0)), 'out_of_scope');
    expect(readVat(read(gross: 5000)), 'out_of_scope');
    expect(readVat({...read(gross: 5000, tax: 0), 'lines': [{'vatTreatment': 'zero_rated'}]}), 'zero_rated');
    expect(cleanReference('#INV 12/7'), 'INV-12-7');
  });

  for (final dark in [false, true]) {
    final tag = dark ? 'dark' : 'light';
    testWidgets('shots receipt $tag', (t) async {
      await start(t, good, dark: dark);
      await shot(t, '$tag-scan-start');
      await ws.tap(t, find.text(l.choosePhoto));
      await shot(t, '$tag-scan-read');
    }, skip: !on);
    testWidgets('shots receipt unread $tag', (t) async {
      await start(t, read(), dark: dark);
      await ws.tap(t, find.text(l.choosePhoto));
      await shot(t, '$tag-scan-unread');
    }, skip: !on);
  }
}
