import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart' show SignInWithAppleButton;
import '../../core/onboarding.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../design/wordmark.dart';
import '../../l10n/l10n.dart';
import '../vi/vi_agents.dart';
import 'apple.dart';
import 'auth_layout.dart';
import 'auth_repository.dart';
import 'google.dart';

/// The login page: the email box, Google, Apple where offered, and Create account.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key});
  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeState();
}

class _WelcomeState extends ConsumerState<WelcomeScreen> {
  final _email = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _continue() {
    final email = _email.text.trim();
    if (!email.contains('@')) return setState(() => _error = context.l10n.errEmail);
    setState(() => _error = null);
    context.go('/sign-in', extra: email);
  }

  Future<void> _run(Future<void> Function() f) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await f();
    } catch (e) {
      if (mounted) setState(() => _error = authErrorText(context.l10n, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    // Words saved in admin still win over the ones the app was built with.
    final saved = ref.watch(onboardingProvider).content?.welcome;
    const head = TextStyle(fontSize: 33, height: 1.15, fontWeight: FontWeight.w600, letterSpacing: -1);
    return Scaffold(
      backgroundColor: AP.canvasApp,
      body: Stack(
        children: [
          const RibbonCorner(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: 440, minHeight: box.maxHeight - 36),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Wordmark(size: 32),
                            const SizedBox(height: 56),
                            if (saved != null) ...[
                              Text(saved.title.of(language), style: head),
                              const SizedBox(height: AP.s3),
                              Text(saved.body.of(language), style: TextStyle(color: AP.t2, fontSize: 15, height: 1.55)),
                            ] else ...[
                              // Kept clear of the ribbon.
                              Padding(
                                padding: const EdgeInsetsDirectional.only(end: 56),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(l.welcomeTitle, style: head),
                                    Text(l.welcomeTitleTeam, style: head.copyWith(color: AP.link)),
                                  ],
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                SizedBox(
                                  width: 100,
                                  height: 40,
                                  child: Stack(
                                    children: [
                                      for (final (i, a) in [ViAgent.sarah, ViAgent.akash, ViAgent.raya].indexed)
                                        PositionedDirectional(
                                          start: i * 30,
                                          child: Container(
                                            padding: const EdgeInsets.all(2),
                                            decoration: BoxDecoration(color: AP.canvasApp, shape: BoxShape.circle),
                                            child: ViAgentFace(a, size: 36),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: AP.s3),
                                Expanded(child: Text(l.welcomeTeam, style: TextStyle(color: AP.t3, fontSize: 13))),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 32),
                            TextField(
                              key: const ValueKey('email'),
                              controller: _email,
                              keyboardType: TextInputType.emailAddress,
                              autocorrect: false,
                              onSubmitted: (_) => _continue(),
                              decoration: InputDecoration(hintText: l.workEmail, errorText: _error),
                            ),
                            const SizedBox(height: AP.s3),
                            ApButton(l.continueLabel, loading: _busy, onPressed: _continue),
                            if (ref.watch(googleAvailableProvider)) ...[
                              const SizedBox(height: 10),
                              ApButton(l.continueWithGoogle,
                                  leading: const GoogleMark(),
                                  kind: BtnKind.secondary,
                                  onPressed: _busy ? null : () => _run(() => ref.read(authRepositoryProvider).signInWithGoogle(ref.read(signInBrowserProvider)))),
                            ],
                            if (ref.watch(appleAvailableProvider)) ...[
                              const SizedBox(height: 10),
                              // Apple's own look, as its guidelines ask.
                              SignInWithAppleButton(
                                  text: l.continueWithApple,
                                  height: AP.control,
                                  borderRadius: BorderRadius.circular(14),
                                  onPressed: _busy ? () {} : () => _run(() => ref.read(authRepositoryProvider).signInWithApple(ref.read(appleSheetProvider)))),
                            ],
                            const SizedBox(height: AP.s3),
                            Text(l.newToAskVi, textAlign: TextAlign.center, style: TextStyle(color: AP.t3, fontSize: 13)),
                            const SizedBox(height: AP.s2),
                            ApButton(l.createAccount, kind: BtnKind.soft, onPressed: () => context.go('/create-account')),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Google's coloured G, so people know the button at a glance.
class GoogleMark extends StatelessWidget {
  const GoogleMark({super.key});
  @override
  Widget build(BuildContext context) => Image.asset('assets/brand/google-g.png', width: 20, height: 20, excludeFromSemantics: true);
}
