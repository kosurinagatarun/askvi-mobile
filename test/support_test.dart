import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workspace_test.dart' as ws show opened, start, tap;

final l = lookupAppLocalizations(const Locale('en'));

Finder field(String label) => find.descendant(of: find.ancestor(of: find.text(label), matching: find.byType(Column)).first, matching: find.byType(TextField)).first;

void main() {
  testWidgets('a ticket needs words, is sent with its file, and opens', (t) async {
    final fake = await ws.start(t, '/more/support/new');
    await ws.tap(t, find.text(l.sendTicket));
    expect(find.text(l.ticketIncomplete), findsOneWidget);
    expect(fake.posts, isEmpty);

    await t.enterText(field(l.ticketSubject), 'Invoice total looks wrong');
    await t.enterText(field(l.ticketBody), 'Please check INV-0007.');
    await ws.tap(t, find.text(l.attachFile));
    await ws.tap(t, find.text(l.sendTicket));
    final (path, body) = fake.posts.single;
    expect(path, '/tickets');
    expect(body['subject'], 'Invoice total looks wrong');
    expect(body['category'], 'other');
    expect(find.text(l.sendReply), findsOneWidget); // the new ticket
  });

  testWidgets('reply, and open a file', (t) async {
    final fake = await ws.start(t, '/more/support/tkt-1');
    await t.enterText(field(l.yourReply), 'Here it is.');
    await ws.tap(t, find.text(l.sendReply));
    expect(fake.posts.single.$2, {'action': 'reply', 'body': 'Here it is.'});
    await ws.tap(t, find.text('inv-0007.pdf'));
    expect(ws.opened, hasLength(1));
  });

  testWidgets('the subscription page has no way to pay or to open the website billing page', (t) async {
    await ws.start(t, '/more/billing');
    expect(find.text(l.billingOnWebsite), findsNothing);
    // Upgrade only explains (owner, 2026-12-22): it opens nothing and shows no price.
    expect(find.widgetWithText(ApButton, l.upgradePlan), findsWidgets);
    await ws.tap(t, find.widgetWithText(ApButton, l.upgradePlan).first);
    expect(find.text(l.upgradeBody), findsOneWidget);
    expect(find.textContaining('AED'), findsNothing);
    expect(ws.opened, isEmpty);
  });
}
