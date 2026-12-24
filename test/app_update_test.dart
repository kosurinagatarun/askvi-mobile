import 'package:askvi_app/core/app_status.dart';
import 'package:askvi_app/core/prefs.dart';
import 'package:askvi_app/main.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workspace_test.dart' as ws;

Dio _server(Map<String, dynamic>? answer) => Dio()
  ..interceptors.add(InterceptorsWrapper(
    onRequest: (o, h) => answer == null
        ? h.reject(DioException(requestOptions: o))
        : h.resolve(Response<Map<String, dynamic>>(requestOptions: o, statusCode: 200, data: answer)),
  ));

void main() {
  testWidgets('an old version shows only the update screen, and its button opens the store', (t) async {
    final opened = <Uri>[];
    await t.pumpWidget(ProviderScope(overrides: [
      appStatusProvider.overrideWithValue(() async => const AppCheck(AppBlock.update)),
      openStoreProvider.overrideWithValue((uri) async => opened.add(uri)),
    ], child: const AskViApp()));
    await t.pumpAndSettle();
    expect(find.text(ws.l.updateNeededBody), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await t.tap(find.text(ws.l.updateNow).last);
    expect('${opened.single}', contains('play.google.com/store/apps/details?id=ae.askvi.app'));
    expect(find.text(ws.l.updateNeededBody), findsOneWidget);
  });

  test('each phone type follows its own number, and older servers still work', () async {
    Future<AppBlock> ask(Map<String, dynamic>? a, int build) async => (await fetchAppStatus(dio: _server(a), build: build)).block;
    final both = {'minBuild': 0, 'minBuildAndroid': 48, 'minBuildIos': 72};
    try {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(await ask(both, 47), AppBlock.update);
      expect(await ask(both, 48), AppBlock.none);
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(await ask(both, 71), AppBlock.update);
      expect(await ask(both, 72), AppBlock.none);
      expect(await ask({'minBuild': 48}, 47), AppBlock.update);
      expect(await ask({'minBuild': 0}, 1), AppBlock.none);
      expect(await ask(null, 1), AppBlock.none);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('a newer version in this phone\'s own store is offered, and an old server offers nothing', () async {
    Future<int> newer(Map<String, dynamic>? a, int build) async => (await fetchAppStatus(dio: _server(a), build: build)).newer;
    final both = {'minBuild': 48, 'latestAndroid': 51, 'latestIos': 80};
    try {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(await newer(both, 50), 51);
      expect(await newer(both, 51), 0);
      expect(await newer(both, 47), 0, reason: 'a version that must update gets the full screen');
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(await newer(both, 79), 80);
      expect(await newer({'minBuild': 48, 'maintenance': false}, 50), 0);
      expect(await newer(null, 50), 0);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  test('offered once a day for each version', () {
    final prefs = AppPrefs();
    final day = DateTime(2026, 12, 24, 9);
    expect(prefs.mayOfferUpdate(51, day), isTrue);
    prefs.updateOffered(51, day);
    expect(prefs.mayOfferUpdate(51, day.add(const Duration(hours: 5))), isFalse);
    expect(prefs.mayOfferUpdate(51, day.add(const Duration(days: 1))), isTrue);
    expect(prefs.mayOfferUpdate(52, day), isTrue);
  });

  for (final (name, update) in [('Later', false), ('Update', true)]) {
    testWidgets('a new version shows a small card over the app; $name closes it', (t) async {
      final opened = <Uri>[];
      final prefs = AppPrefs();
      await t.pumpWidget(ProviderScope(overrides: [
        appPrefsProvider.overrideWithValue(prefs),
        appStatusProvider.overrideWithValue(() async => const AppCheck(AppBlock.none, 51)),
        openStoreProvider.overrideWithValue((uri) async => opened.add(uri)),
      ], child: const AskViApp()));
      await t.pumpAndSettle();
      expect(find.text(ws.l.updateReadyTitle), findsOneWidget);
      await t.tap(find.text(update ? ws.l.updateNow : ws.l.updateLater));
      await t.pumpAndSettle();
      expect(find.text(ws.l.updateReadyTitle), findsNothing);
      expect(opened, hasLength(update ? 1 : 0));
      expect(prefs.mayOfferUpdate(51, DateTime.now()), isFalse);
      expect(t.takeException(), isNull);
    });
  }
}
