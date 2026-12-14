// Pictures of the 1.0.2 screens for the owner. Runs only with SHOTS=1:
//   SHOTS=1 SHOT_DIR=/some/dir flutter test test/shots_102_test.dart
import 'dart:io';
import 'package:askvi_app/design/theme.dart';
import 'package:askvi_app/features/home/new_client.dart';
import 'package:askvi_app/features/vi/vi_screen.dart' show viAskProvider;
import 'package:askvi_app/l10n/l10n.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';
import 'shots_test.dart' show loadFonts, shot, dir, on, shotKey;

void main() {
  Future<void> ready(WidgetTester t) async {
    Directory(dir).createSync(recursive: true);
    await loadFonts();
    t.view.physicalSize = const Size(780, 1688);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
  }

  testWidgets('1.0.2 screens', (t) async {
    await ready(t);
    await t.pumpWidget(RepaintBoundary(key: shotKey, child: const ProviderScope(child: AskViApp())));
    await t.pumpAndSettle();
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/welcome');
    await t.pumpAndSettle();
    await signInDemo(t);
    final log = StringBuffer();
    Future<void> go(String name, String route, {Future<void> Function()? then}) async {
      try {
        GoRouter.of(t.element(find.byType(Scaffold).first)).go(route);
        await t.pumpAndSettle();
        if (then != null) await then();
        await shot(t, name);
        log.writeln('ok $name');
      } catch (e) {
        log.writeln('FAIL $name: ${e.toString().split('\n').first}');
      }
    }

    await go('01-billing-plan-and-usage', '/more/billing');
    await go('02-inbox-brief', '/home/inbox');
    await go('03-edit-company', '/company/edit');
    Future<void> ask(String text) async {
      ProviderScope.containerOf(t.element(find.byType(Scaffold).first)).read(viAskProvider.notifier).ask(text);
      GoRouter.of(t.element(find.byType(Scaffold).first)).go('/vi');
      await t.pumpAndSettle();
      await t.pump(const Duration(seconds: 1));
      await t.pumpAndSettle();
    }
    await go('04-vi-profit-figures', '/home', then: () => ask('What was my profit this year?'));
    await go('05-vi-approve-card', '/home', then: () => ask('Add a customer called Gulf Star Trading LLC'));
    try {
      final approve = find.text(lookupAppLocalizations(const Locale('en')).viApprove);
      await t.ensureVisible(approve.last);
      await t.tap(approve.last);
      await t.pumpAndSettle();
      await shot(t, '06-vi-approved');
      log.writeln('ok 06-vi-approved');
    } catch (e) {
      log.writeln('FAIL 06-vi-approved: ${e.toString().split('\n').first}');
    }
    File('$dir/log-102.txt').writeAsStringSync(log.toString());
  }, skip: !on);

  testWidgets('new client home and free month welcome', (t) async {
    await ready(t);
    Widget host(Widget child) => RepaintBoundary(
      key: shotKey,
      child: ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(),
          localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(backgroundColor: Colors.white, body: SafeArea(child: SingleChildScrollView(child: child))),
        ),
      ),
    );
    await t.pumpWidget(host(const NewClientWelcome()));
    await t.pumpAndSettle();
    await shot(t, '07-new-client-home');
    await t.pumpWidget(host(Builder(builder: (context) => TextButton(onPressed: () => showFreeMonthWelcome(context, company: 'Gulf Star Trading LLC', endsAt: '2027-01-13'), child: const Text('open')))));
    await t.pumpAndSettle();
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await shot(t, '08-free-month-welcome');
  }, skip: !on);
}
