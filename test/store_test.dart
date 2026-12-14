import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:askvi_app/main.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'app_helpers.dart';

void main() {
  final l = lookupAppLocalizations(const Locale('en'));

  Future<void> billing(WidgetTester t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(const ProviderScope(child: AskViApp()));
    await t.pumpAndSettle();
    await signInDemo(t);
    GoRouter.of(t.element(find.byType(Scaffold).first)).go('/more/billing');
    await t.pumpAndSettle();
  }

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets('${platform.name}: nothing is sold and nothing points to paying on the web', (t) async {
      debugDefaultTargetPlatformOverride = platform;
      await billing(t);
      expect(find.text(l.subscribeYearly('AED 999')), findsNothing);
      expect(find.text(l.restorePurchases), findsNothing);
      expect(find.text(l.billingOnWebsite), findsNothing);
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
