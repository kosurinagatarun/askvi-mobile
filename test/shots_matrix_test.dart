// Arabic, small phone, large text and tablet pictures: SHOTS=1 SHOT_DIR=/some/dir flutter test test/shots_matrix_test.dart
import 'dart:io';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart';

void main() {
  const paths = ['/home', '/books/invoices', '/books/invoices/inv-1', '/books/payroll/runs/run-1', '/company/documents', '/vi', '/more'];
  for (final (tag, size, lang, scale) in [
    ('ar', const Size(390, 844), 'ar', 1.0),
    ('small', const Size(320, 568), 'en', 1.0),
    ('big', const Size(390, 844), 'en', 1.6),
    ('tab', const Size(834, 1194), 'ar', 1.0),
  ]) {
    testWidgets('shots $tag', (t) async {
      Directory(dir).createSync(recursive: true);
      await loadFonts();
      final arabic = FontLoader('IBMPlexSansArabic');
      for (final f in Directory('assets/fonts').listSync().where((f) => f.path.contains('IBMPlexSansArabic') && f.path.endsWith('.ttf'))) {
        arabic.addFont(Future.value(ByteData.sublistView(File(f.path).readAsBytesSync())));
      }
      await arabic.load();
      debugDisableShadows = false;
      t.view.physicalSize = size * 2;
      t.view.devicePixelRatio = 2;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      t.platformDispatcher.localesTestValue = [Locale(lang)];
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(t.platformDispatcher.clearLocalesTestValue);
      await t.pumpWidget(RepaintBoundary(key: shotKey, child: const ProviderScope(child: AskViApp())));
      await t.pumpAndSettle();
      Future<void> pictures() async {
        await t.runAsync(() async {
          for (final e in find.byType(Image).evaluate()) {
            await precacheImage((e.widget as Image).image, e);
          }
        });
        await t.pumpAndSettle();
      }

      await pictures();
      await shot(t, '$tag-0-welcome');
      await signInDemo(t);
      for (final (i, p) in paths.indexed) {
        GoRouter.of(t.element(find.byType(Scaffold).first)).go(p);
        await t.pumpAndSettle();
        await pictures();
        await shot(t, '$tag-${i + 1}');
      }
      debugDisableShadows = true;
    }, skip: !on);
  }
}
