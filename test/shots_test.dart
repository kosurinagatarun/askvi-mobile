// Pictures of the app for design review. Runs only with SHOTS=1:
//   SHOTS=1 SHOT_DIR=/some/dir flutter test test/shots_test.dart
import 'dart:io';
import 'dart:ui' as ui;
import 'package:askvi_app/features/shell/nav.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';

final dir = Platform.environment['SHOT_DIR'] ?? '/tmp/shots';
final shotKey = GlobalKey();
final on = Platform.environment['SHOTS'] == '1';

Future<void> loadFonts() async {
  for (final f in {
    'Sora': ['300', '400', '500', '600', '700'],
    'Caveat': ['600'],
    'TablerIcons': [''],
    'TablerIconsFilled': [''],
  }.entries) {
    final l = FontLoader(f.key);
    for (final w in f.value) {
      final names = {'300': 'Light', '400': 'Regular', '500': 'Medium', '600': 'SemiBold', '700': 'Bold'};
      final file = f.key == 'Sora' ? 'Sora-${names[w]}.ttf' : f.key == 'Caveat' ? 'Caveat-600.ttf' : f.key == 'TablerIcons' ? 'TablerIcons.ttf' : 'TablerIcons-Filled.ttf';
      l.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$file').readAsBytesSync())));
    }
    await l.load();
  }
}

Future<void> shot(WidgetTester t, String name) async {
  await t.pumpAndSettle();
  await t.runAsync(() async {
    final b = shotKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 2);
    final d = await img.toByteData(format: ui.ImageByteFormat.png);
    File('$dir/$name.png').writeAsBytesSync(d!.buffer.asUint8List());
  });
}

void main() {
  final extra = [
    '/company/add', '/company/requests/req-1', '/books/invoices/new', '/books/invoices/inv-1', '/books/invoices/inv-eur', '/books/bills/b-2',
    '/books/receipts/new', '/books/receipts/rcpt-1', '/more/help/create-invoice', '/books/payroll/employees', '/books/payroll/employees/emp-1',
    '/books/payroll/runs/run-1', '/more/support/new', '/more/support/tkt-1',
  ];
  for (final (tag, size) in [('p', const Size(390, 844)), ('t', const Size(834, 1194)), ('l', const Size(1194, 834))]) {
    testWidgets('shots $tag', (t) async {
      Directory(dir).createSync(recursive: true);
      await loadFonts();
      debugDisableShadows = false;
      t.view.physicalSize = size * 2;
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      if (Platform.environment['DARK'] == '1') t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
      await t.pumpWidget(RepaintBoundary(key: shotKey, child: const ProviderScope(child: AskViApp())));
      await t.pumpAndSettle();
      await t.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      await t.pumpAndSettle();
      await shot(t, '$tag-welcome');
      await signInDemo(t);
      await shot(t, '$tag-home');
      final paths = [for (final a in navAreas) ...[a.path, ...a.pages.map((p) => p.path)], ...extra];
      for (final p in paths) {
        GoRouter.of(t.element(find.byType(Scaffold).first)).go(p);
        await shot(t, '$tag${p.replaceAll('/', '-')}');
      }
      debugDisableShadows = true;
    }, skip: !on);
  }
}
