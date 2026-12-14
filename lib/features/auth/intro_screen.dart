import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/onboarding.dart';
import '../../core/prefs.dart';
import '../../design/chrome.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/l10n.dart';

Ribbons ribbonsOf(String name) => switch (name) {
  'left' => Ribbons.left,
  'both' => Ribbons.both,
  _ => Ribbons.right,
};

/// The slides the app was built with, used until admin saves its own.
List<({Ribbons ribbons, ImageProvider photo, String hand, String title, String body})> builtInSlides(AppLocalizations l) => [
  (
    ribbons: Ribbons.right,
    photo: const AssetImage('assets/photos/dates.jpg'),
    hand: l.introDatesHand,
    title: l.introDatesTitle,
    body: l.introDatesBody,
  ),
  (
    ribbons: Ribbons.left,
    photo: const AssetImage('assets/photos/books.jpg'),
    hand: l.introBooksHand,
    title: l.introBooksTitle,
    body: l.introBooksBody,
  ),
  (ribbons: Ribbons.both, photo: const AssetImage('assets/photos/vi.jpg'), hand: l.introViHand, title: l.introViTitle, body: l.introViBody),
];

/// The intro screens, shown once on a new install: from the server when admin saved some,
/// otherwise the three the app was built with.
class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});
  @override
  ConsumerState<IntroScreen> createState() => _IntroState();
}

class _IntroState extends ConsumerState<IntroScreen> {
  int _step = 0;

  void _finish() {
    ref.read(appPrefsProvider).introDone();
    context.go('/welcome');
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final language = Localizations.localeOf(context).languageCode;
    final onboarding = ref.watch(onboardingProvider);
    final saved = onboarding.content?.intro;
    final slides = saved != null
        ? [
            for (final s in saved)
              (
                ribbons: ribbonsOf(s.ribbons),
                photo: onboarding.photoFor(s),
                hand: s.hand.of(language),
                title: s.title.of(language),
                body: s.body.of(language),
              ),
          ]
        : builtInSlides(l);
    if (slides.isEmpty) {
      // Admin switched every slide off.
      WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _finish() : null);
      return const SizedBox.shrink();
    }
    final step = _step.clamp(0, slides.length - 1);
    final slide = slides[step];
    final last = step == slides.length - 1;
    return ArtPage(
      ribbons: slide.ribbons,
      photo: slide.photo,
      logo: false,
      solidCard: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Row(
              children: [
                for (var i = 0; i < slides.length; i++)
                  Container(
                    width: i == step ? 22 : 7,
                    height: 7,
                    margin: const EdgeInsetsDirectional.only(end: 6),
                    decoration: BoxDecoration(color: i == step ? AP.mid : AP.line3, borderRadius: BorderRadius.circular(9)),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AP.s3),
          if (slide.hand.isNotEmpty) HandText(slide.hand),
          Text(
            slide.title,
            style: const TextStyle(fontSize: 28, height: 1.15, fontWeight: FontWeight.w300, letterSpacing: -.6),
          ),
          const SizedBox(height: AP.s2),
          Text(slide.body, style: const TextStyle(color: AP.t2, fontSize: 15, height: 1.55)),
          const SizedBox(height: AP.s5),
          ApButton(
            last ? l.getStarted : l.nextLabel,
            kind: last ? BtnKind.amber : BtnKind.primary,
            onPressed: last ? _finish : () => setState(() => _step = step + 1),
          ),
          if (!last) ...[const SizedBox(height: AP.s1), ApButton(l.skipLabel, kind: BtnKind.ghost, onPressed: _finish)],
        ],
      ),
    );
  }
}
