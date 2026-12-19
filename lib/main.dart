import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/app_status.dart';
import 'core/crash.dart';
import 'core/onboarding.dart';
import 'core/prefs.dart';
import 'core/push.dart';
import 'features/auth/auth_repository.dart';
import 'features/referrals/install_referrer.dart';
import 'core/router.dart';
import 'design/theme.dart';
import 'features/lock/lock_gate.dart';
import 'l10n/l10n.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  startCrashReports();
  // A plain message in place of the grey box, should a screen ever fail to draw.
  if (kReleaseMode) {
    ErrorWidget.builder = (_) => const Center(
      child: Text('Something went wrong. Close AskVi and open it again.', textDirection: TextDirection.ltr, textAlign: TextAlign.center),
    );
  }
  final boot = ProviderContainer();
  final repo = boot.read(authRepositoryProvider);
  await repo.restore();
  final prefs = await AppPrefs.load(signedIn: repo.signedIn);
  final onboarding = await Onboarding.start(pending: prefs.intro || !repo.signedIn);
  final container = ProviderContainer(overrides: [
    authRepositoryProvider.overrideWithValue(repo),
    appPrefsProvider.overrideWithValue(prefs),
    onboardingProvider.overrideWithValue(onboarding),
  ]);
  runApp(UncontrolledProviderScope(container: container, child: const AskViApp()));
}

class AskViApp extends ConsumerWidget {
  const AskViApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(appPrefsProvider);
    final router = ref.watch(routerProvider);
    return ListenableBuilder(
      listenable: prefs,
      builder: (context, _) => MaterialApp.router(
        title: 'AskVi',
        locale: prefs.language == null ? null : Locale(prefs.language!),
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        scrollBehavior: const FixedScrollBehavior(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
        scaffoldMessengerKey: messengerKey,
        builder: (_, child) => StatusGate(child: PushGate(child: ReferrerGate(child: LockGate(child: child!)))),
      ),
    );
  }
}

/// Screens stay put (owner, 2026-12-17): no stretch or bounce past the top or bottom.
/// Long pages still scroll and pull-to-refresh still works.
class FixedScrollBehavior extends MaterialScrollBehavior {
  const FixedScrollBehavior();
  @override
  Widget buildOverscrollIndicator(BuildContext context, Widget child, ScrollableDetails details) => child;
  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => const ClampingScrollPhysics();
}
