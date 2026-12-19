import 'package:askvi_app/design/widgets.dart';
import 'dart:typed_data';

import 'package:askvi_app/features/company/intake.dart';
import 'package:askvi_app/features/vi/vi_chat.dart';
import 'package:askvi_app/features/vi/vi_screen.dart';
import 'package:askvi_app/features/vi/voice.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'app_helpers.dart';
import 'workspace_test.dart' as ws show Fake, start, tap;

final l = lookupAppLocalizations(const Locale('en'));

Finder field(String label) => find
    .descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first, matching: find.byType(TextField))
    .first;

class Team extends ws.Fake {
  var replies = <Json>[
    {'id': 4, 'body': 'Hello, this is the team.'},
  ];
  final asked = <String>[];

  @override
  Future<Json> get(String path) async {
    if (!path.startsWith('/chats/general/team')) return super.get(path);
    asked.add(path);
    final after = int.parse(Uri.parse(path).queryParameters['after']!);
    return {
      'messages': [for (final r in replies) if ((r['id'] as int) > after) r],
    };
  }
}

class Mic implements Recorder {
  bool allowed = true;
  @override
  Future<bool> start() async => allowed;
  @override
  Future<PickedDocument?> stop() async => PickedDocument('question.m4a', Uint8List(10));
  @override
  Future<void> dispose() async {}
}

void main() {
  testWidgets('a person is added with their roles, and an existing one keeps its record', (t) async {
    final fake = await ws.start(t, '/company/people');
    await ws.tap(t, find.text(l.addPerson));
    await ws.tap(t, find.text(l.save));
    expect(find.text(l.nameAndRole), findsOneWidget);
    expect(fake.posts, isEmpty);

    await t.enterText(field(l.personName), 'Omar Haddad');
    await ws.tap(t, find.text(l.roleShareholder));
    await t.enterText(field(l.ownershipLabel), '40');
    await ws.tap(t, find.text(l.save));
    final (path, body) = fake.posts.single;
    expect(path, matches(r'^/companies/[^/]+/people$'));
    expect(body, {'name': 'Omar Haddad', 'kind': 'individual', 'roles': ['shareholder'], 'ownership': 40.0, 'jobTitle': null});

    // A person with identity details opens on them first; Edit leads to the form.
    await ws.tap(t, find.text('Sample Owner'));
    await ws.tap(t, find.text(l.editPerson));
    await ws.tap(t, find.text(l.save));
    expect(fake.posts.last.$2['id'], 'p-1');
    expect(fake.posts.last.$2['roles'], ['shareholder', 'manager']);
  });

  testWidgets('invite someone, and remove access only after confirming', (t) async {
    final fake = await ws.start(t, '/more/team');
    await ws.tap(t, find.text(l.invitePerson));
    await t.enterText(field(l.emailLabel), 'not-an-email');
    await ws.tap(t, find.text(l.sendInvite));
    expect(fake.posts, isEmpty);
    await t.enterText(field(l.emailLabel), 'New@Example.com');
    await ws.tap(t, find.text(l.roleAccountant));
    await ws.tap(t, find.text(l.sendInvite));
    final (path, body) = fake.posts.single;
    expect(path, '/team');
    expect(body['action'], 'invite');
    expect(body['email'], 'new@example.com');
    expect((body['assignments'] as List).single['role'], 'accountant');
    expect(body['idempotencyKey'], isNotEmpty);

    // Removing someone is in the row's menu, and asks first.
    Finder menuOf(String email) => find.descendant(of: find.ancestor(of: find.text(email), matching: find.byType(ApRow)).first, matching: find.byType(PopupMenuButton<int>));
    await ws.tap(t, menuOf('accounts@example.com'));
    await ws.tap(t, find.text(l.removeAccess).last);
    await ws.tap(t, find.text(l.cancel));
    expect(fake.posts, hasLength(1));
    await ws.tap(t, menuOf('accounts@example.com'));
    await ws.tap(t, find.text(l.removeAccess).last);
    await ws.tap(t, find.widgetWithText(ApButton, l.removeAccess));
    expect(fake.posts.last.$2, containsPair('action', 'remove'));
    expect(fake.posts.last.$2, containsPair('userId', 'u-2'));

    // The "Invitation sent." notice lies over the bottom of the screen until it goes.
    await t.pump(const Duration(seconds: 6));
    await t.pumpAndSettle();
    await ws.tap(t, menuOf('pro@example.com'));
    await ws.tap(t, find.text(l.cancelInvite).last);
    await ws.tap(t, find.widgetWithText(ApButton, l.cancelInvite));
    expect(fake.posts.last.$2, containsPair('action', 'revoke'));
    expect(fake.posts.last.$2, containsPair('id', 'i-1'));
  });

  test('team replies are added once, and only to a general chat', () async {
    final fake = Team();
    final chat = ViChat(fake)..start(ViScope.general);
    await chat.checkTeam();
    expect(fake.asked, isEmpty); // nothing has been said yet
    await chat.send('Hello');
    await chat.checkTeam();
    await chat.checkTeam();
    expect(chat.messages.where((m) => m.team), hasLength(1));
    expect(fake.asked.last, endsWith('after=4'));
    chat.start(ViScope.general);
    expect(chat.messages, isEmpty);
    chat.dispose();
  });

  testWidgets('search finds a page, and anything else is asked to Vi', (t) async {
    final fake = await ws.start(t, '/home/search');
    await t.enterText(find.byType(TextField), 'sales rece');
    await t.pumpAndSettle();
    expect(find.widgetWithText(InkWell, l.lightSalesReceipts), findsWidgets);

    await t.enterText(find.byType(TextField), 'When is VAT due?');
    await t.pumpAndSettle();
    await ws.tap(t, find.text(l.searchAsk('When is VAT due?')));
    expect(find.byType(ViScreen), findsOneWidget);
    expect(fake.posts.map((p) => p.$2['message']), contains('When is VAT due?'));
  });

  testWidgets('speaking fills the box and sends nothing by itself', (t) async {
    t.view.physicalSize = const Size(390, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final fake = ws.Fake();
    final mic = Mic()..allowed = false;
    await t.pumpWidget(
      ProviderScope(
        overrides: [workspaceProvider.overrideWithValue(fake), recorderProvider.overrideWithValue(mic)],
        child: const AskViApp(),
      ),
    );
    await t.pumpAndSettle();
    await signInDemo(t);
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/vi');
    await t.pumpAndSettle();

    await ws.tap(t, find.byTooltip(l.viSpeak));
    expect(find.text(l.viNoMicrophone), findsOneWidget);
    await t.pump(const Duration(seconds: 5)); // the message leaves the button
    await t.pumpAndSettle();
    mic.allowed = true;
    await ws.tap(t, find.byTooltip(l.viSpeak));
    expect(find.text(l.viListening), findsOneWidget);
    await ws.tap(t, find.byTooltip(l.viStopSpeaking));
    expect(t.widget<TextField>(find.byType(TextField)).controller!.text, 'When does my trade licence expire?');
    expect(fake.posts, isEmpty);
  });
}
