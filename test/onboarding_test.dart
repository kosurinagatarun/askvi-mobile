import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:askvi_app/core/onboarding.dart';
import 'package:askvi_app/core/prefs.dart';
import 'package:askvi_app/features/lock/device_lock.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'lock_test.dart' show FakeLock;

const photoA = '/api/mobile/v1/content/photos/11111111-2222-4333-8444-555555555555';

Map<String, dynamic> screen(String title, {String ar = '', String? photo = photoA, String ribbons = 'both'}) => {
  'id': 'x',
  'ribbons': ribbons,
  'hand': {'en': 'hand', 'ar': ''},
  'title': {'en': title, 'ar': ar},
  'body': {'en': 'Body of $title', 'ar': ''},
  'photo': photo,
};

class FakeServer implements HttpClientAdapter {
  FakeServer(this.routes);
  final Map<String, ResponseBody Function()> routes;
  final seen = <String>[];
  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? body, Future<void>? cancel) async {
    seen.add(options.path);
    final route = routes[options.path];
    return route == null ? ResponseBody.fromString('no', 404) : route();
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  group('reading what the server sends', () {
    test('keeps good screens and drops the rest', () {
      final c = OnboardingContent.parse({
        'version': 5,
        'intro': [
          screen('One', ar: 'واحد'),
          {
            'title': {'en': ''},
            'body': {'en': 'x'},
          }, // no title: dropped
          'junk',
          screen('Two', photo: 'https://evil.example/x.jpg'), // not our server's path: no picture
          screen('Three', photo: '/api/mobile/v1/content/photos/../../secret'),
        ],
        'welcome': screen('Hello'),
      })!;
      expect(c.version, 5);
      expect(c.intro!.map((s) => s.title.en), ['One', 'Two', 'Three']);
      expect(c.intro![0].title.of('ar'), 'واحد');
      expect(c.intro![0].body.of('ar'), 'Body of One'); // Arabic empty: English
      expect(c.intro![0].photo, photoA);
      expect(c.intro![1].photo, isNull);
      expect(c.intro![2].photo, isNull);
      expect(c.welcome!.title.en, 'Hello');
    });

    test('nothing saved means built-in; an empty list means no slides', () {
      final none = OnboardingContent.parse({'version': 0, 'intro': null, 'welcome': null})!;
      expect(none.intro, isNull);
      expect(none.welcome, isNull);
      expect(OnboardingContent.parse({'version': 1, 'intro': []})!.intro, isEmpty);
    });

    test('cuts long text and tolerates bad shapes', () {
      final c = OnboardingContent.parse({
        'intro': [screen('x' * 500)],
        'welcome': 7,
      })!;
      expect(c.intro!.single.title.en.length, 90);
      expect(c.welcome, isNull);
      expect(OnboardingContent.parse('nope'), isNull);
      expect(OnboardingContent.parse(null), isNull);
      expect(OnboardingContent.parse({'intro': 'x', 'version': 'y'})!.intro, isNull);
    });
  });

  group('keeping a copy on the phone', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('askvi-onb'));
    tearDown(() => dir.deleteSync(recursive: true));
    final body = jsonEncode({
      'version': 3,
      'intro': [screen('One')],
      'welcome': screen('Hello', photo: null),
    });

    Dio dioFor(FakeServer s) => Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = s;

    test('saves the content and its pictures, removes pictures no longer used', () async {
      File('${dir.path}/99999999-9999-4999-8999-999999999999').writeAsBytesSync([1]);
      final server = FakeServer({
        '/api/mobile/v1/content/onboarding': () => ResponseBody.fromString(body, 200),
        photoA: () => ResponseBody.fromBytes([1, 2, 3], 200),
      });
      final c = await Onboarding.refresh(dir, dio: dioFor(server));
      expect(c!.intro!.single.title.en, 'One');
      expect(File('${dir.path}/content.json').readAsStringSync(), body);
      expect(File('${dir.path}/11111111-2222-4333-8444-555555555555').readAsBytesSync(), [1, 2, 3]);
      expect(File('${dir.path}/99999999-9999-4999-8999-999999999999').existsSync(), isFalse);
      final photo = Onboarding(content: c, directory: dir).photoFor(c.intro!.single);
      expect(photo, isA<FileImage>());
    });

    test('a server that is down changes nothing and never throws', () async {
      File('${dir.path}/content.json').writeAsStringSync(body);
      final down = FakeServer({'/api/mobile/v1/content/onboarding': () => ResponseBody.fromString('x', 503)});
      expect(await Onboarding.refresh(dir, dio: dioFor(down)), isNull);
      expect(File('${dir.path}/content.json').readAsStringSync(), body);
      final junk = FakeServer({'/api/mobile/v1/content/onboarding': () => ResponseBody.fromString('<html>', 200)});
      expect(await Onboarding.refresh(dir, dio: dioFor(junk)), isNull);
      expect(File('${dir.path}/content.json').readAsStringSync(), body);
    });

    test('a picture that did not download is fetched from the server when shown', () {
      final c = OnboardingContent.parse({
        'intro': [screen('One')],
      })!;
      expect(Onboarding(content: c, directory: dir).photoFor(c.intro!.single), isA<NetworkImage>());
    });
  });

  group('the screens', () {
    Future<void> open(WidgetTester t, Onboarding o, {Locale locale = const Locale('en')}) async {
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(390, 844);
      t.platformDispatcher.localesTestValue = [locale];
      addTearDown(t.view.reset);
      addTearDown(t.platformDispatcher.clearLocalesTestValue);
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            appPrefsProvider.overrideWithValue(AppPrefs(intro: true, setup: true)),
            deviceLockProvider.overrideWithValue(FakeLock()),
            onboardingProvider.overrideWithValue(o),
          ],
          child: const AskViApp(),
        ),
      );
      await t.pumpAndSettle();
    }

    final l = lookupAppLocalizations(const Locale('en'));

    testWidgets('slides and welcome text from admin, in order', (t) async {
      final c = OnboardingContent.parse({
        'intro': [screen('First slide'), screen('Second slide', ar: 'الثانية')],
        'welcome': screen('Welcome from admin'),
      })!;
      await open(t, Onboarding(content: c));
      expect(find.text('First slide'), findsOneWidget);
      expect(find.text(l.introDatesTitle), findsNothing);
      await t.tap(find.text(l.nextLabel));
      await t.pumpAndSettle();
      expect(find.text('Second slide'), findsOneWidget);
      expect(find.text(l.getStarted), findsOneWidget); // two slides: the second is the last
      await t.tap(find.text(l.getStarted));
      await t.pumpAndSettle();
      expect(find.text('Welcome from admin'), findsOneWidget);
      expect(find.text(l.welcomeTitle), findsNothing);
    });

    testWidgets('Arabic from admin, English where Arabic was left empty', (t) async {
      final c = OnboardingContent.parse({
        'intro': [screen('Slide', ar: 'شريحة')],
      })!;
      await open(t, Onboarding(content: c), locale: const Locale('ar'));
      expect(find.text('شريحة'), findsOneWidget);
      expect(find.text('Body of Slide'), findsOneWidget);
    });

    testWidgets('nothing saved: the slides the app was built with', (t) async {
      await open(t, const Onboarding(content: OnboardingContent(version: 0)));
      expect(find.text(l.introDatesTitle), findsOneWidget);
    });

    testWidgets('no slides: straight to the welcome screen', (t) async {
      await open(t, const Onboarding(content: OnboardingContent(version: 1, intro: [])));
      expect(find.text(l.welcomeTitle), findsOneWidget);
    });

    testWidgets('a slide without a picture still shows its text', (t) async {
      final c = OnboardingContent.parse({
        'intro': [screen('Plain slide', photo: null)],
      })!;
      await open(t, Onboarding(content: c));
      expect(find.text('Plain slide'), findsOneWidget);
      expect(tester(t), isNull);
    });
  });
}

Object? tester(WidgetTester t) => t.takeException();
