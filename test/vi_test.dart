import 'dart:async';
import 'package:askvi_app/core/api_client.dart';
import 'package:askvi_app/design/adaptive/states.dart';
import 'package:askvi_app/features/company/companies.dart';
import 'package:askvi_app/features/vi/vi_chat.dart';
import 'package:askvi_app/features/vi/vi_links.dart';
import 'package:askvi_app/features/vi/vi_screen.dart';
import 'package:askvi_app/features/workspace/demo_workspace.dart';
import 'package:askvi_app/features/workspace/workspace.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_helpers.dart';

/// Records each message sent, and answers or fails as told.
class Fake extends DemoWorkspace {
  final sent = <Json>[];
  final deleted = <String>[];
  Object? fails;
  Completer<Json>? held;

  @override
  Future<Json> post(String path, Json body, {Duration? wait}) async {
    if (path == '/conversations') return {'conversationId': body['conversationId']};
    sent.add(body);
    if (fails case final error?) throw error;
    return held?.future ?? Future.value({'answer': 'Yes', 'conversationId': body['conversationId']});
  }

  @override
  Future<void> delete(String path) async => deleted.add(path);
}

void main() {
  const id = '11111111-2222-4333-8444-555555555555';

  test('links in answers', () {
    expect((parseViLink('askvi-document://company/$id/document/$id') as ViDocumentLink).path, '/companies/$id/documents/$id');
    expect((parseViLink('/app/requests/$id') as ViRequestLink).id, id);
    expect((parseViLink('/app/vi-confirm?t=abc.def') as ViConfirmLink).token, 'abc.def');
    // Website pages open on the app's own screen (1.0.4), not the browser.
    expect((parseViLink('/app/accounting/reports?companyId=$id') as ViAppLink).route, '/books/reports');
    // Pages of ours open on the app's own screen (pricing is Billing); any other is read inside the app.
    expect((parseViLink('https://askvi.ae/pricing') as ViAppLink).route, '/more/billing');
    expect((parseViLink('https://askvi.ae/about-us') as ViReadingLink).uri.host, 'askvi.ae');
    expect((parseViLink('https://example.com/a') as ViWebLink).ask, isTrue);
    // Look-alikes are not ours.
    expect((parseViLink('https://askvi.ae.example.com/app/vi-confirm?t=a') as ViWebLink).ask, isTrue);
    expect((parseViLink('https://askvi.ae@example.com/') as ViWebLink).ask, isTrue);
    expect((parseViLink('http://askvi.ae/app/requests/$id') as ViWebLink).ask, isTrue);
    for (final bad in ['javascript:alert(1)', 'file:///etc/hosts', '//example.com/x', r'/\example.com', 'requests', '', null]) {
      expect(parseViLink(bad), isNull, reason: '$bad');
    }
  });

  test('a message with no reply is retried under the same id', () async {
    final fake = Fake()..fails = const ApiException(ApiError.offline);
    final chat = ViChat(fake)..start(ViScope.company, company: id);
    await chat.send('Hello');
    expect(chat.canRetry, isTrue);
    fake.fails = null;
    await chat.retry();
    expect(fake.sent[1]['turnId'], fake.sent[0]['turnId']);
    expect(fake.sent[1]['conversationId'], fake.sent[0]['conversationId']);
    expect(chat.messages.map((m) => m.text), ['Hello', 'Yes']);
    expect(chat.canRetry, isFalse);
  });

  test('after a server failure the retry is a new try', () async {
    final fake = Fake()..fails = const ApiException(ApiError.unavailable);
    final chat = ViChat(fake)..start(ViScope.company, company: id);
    await chat.send('Hello');
    fake.fails = null;
    await chat.retry();
    expect(fake.sent[1]['turnId'], isNot(fake.sent[0]['turnId']));
    expect(fake.sent[0]['turnId'], matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
  });

  test('a late reply never lands in another chat, and unsent files are removed', () async {
    final fake = Fake()..held = Completer<Json>();
    final chat = ViChat(fake)..start(ViScope.general);
    final sending = chat.send('Hello');
    chat.start(ViScope.all);
    fake.held!.complete({'answer': 'Late'});
    await sending;
    expect(chat.messages, isEmpty);
    expect(chat.busy, isFalse);
    expect(chat.canAttach, isFalse, reason: 'all-companies takes no files');
  });

  test('each message reads in its own direction', () {
    expect(viDirection('When is it due?'), TextDirection.ltr);
    expect(viDirection('**متى** تنتهي الرخصة؟'), TextDirection.rtl);
    expect(viDirection('2027'), TextDirection.ltr);
  });

  testWidgets('ask, read the answer, and open a past chat', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(1440, 900);
    addTearDown(t.view.reset);
    final l = lookupAppLocalizations(const Locale('en'));
    await t.pumpWidget(const ProviderScope(child: AskViApp()));
    await t.pumpAndSettle();
    await signInDemo(t);
    await t.tap(find.text(l.navVi).first);
    await t.pumpAndSettle();
    // Starts on the company that is on screen.
    expect(find.text(l.viGreeting), findsOneWidget);
    await t.tap(find.text(l.viSuggestDue));
    await t.pumpAndSettle();
    expect(find.textContaining('demo answer', findRichText: true), findsOneWidget);

    await t.tap(find.text('What is due this month?'));
    await t.pumpAndSettle();
    expect(find.textContaining('39 days', findRichText: true), findsOneWidget);
    expect(find.textContaining('demo answer', findRichText: true), findsNothing);
  });

  testWidgets('after the company is switched, Vi asks about the new one', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(400, 900);
    addTearDown(t.view.reset);
    final l = lookupAppLocalizations(const Locale('en'));
    final fake = Fake();
    await t.pumpWidget(ProviderScope(overrides: [workspaceProvider.overrideWithValue(fake)], child: const AskViApp()));
    await t.pumpAndSettle();
    await signInDemo(t);
    await t.tap(find.text(l.navVi).first);
    await t.pumpAndSettle();
    await t.tap(find.text(l.viSuggestDue));
    await t.pumpAndSettle();
    expect(fake.sent.last['companyId'], 'demo-1');

    await t.tap(find.text(l.navHome).first);
    await t.pumpAndSettle();
    final container = ProviderScope.containerOf(t.element(find.byType(AskViApp).first));
    final held = container.listen(selectedCompanyIdProvider, (_, _) {});
    addTearDown(held.close);
    container.read(selectedCompanyIdProvider.notifier).select('demo-2');
    await t.pumpAndSettle();
    await t.tap(find.text(l.navVi).first);
    await t.pumpAndSettle();
    await t.tap(find.text(l.viSuggestDue));
    await t.pumpAndSettle();
    expect(fake.sent.last['companyId'], 'demo-2');
  });

  test('a missing record says not found, not that AskVi is down', () {
    final l = lookupAppLocalizations(const Locale('en'));
    expect(describeError(l, const ApiException(ApiError.notFound)).$1, l.goneTitle);
  });
}
