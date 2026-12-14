import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'workspace_test.dart' as ws show start, tap;

final l = lookupAppLocalizations(const Locale('en'));

void main() {
  testWidgets('delete account: shows what goes, needs the emailed code, then signs out', (t) async {
    final fake = await ws.start(t, '/more/settings');
    await ws.tap(t, find.text(l.deleteAccount));
    expect(find.text(l.deleteCompanies('Al Noor Trading LLC')), findsOneWidget);
    expect(fake.posts, isEmpty);

    await ws.tap(t, find.text(l.emailMeCode));
    expect(fake.posts.single.$1, '/account');
    expect(fake.posts.single.$2, {'action': 'code'});
    await ws.tap(t, find.text(l.deleteForGood));
    expect(fake.posts, hasLength(1)); // no code, nothing sent
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).last, '123456');
    await ws.tap(t, find.text(l.deleteForGood));
    expect(fake.posts.last.$2, {'action': 'delete', 'code': '123456'});
    expect(find.text(l.createAccount), findsOneWidget);
  });
}
