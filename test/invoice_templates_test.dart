// The invoice template page: every template has its pictures, one tap picks it, Save sends it.
// Pictures: SHOTS=1 SHOT_DIR=/some/dir flutter test test/invoice_templates_test.dart
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:askvi_app/core/prefs.dart';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/features/settings/invoice_templates.dart';
import 'package:askvi_app/features/workspace/demo_workspace.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart' show dir, loadFonts, on, shot, shotKey;

class _Saves extends DemoWorkspace {
  Json? design;
  @override
  Future<Json> get(String path) async => {...await super.get(path), if (path.endsWith('/invoice-fields')) 'hasVatTrn': false};
  @override
  Future<Json> put(String path, Json body, {Duration? wait}) {
    if (path.endsWith('/invoice-design')) design = body['design'] as Json;
    return super.put(path, body);
  }
}

void main() {
  test('every template has its page and its colour layer, and nothing is left over', () {
    final files = {for (final f in Directory('assets/invoices').listSync()) f.uri.pathSegments.last};
    expect(files, {
      for (final t in invoiceTemplates) ...['${t.id}.webp', '${t.id}-colour.webp'],
    });
    for (final lang in ['en', 'ar']) {
      final l = lookupAppLocalizations(Locale(lang));
      expect({for (final t in invoiceTemplates) templateName(l, t.id)}.length, invoiceTemplates.length);
    }
  });

  for (final (tag, dark, lang, scale) in [('light', false, 'en', 1.0), ('dark', true, 'en', 1.0), ('arabic', false, 'ar', 1.0), ('big', false, 'en', 1.6)]) {
    testWidgets('pick a template and save it: $tag', (t) async {
      final l = lookupAppLocalizations(Locale(lang));
      if (on) {
        Directory(dir).createSync(recursive: true);
        await loadFonts();
        final arabic = FontLoader('IBMPlexSansArabic');
        for (final f in Directory('assets/fonts').listSync().whereType<File>().where((f) => f.path.contains('IBMPlexSansArabic'))) {
          arabic.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
        }
        await arabic.load();
      }
      t.view.physicalSize = const Size(780, 1688);
      t.view.devicePixelRatio = 2;
      addTearDown(t.view.reset);
      if (dark) t.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      t.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(t.platformDispatcher.clearAllTestValues);
      final prefs = AppPrefs();
      final saves = _Saves();
      await t.pumpWidget(
        RepaintBoundary(
          key: shotKey,
          child: ProviderScope(overrides: [workspaceProvider.overrideWithValue(saves), appPrefsProvider.overrideWithValue(prefs)], child: const AskViApp()),
        ),
      );
      await t.pumpAndSettle();
      await signInDemo(t);
      prefs.useLanguage(lang);
      await t.pump();
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pumpAndSettle();
      GoRouter.of(t.element(find.byType(Scaffold).first)).go('/more/books-settings');
      await t.pumpAndSettle();
      await t.scrollUntilVisible(find.byType(TemplatePicker), 300, scrollable: find.byType(Scrollable).first);
      await t.pumpAndSettle();
      Future<void> pictures() async {
        if (!on) return;
        await t.runAsync(() async {
          for (final e in find.byType(Image).evaluate().toList()) {
            await precacheImage((e.widget as Image).image, e);
          }
        });
        await t.pumpAndSettle();
      }

      final group = find.text(l.tplGroupBoxes);
      await Scrollable.ensureVisible(t.element(group), alignment: .1);
      await t.pumpAndSettle();
      await t.tap(group);
      await t.pumpAndSettle();
      expect(find.descendant(of: find.byType(ListView), matching: find.text(l.tplGrid)), findsWidgets);
      await t.tap(find.text(l.tplGrid).first);
      await t.pumpAndSettle();
      expect(find.text(l.tplSamplePage(l.tplGrid)), findsOneWidget);
      await pictures();
      if (on) await shot(t, '$tag-1-pick');
      await t.tap(find.text(l.tplBoxed).first);
      await t.pumpAndSettle();
      await pictures();
      if (on) {
        await shot(t, '$tag-2-boxed');
        await t.tap(find.bySemanticsLabel(l.tplOpenPage), warnIfMissed: false);
        await t.pumpAndSettle();
        await pictures();
        await shot(t, '$tag-3-full');
        await t.tap(find.byType(CloseButton));
        await t.pumpAndSettle();
      }
      final save = find.widgetWithText(ApButton, l.bsetSaveDesign);
      await t.ensureVisible(save);
      await t.pumpAndSettle();
      await t.tap(save);
      await t.pump(const Duration(seconds: 6));
      await t.pumpAndSettle();
      expect(saves.design?['template'], 'boxed');
      // The invoice form of a company with no TRN, with Tax invoice chosen.
      GoRouter.of(t.element(find.byType(Scaffold).first)).go('/books/invoices/inv-1/edit');
      await t.pumpAndSettle();
      final titleTax = find.text(l.invTitleTax);
      await t.scrollUntilVisible(titleTax, 200, scrollable: find.byType(Scrollable).first);
      await t.pumpAndSettle();
      await t.tap(titleTax);
      await t.pumpAndSettle();
      expect(find.text(l.invTitleNoTrn), findsOneWidget);
      await Scrollable.ensureVisible(t.element(find.text(l.invTitleNoTrn)), alignment: .6);
      if (on) await shot(t, '$tag-4-title');
      expect(t.takeException(), isNull);
    });
  }
}
