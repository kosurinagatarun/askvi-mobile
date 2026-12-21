import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/onboarding.dart';
import '../../design/chrome.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';
import 'intro_screen.dart' show ribbonsOf;

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final onboarding = ref.watch(onboardingProvider);
    final saved = onboarding.content?.welcome;
    // The text and picture from admin, or the ones the app was built with.
    final hand = saved?.hand.of(language) ?? l.handWelcome;
    final title = saved?.title.of(language) ?? l.welcomeTitle;
    final body = saved?.body.of(language) ?? l.welcomeBody;
    final photo = saved != null ? onboarding.photoFor(saved) : const AssetImage('assets/photos/welcome.jpg');
    return ArtPage(
      logo: false,
      ribbons: saved != null ? ribbonsOf(saved.ribbons) : Ribbons.both,
      photo: photo,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (hand.isNotEmpty) HandText(hand),
          Text(
            title,
            style: const TextStyle(fontSize: 30, height: 1.15, fontWeight: FontWeight.w300, letterSpacing: -.8),
          ),
          const SizedBox(height: AP.s2),
          Text(body, style: const TextStyle(color: AP.t2, fontSize: 15, height: 1.55)),
          const SizedBox(height: AP.s5),
          ApButton(l.createAccount, onPressed: () => context.go('/create-account')),
          const SizedBox(height: AP.s3),
          ApButton(l.signIn, kind: BtnKind.secondary, onPressed: () => context.go('/sign-in')),
        ],
      ),
    );
  }
}
