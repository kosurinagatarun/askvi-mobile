import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/onboarding.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import 'bubbles.dart';

/// First screen: a calm blue-to-navy screen with glass bubbles drifting (the AI team and the things
/// they look after), the headline, and two pill buttons.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final saved = ref.watch(onboardingProvider).content?.welcome;
    // The words from admin, or the ones the app was built with.
    final title = saved?.title.of(language) ?? l.welcomeTitle;
    return Scaffold(
      backgroundColor: const Color(0xFF0B1B4D),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF2B5BE0), Color(0xFF1E3A8A), Color(0xFF0B1B4D)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              // Logo, then the balloons (they take whatever room is left), then the words and buttons:
              // nothing can lie on top of anything else. Huge text scrolls instead.
              child: LayoutBuilder(
                builder: (context, c) => SingleChildScrollView(
                  child: SizedBox(
                    height: math.max(c.maxHeight, 440 + 260 * MediaQuery.textScalerOf(context).scale(1)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Image.asset(
                              'assets/brand/logo-white.png',
                              height: 30,
                              semanticLabel: 'AskVi',
                            ),
                          ),
                        ),
                        const Expanded(child: ProblemBalloons()),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(24, 8, 24, 20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 30,
                                  height: 1.12,
                                  fontWeight: FontWeight.w300,
                                  letterSpacing: -.8,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: AP.s4),
                              ApButton(
                                l.signIn,
                                kind: BtnKind.glassLight,
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  context.push('/sign-in');
                                },
                              ),
                              const SizedBox(height: 12),
                              ApButton(
                                l.createAccount,
                                kind: BtnKind.glassDark,
                                onPressed: () {
                                  HapticFeedback.lightImpact();
                                  context.push('/create-account');
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
