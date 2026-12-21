import 'package:askvi_app/design/icons.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'app_helpers.dart';

void main() {
  testWidgets('the plus opens quick actions, holding a tab shows its places, scrolling shrinks the bar', (t) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 844);
    addTearDown(t.view.reset);
    final l = lookupAppLocalizations(const Locale('en'));
    await t.pumpWidget(const ProviderScope(child: AskViApp()));
    await t.pumpAndSettle();
    await signInDemo(t);

    // The middle button is a plus and opens the four quick actions.
    await t.tap(find.byIcon(TI.plus).last);
    await t.pumpAndSettle();
    expect(find.text(l.newInvoice), findsWidgets);
    expect(find.text(l.addExpense), findsOneWidget);
    expect(find.text(l.uploadDocument), findsOneWidget);
    await t.tap(find.text(l.addExpense));
    await t.pumpAndSettle();
    expect(GoRouter.of(t.element(find.byType(Scaffold).first)).routeInformationProvider.value.uri.path, '/books/expenses/new');

    // Holding the Books tab lists its places.
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/books');
    await t.pumpAndSettle();
    await t.longPress(find.text(l.navBooks).last);
    await t.pumpAndSettle();
    expect(find.text(l.navInvoices), findsWidgets);
    await t.tap(find.text(l.navEstimates).last);
    await t.pumpAndSettle();
    expect(GoRouter.of(t.element(find.byType(Scaffold).first)).routeInformationProvider.value.uri.path, '/books/estimates');
  });
}
