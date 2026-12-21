// Pictures of the balloon screen in motion. SHOTS=1 SHOT_DIR=... ASKVI_BUBBLES=1 flutter test test/shots_balloons_test.dart
import 'dart:io';
import 'dart:ui' as ui;
import 'package:askvi_app/features/auth/welcome_screen.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'shots_test.dart' show loadFonts;

final _key = GlobalKey();
void main() {
  testWidgets('balloon shots', (t) async {
    if (Platform.environment['SHOTS'] != '1') return;
    final dir = Platform.environment['SHOT_DIR'] ?? '/tmp/shots-balloons';
    Directory(dir).createSync(recursive: true);
    await loadFonts();
    t.view.physicalSize = const Size(390, 844) * 2;
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    await t.pumpWidget(RepaintBoundary(key: _key, child: const ProviderScope(child: MaterialApp(localizationsDelegates: [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate], supportedLocales: AppLocalizations.supportedLocales, home: WelcomeScreen()))));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    var at = 0;
    for (final sec in [1, 3, 6, 10, 15, 19]) {
      for (; at < sec * 10; at++) {
        await t.pump(const Duration(milliseconds: 100));
      }
      await t.runAsync(() async {
        final b = _key.currentContext!.findRenderObject() as RenderRepaintBoundary;
        final img = await b.toImage(pixelRatio: 1);
        final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$dir/b$sec.png').writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  });
}
