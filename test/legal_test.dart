import 'package:askvi_app/core/api_client.dart';
import 'package:askvi_app/core/legal_signal.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:askvi_app/core/prefs.dart';
import 'package:askvi_app/features/legal/ai_consent.dart';
import 'package:askvi_app/features/legal/legal.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_helpers.dart';
import 'workspace_test.dart' as ws show Fake, start, tap;

final l = lookupAppLocalizations(const Locale('en'));

/// One registration agreement is pending until it is posted.
class Pending extends ws.Fake {
  bool accepted = false;
  bool broken = false;

  @override
  Future<Json> get(String path) async {
    if (path.startsWith('/legal')) {
      if (broken) throw const ApiException(ApiError.offline);
      return {
        'pending': [
          if (!accepted)
            {
              'gate': 'registration',
              'current': {
                'gate': 'registration',
                'gateVersion': '1.0',
                'wording': 'Synthetic agreement wording',
                'documents': [
                  {'id': 'doc-1', 'doc_key': 'terms', 'version': '1.0', 'title': 'Test terms', 'content_hash': 'abc'},
                ],
              },
            },
        ],
        'history': <Object>[],
      };
    }
    return super.get(path);
  }

  @override
  Future<Json> post(String path, Json body, {Duration? wait}) async {
    if (path == '/legal') {
      posts.add((path, body));
      accepted = true;
      return {'ok': true};
    }
    return super.post(path, body, wait: wait);
  }
}

void main() {
  testWidgets('pending agreements: unchecked, nothing recorded until Continue', (t) async {
    final fake = Pending()..accepted = true;
    await ws.start(t, '/home', fake: fake);
    expect(find.text(l.legalAgreeTitle), findsNothing);
    // A later 428 from any call brings the screen up.
    fake.accepted = false;
    legalRequired.value++;
    await t.pumpAndSettle();
    expect(find.text('Synthetic agreement wording'), findsOneWidget);
    expect(t.widget<Checkbox>(find.byType(Checkbox)).value, isFalse);
    expect(find.text(l.deleteAccount), findsOneWidget);
    await ws.tap(t, find.text(l.continueLabel));
    expect(fake.posts, isEmpty);

    await ws.tap(t, find.byType(Checkbox));
    expect(fake.posts, isEmpty);
    await ws.tap(t, find.text(l.continueLabel));
    final body = fake.posts.single.$2;
    expect(body['gate'], 'registration');
    expect((body['acceptance'] as Map)['gateVersion'], '1.0');
    expect((body['acceptance'] as Map)['documents'], [
      {'id': 'doc-1', 'hash': 'abc'},
    ]);
    expect(find.text('Synthetic agreement wording'), findsNothing);
  });

  testWidgets('pending agreements that cannot be loaded do not lock anyone out', (t) async {
    await ws.start(t, '/home', fake: Pending()..broken = true);
    expect(find.text(l.legalAgreeTitle), findsNothing);
  });

  testWidgets('pending agreements are shown straight after sign-in', (t) async {
    t.view.physicalSize = const Size(390, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(ProviderScope(overrides: [workspaceProvider.overrideWithValue(Pending())], child: const AskViApp()));
    await t.pumpAndSettle();
    await signInDemo(t);
    expect(find.text(l.legalAgreeTitle), findsOneWidget);
  });

  test('a failed load counts as nothing pending', () async {
    expect(await loadPending(Pending()..broken = true, 'en'), isEmpty);
  });

  testWidgets('AI permission: asked first, refusal sends nothing, Allow is remembered and can be withdrawn', (t) async {
    final prefs = AppPrefs();
    final fake = ws.Fake();
    await ws.start(t, '/vi', fake: fake, overrides: [
      appPrefsProvider.overrideWithValue(prefs),
      aiConsentNeededProvider.overrideWithValue(true),
    ]);
    await t.enterText(find.byType(TextField).first, 'What is my VAT date?');
    await t.pumpAndSettle();
    await ws.tap(t, find.byTooltip(l.viSend));
    expect(find.text(l.aiConsentTitle), findsOneWidget);
    await ws.tap(t, find.text(l.notNow));
    expect(prefs.aiAllowed, isEmpty);
    expect(fake.posts.where((p) => p.$1.startsWith('/conversations') || p.$1.startsWith('/chats')), isEmpty);
    expect(find.text('What is my VAT date?'), findsOneWidget); // the words are still in the box

    await t.pump(const Duration(seconds: 5)); // the message at the bottom goes away
    await t.pumpAndSettle();
    await ws.tap(t, find.byTooltip(l.viSend));
    await ws.tap(t, find.text(l.aiAllow));
    expect(prefs.aiAllowed, hasLength(1));
    expect(fake.posts.where((p) => p.$1.startsWith('/conversations') || p.$1.startsWith('/chats')), isNotEmpty);
    prefs.withdrawAi(prefs.aiAllowed.first);
    expect(prefs.aiAllowed, isEmpty);
  });
}
