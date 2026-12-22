import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'accessibility_test.dart' show paths;
import 'app_helpers.dart';

/// Every page on small and large phones and tablets, in English and Arabic, with larger text:
/// nothing may overflow or fail to draw.
void main() {
  const sizes = {
    'small phone': Size(320, 568),
    'phone': Size(390, 844),
    'large phone': Size(430, 932),
    'tablet': Size(834, 1194),
    'tablet wide': Size(1194, 834),
  };
  for (final MapEntry(key: name, value: size) in sizes.entries) {
    for (final lang in ['en', 'ar']) {
      for (final scale in [1.0, 1.3, 2.0]) {
        testWidgets('$name $lang x$scale', (t) async {
          t.view.physicalSize = size;
          t.view.devicePixelRatio = 1;
          t.platformDispatcher.textScaleFactorTestValue = scale;
          t.platformDispatcher.localesTestValue = [Locale(lang)];
          addTearDown(t.view.reset);
          addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
          addTearDown(t.platformDispatcher.clearLocalesTestValue);
          final problems = <String>{};
          final old = FlutterError.onError;
          var where = '/welcome';
          FlutterError.onError = (d) {
            final about = d.toDiagnosticsNode().toStringDeep(minLevel: DiagnosticLevel.debug);
            problems.add('$where ${d.exceptionAsString().split('\n').first.replaceFirst('A RenderFlex overflowed by ', '')} @${RegExp(r'lib/(\S+?\.dart:\d+)').firstMatch(about)?.group(1) ?? '?'}');
          };
          try {
            await t.pumpWidget(const ProviderScope(child: AskViApp()));
            await t.pumpAndSettle();
            await signInDemo(t);
            for (final path in paths) {
              where = path;
              GoRouter.of(t.element(find.byType(Scaffold).first)).go(path);
              await t.pumpAndSettle();
            }
          } finally {
            FlutterError.onError = old;
          }
          expect(problems, isEmpty, reason: problems.join('\n'));
        });
      }
    }
  }
}
