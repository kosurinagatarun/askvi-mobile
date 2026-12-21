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
    final body = saved?.body.of(language) ?? l.welcomeBody;
    return Scaffold(
      backgroundColor: const Color(0xFF0B1B4D),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2B5BE0), Color(0xFF1E3A8A), Color(0xFF0B1B4D)]),
        ),
        child: Stack(
          children: [
            // A warm glow low on the screen, the amber of the brand.
            const Positioned(
              left: -140,
              right: -140,
              bottom: -300,
              height: 600,
              child: DecoratedBox(
                decoration: BoxDecoration(gradient: RadialGradient(colors: [Color(0x66F5A30F), Color(0x00F5A30F)], radius: .5)),
              ),
            ),
            Positioned.fill(
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.only(top: 56, bottom: 270),
                  child: FloatingBubbles(labels: [l.navInvoices, l.navVat, l.navPayroll, l.navCompliance, l.navDocuments, l.navBooks], team: const ['Akash · Books', 'Raya · Payroll', 'Sarah · Compliance', 'Vi · Ask anything']),
                ),
              ),
            ),
            // Keeps the words and buttons easy to read where bubbles drift behind them.
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 320,
              child: IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x000B1B4D), Color(0xB30B1B4D)])))),
            ),
            SafeArea(
              child: Align(
                alignment: AlignmentDirectional.topStart,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 0),
                  child: Image.asset('assets/brand/logo-white.png', height: 30, semanticLabel: 'AskVi'),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: LayoutBuilder(
                    builder: (context, c) {
                      // The bubbles take the space the words and buttons leave; with huge text the page scrolls.
                      final scale = MediaQuery.textScalerOf(context).scale(1);
                      return SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: c.maxHeight),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(height: (c.maxHeight - 56 - 330 * scale).clamp(60.0, 900.0)),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(title, style: const TextStyle(fontSize: 32, height: 1.12, fontWeight: FontWeight.w300, letterSpacing: -.9, color: Colors.white)),
                                    const SizedBox(height: AP.s2),
                                    Text(body, style: const TextStyle(fontSize: 15, height: 1.5, color: Color(0xCCFFFFFF))),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AP.s5),
                              Padding(
                                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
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
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
