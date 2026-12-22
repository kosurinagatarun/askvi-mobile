// The highlighted tab must be the page on screen, also after swiping back (owner, 2026-12-22).
import 'package:askvi_app/design/adaptive/page.dart';
import 'package:askvi_app/design/theme.dart';
import 'package:askvi_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

// Const, like the app's own screens: go_router then keeps the built page and does not rebuild it.
class _Page extends StatelessWidget {
  const _Page(this.name);
  final String name;
  @override
  Widget build(BuildContext context) => ApPage(title: name, child: Center(child: Text('page $name')));
}

void main() {
  testWidgets('the highlighted tab follows the page on screen', (t) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final router = GoRouter(initialLocation: '/company/documents', routes: [
      GoRoute(path: '/company', builder: (_, _) => const _Page('overview'), routes: [
        GoRoute(path: 'documents', builder: (_, _) => const _Page('documents')),
      ]),
    ]);
    addTearDown(router.dispose);
    await t.pumpWidget(ProviderScope(
      child: MaterialApp.router(
        theme: buildTheme(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ));
    await t.pumpAndSettle();

    Color fill(String label) {
      final box = t.widget<Container>(find.ancestor(of: find.descendant(of: find.byType(SubTabBar), matching: find.text(label)), matching: find.byType(Container)).first);
      return (box.decoration! as BoxDecoration).color!;
    }

    bool lit(String label) => fill(label) != fill('Requests');

    expect(lit('Documents'), isTrue);
    expect(lit('Overview'), isFalse);
    // Swiping back reveals the overview that was built underneath.
    router.go('/company');
    await t.pumpAndSettle();
    expect(find.text('page overview'), findsOneWidget);
    expect(lit('Overview'), isTrue);
    expect(lit('Documents'), isFalse);
  });
}
