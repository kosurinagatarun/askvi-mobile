// Pictures of the three-tab phone design. Runs only with SHOTS=1, like shots_test.dart.
import 'dart:io';
import 'package:askvi_app/features/shell/section_add.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart' show dir, loadFonts, on, shot, shotKey;

void main() {
  for (final (tag, size, dark, inset) in [
    ('i', const Size(402, 874), false, true),
    ('d', const Size(402, 874), true, true),
    ('s', const Size(375, 667), false, false),
  ]) {
    testWidgets('simple $tag', (t) async {
      Directory(dir).createSync(recursive: true);
      await loadFonts();
      debugDisableShadows = false;
      t.view.physicalSize = size * 2;
      t.view.devicePixelRatio = 2;
      if (inset) t.view.padding = const FakeViewPadding(top: 118, bottom: 68);
      if (inset) t.view.viewPadding = const FakeViewPadding(top: 118, bottom: 68);
      addTearDown(t.view.reset);
      if (dark) t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(t.platformDispatcher.clearPlatformBrightnessTestValue);
      await t.pumpWidget(RepaintBoundary(key: shotKey, child: const ProviderScope(child: AskViApp())));
      await t.pumpAndSettle();
      await signInDemo(t);
      await t.runAsync(() async {
        for (final e in find.byType(Image).evaluate()) {
          await precacheImage((e.widget as Image).image, e);
        }
      });
      for (final p in ['/home', '/vi', '/more', '/more/company-settings', '/more/help-support', '/more/settings', '/books/reports', '/books/bank', '/books/invoices', '/books/invoices/new', '/books/invoices/inv-1/edit', '/books/expenses/new', '/books/bills/b-2', '/books', '/books/payroll', '/company/compliance']) {
        GoRouter.of(t.element(find.byType(Scaffold).first)).go(p);
        await shot(t, 'z$tag${p.replaceAll('/', '-')}');
        if (SectionAdd.on(p)) {
          await t.tap(find.byType(SectionAdd));
          await shot(t, 'z$tag${p.replaceAll('/', '-')}-add');
          Navigator.of(t.element(find.byType(ActionButton).first)).pop();
          await t.pumpAndSettle();
        }
      }
      debugDisableShadows = true;
    }, skip: !on);
  }
}
