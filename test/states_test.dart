import 'package:go_router/go_router.dart';
import 'package:askvi_app/design/widgets.dart';
import 'package:askvi_app/core/api_client.dart';
import 'package:askvi_app/features/company/companies.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'app_helpers.dart';

final l = lookupAppLocalizations(const Locale('en'));

/// Runs the app with a company list that behaves as [load] says at that moment.
Future<void> start(WidgetTester t, Future<List<Company>> Function() load) async {
  t.view.physicalSize = const Size(390, 844);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(ProviderScope(
    overrides: [companiesProvider.overrideWith((ref) => load())],
    child: const AskViApp(),
  ));
  await t.pumpAndSettle();
  await signInDemo(t);
}

const one = [Company(id: '1', name: 'First Account LLC')];
Future<List<Company>> offline() => Future.error(const ApiException(ApiError.offline));

void main() {
  testWidgets('offline shows a message, and trying again recovers', (t) async {
    var load = offline;
    await start(t, () => load());
    expect(find.text(l.offlineTitle), findsOneWidget);
    load = () async => one;
    // Home may show an invitation above it, so bring the button into view first.
    await t.ensureVisible(find.text(l.retry));
    await t.pumpAndSettle();
    await t.tap(find.text(l.retry));
    await t.pumpAndSettle();
    expect(find.text('First Account LLC'), findsWidgets);
    expect(find.text(l.offlineTitle), findsNothing);
  });

  testWidgets('a failed refresh keeps what was loaded, under a notice', (t) async {
    var load = () async => one;
    await start(t, () => load());
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/company');
    await t.pumpAndSettle();
    load = offline;
    await t.tap(find.byTooltip(l.refresh));
    await t.pumpAndSettle();
    expect(find.text(l.offlineTitle), findsOneWidget);
    expect(find.text('First Account LLC'), findsWidgets);
  });

  testWidgets('an empty account says what to do', (t) async {
    await start(t, () async => const []);
    // Nothing added yet: the new-client welcome, as on the website.
    expect(find.text(l.ncTitle), findsOneWidget);
  });

  testWidgets('nothing from one account is shown after signing out', (t) async {
    var load = () async => one;
    await start(t, () => load());
    expect(find.text('First Account LLC'), findsWidgets);

    await t.tap(find.text(l.navMenu));
    await t.pumpAndSettle();
    await t.tap(find.text(l.menuYouSub));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text(l.signOut));
    await t.tap(find.text(l.signOut));
    await t.pumpAndSettle();
    expect(find.text(l.signOutAsk), findsOneWidget);
    await t.tap(find.widgetWithText(ApButton, l.signOut).last);
    await t.pumpAndSettle();
    load = offline; // the next person cannot load anything
    await signInDemo(t);
    expect(find.text('First Account LLC'), findsNothing);
    expect(find.text(l.offlineTitle), findsOneWidget);
  });
}
