import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/env.dart';
import 'core/app_status.dart';
import 'core/crash.dart';
import 'core/onboarding.dart';
import 'core/prefs.dart';
import 'core/push.dart';
import 'features/auth/auth_repository.dart';
import 'features/referrals/install_referrer.dart';
import 'core/router.dart';
import 'design/text_size.dart';
import 'design/theme.dart';
import 'design/tokens.dart';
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

class AskViApp extends ConsumerStatefulWidget {
  const AskViApp({super.key});
  @override
  ConsumerState<AskViApp> createState() => _AskViAppState();
}

class _AskViAppState extends ConsumerState<AskViApp> with WidgetsBindingObserver {
  static bool get _phoneIsDark => WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark;

  @override
  void initState() {
    super.initState();
    AP.dark = _phoneIsDark;
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    if (AP.dark == _phoneIsDark) return;
    setState(() => AP.dark = _phoneIsDark);
    // Colours are read while building, so every open screen builds again. Typed text and the page stay.
    void again(Element e) {
      e.markNeedsBuild();
      e.visitChildren(again);
    }

    (context as Element).visitChildren(again);
  }

  @override
  Widget build(BuildContext context) {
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
        builder: (context, child) {
          final app = TestServerMark(child: StatusGate(child: PushGate(child: ReferrerGate(child: LockGate(child: child!)))));
          if (Localizations.localeOf(context).languageCode == 'ar') return app;
          final media = MediaQuery.of(context);
          return MediaQuery(data: media.copyWith(textScaler: SoraSize(media.textScaler)), child: app);
        },
      ),
    );
  }
}

/// A corner TEST ribbon on any build that does not talk to the live server, so a review build is never taken for the real app.
class TestServerMark extends StatelessWidget {
  const TestServerMark({super.key, required this.child, this.apiBase = Env.apiBase});
  final Widget child;
  final String apiBase;
  @override
  Widget build(BuildContext context) => apiBase == '' || apiBase == Env.live
      ? child
      : Banner(message: 'TEST', location: BannerLocation.bottomStart, color: const Color(0xFFB45309), child: child);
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
