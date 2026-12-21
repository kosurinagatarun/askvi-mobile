import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../l10n/l10n.dart';
import 'adaptive/breakpoints.dart';
import 'tokens.dart';

/// The ground of every signed-in screen: warm grey with soft blue and amber light.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      const ColoredBox(color: AP.canvasApp),
      const _Glow(Alignment(1.15, -1.05), Color(0x574673F0), radius: .85),
      const _Glow(Alignment(.45, -1.0), Color(0x38F5AA1E), radius: .5),
      const _Glow(Alignment(-1.2, 1.1), Color(0x38F5A30F), radius: .8),
      const _Glow(Alignment(1.25, .45), Color(0x294673F0), radius: .7),
      child,
    ],
  );
}

/// What sits on the ground under the header. The ground itself comes from [AppBackdrop].
class ApSheet extends StatelessWidget {
  const ApSheet({super.key, required this.child, this.rounded = true});
  final Widget child;
  final bool rounded;

  @override
  Widget build(BuildContext context) => Material(type: MaterialType.transparency, child: child);
}

class _Glow extends StatelessWidget {
  const _Glow(this.at, this.color, {this.radius = .8});
  final Alignment at;
  final Color color;
  final double radius;
  @override
  Widget build(BuildContext context) => Positioned.fill(
    child: IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: at,
            radius: radius,
            // Several steps, so the light has no visible rim.
            colors: [
              color,
              color.withValues(alpha: color.a / 2),
              color.withValues(alpha: color.a / 8),
              color.withValues(alpha: 0),
            ],
            stops: const [0, .35, .7, 1],
          ),
        ),
      ),
    ),
  );
}

/// Fades a picture to nothing along the sides you name (a share of its width or
/// height), so it never ends in a straight line.
class SoftEdge extends StatelessWidget {
  const SoftEdge({
    super.key,
    required this.child,
    this.top = 0,
    this.bottom = 0,
    this.left = 0,
    this.right = 0,
  });
  final Widget child;
  final double top, bottom, left, right;

  Widget _mask(Widget c, Axis axis, double a, double b) {
    if (a <= 0 && b <= 0) return c;
    final begin = axis == Axis.vertical
        ? Alignment.topCenter
        : Alignment.centerLeft;
    final end = axis == Axis.vertical
        ? Alignment.bottomCenter
        : Alignment.centerRight;
    return ShaderMask(
      blendMode: BlendMode.dstIn,
      shaderCallback: (rect) => LinearGradient(
        begin: begin,
        end: end,
        colors: [
          if (a > 0) const Color(0x00FFFFFF),
          const Color(0xFFFFFFFF),
          const Color(0xFFFFFFFF),
          if (b > 0) const Color(0x00FFFFFF),
        ],
        stops: [if (a > 0) 0, a, 1 - b, if (b > 0) 1],
      ).createShader(rect),
      child: c,
    );
  }

  @override
  Widget build(BuildContext context) => _mask(
    _mask(child, Axis.vertical, top, bottom),
    Axis.horizontal,
    left,
    right,
  );
}

/// The short handwritten line above a heading.
class HandText extends StatelessWidget {
  const HandText(this.text, {super.key, this.color = const Color(0xFF8A3A14)});
  final String text;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(
    text,
    style: TextStyle(
      fontFamily: 'Caveat',
      fontFamilyFallback: const ['IBMPlexSansArabic'],
      fontSize: 25,
      height: 1.2,
      fontWeight: FontWeight.w600,
      color: color,
    ),
  );
}

/// A looping Lottie animation from assets/lottie. Still when the phone asks for
/// reduced motion.
// An endless animation would keep every test's pumpAndSettle from finishing.
final bool _underTest = !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');

class ApLottie extends StatelessWidget {
  const ApLottie(this.name, {super.key, this.size = 190});
  final String name;
  final double size;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Lottie.asset(
      'assets/lottie/$name.json',
      width: size,
      height: size,
      animate: !MediaQuery.disableAnimationsOf(context) && !_underTest,
      repeat: true,
      frameRate: FrameRate.max,
    ),
  );
}

class ApLogo extends StatelessWidget {
  const ApLogo({super.key, this.height = 26, this.blue = false});
  final double height;

  /// The royal-blue logo, for light backgrounds.
  final bool blue;
  @override
  Widget build(BuildContext context) => Image(
    image: AssetImage(
      blue ? 'assets/brand/logo-blue.png' : 'assets/brand/logo-white.png',
    ),
    height: height,
    semanticLabel: 'AskVi',
  );
}

/// Which ribbons sweep across the art, at full strength.
enum Ribbons { right, left, both }

/// The art above (beside, on a wide screen) the welcome and sign-in card: light
/// glows, full-strength ribbons and, when there is room, one AskVi website photo.
class RibbonArt extends StatelessWidget {
  const RibbonArt(this.ribbons, {super.key, this.logo = true, this.photo, this.hero});

  /// An animation in the middle of the art, instead of a photo.
  final String? hero;
  final Ribbons ribbons;
  final bool logo;

  /// The picture, from the app's own files or from admin.
  final ImageProvider? photo;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFFF4F4F1),
    child: LayoutBuilder(
      builder: (context, box) {
        final showPhoto =
            photo != null && box.maxHeight >= 260 && box.maxWidth >= 240;
        final top = logo ? 84.0 : 64.0;
        // The photo leaves one side open for the ribbon to show.
        final (left, right) = switch (ribbons) {
          Ribbons.right => (20.0, 64.0),
          Ribbons.left => (64.0, 20.0),
          Ribbons.both => (36.0, 36.0),
        };
        return Stack(
          clipBehavior: Clip.hardEdge,
          children: [
            const _Glow(Alignment(1.3, -1.1), Color(0x562B5BE0), radius: .9),
            const _Glow(Alignment(1.0, -1.0), Color(0x38F5A30F), radius: .45),
            const _Glow(Alignment(-1.3, 1.2), Color(0x292B5BE0), radius: .9),
            const _Glow(Alignment(-.5, 1.0), Color(0x38F5A30F), radius: .5),
            if (hero != null && !showPhoto)
              Positioned.fill(
                child: SafeArea(
                  child: Center(
                    child: ApLottie(hero!, size: (box.maxHeight * .62).clamp(90.0, 210.0)),
                  ),
                ),
              ),
            if (showPhoto)
              Positioned(
                left: left,
                right: right,
                top: top + MediaQuery.paddingOf(context).top * (logo ? 1 : 0),
                bottom: 32,
                child: ExcludeSemantics(child: _PhotoCard(photo!)),
              ),
            if (logo && box.maxHeight > 90)
              const PositionedDirectional(
                top: 0,
                start: 0,
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: _LogoChip(),
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}

/// The blue logo on a white chip, so a ribbon never hides it.
class _LogoChip extends StatelessWidget {
  const _LogoChip();
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xE6FFFFFF),
      borderRadius: BorderRadius.circular(AP.rXl),
      boxShadow: const [
        BoxShadow(
          color: Color(0x262563EB),
          blurRadius: 20,
          offset: Offset(0, 6),
          spreadRadius: -6,
        ),
      ],
    ),
    child: const Padding(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: ApLogo(height: 24, blue: true),
    ),
  );
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard(this.image);
  final ImageProvider image;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(AP.rMomentXl),
      boxShadow: const [BoxShadow(color: Color(0x14000000), blurRadius: 28, offset: Offset(0, 12))],
    ),
    child: Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AP.rMomentXl),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AP.rMomentXl - 5),
        child: SizedBox.expand(
          child: Image(
            image: image,
            fit: BoxFit.cover,
            alignment: const Alignment(0, -.45),
            frameBuilder: (_, child, frame, sync) => AnimatedOpacity(
              opacity: sync || frame != null ? 1 : 0,
              duration: AP.med,
              child: child,
            ),
            // A picture that cannot load leaves a soft blue panel, never a broken-image icon.
            errorBuilder: (_, _, _) => const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [AP.tint, AP.tint2]),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Welcome and sign-in: light art above (beside, on a wide screen) a white card.
class ArtPage extends StatelessWidget {
  const ArtPage({
    super.key,
    required this.ribbons,
    required this.child,
    this.onBack,
    this.photo,
    this.hero,
    this.footer,
    this.logo = true,
    this.solidCard = false,
  });
  final bool logo;
  final String? hero;

  /// A white card under the art on a phone, as on the intro slides.
  final bool solidCard;

  /// Pinned to the bottom of a phone screen that has no art.
  final Widget? footer;
  final Ribbons ribbons;
  final Widget child;
  final VoidCallback? onBack;
  final ImageProvider? photo;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide =
        ScreenSize.of(context) != ScreenSize.phone &&
        size.width > size.height * .9;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
    final radius = wide
        ? const BorderRadiusDirectional.horizontal(
            start: Radius.circular(AP.rMomentXl),
          )
        : const BorderRadius.vertical(top: Radius.circular(AP.rMomentXl));
    final card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: wide ? radius : (solidCard ? BorderRadius.circular(AP.rMomentXl) : BorderRadius.zero),
        color: wide || solidCard ? Colors.white : Colors.transparent,
        boxShadow: wide ? const [BoxShadow(color: Color(0x0F000000), blurRadius: 40, offset: Offset(0, -10))] : null,
      ),
      child: ClipRRect(
        borderRadius: wide ? radius : (solidCard ? BorderRadius.circular(AP.rMomentXl) : BorderRadius.zero),
        child: Material(
          color: wide || solidCard ? Colors.white : Colors.transparent,
          child: SafeArea(
            top: wide,
            child: Center(
              heightFactor: wide ? null : 1,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AP.s6),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final art = Stack(
      children: [
        Positioned.fill(
          child: RibbonArt(ribbons, logo: logo && onBack == null, photo: photo, hero: hero),
        ),
        if (onBack != null)
          PositionedDirectional(
            top: 0,
            start: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AP.s2),
                child: IconButton.filled(
                  tooltip: context.l10n.back,
                  style: IconButton.styleFrom(
                    backgroundColor: AP.surf,
                    foregroundColor: AP.t1,
                  ),
                  onPressed: onBack,
                  icon: const BackButtonIcon(),
                ),
              ),
            ),
          ),
      ],
    );
    if (!wide && photo == null && hero == null) {
      return Scaffold(
        backgroundColor: const Color(0xFFF4F4F1),
        body: Stack(
          children: [
            const Positioned.fill(child: RibbonArt(Ribbons.both, logo: false)),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (onBack != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: IconButton.filled(
                          tooltip: context.l10n.back,
                          style: IconButton.styleFrom(backgroundColor: AP.surf, foregroundColor: AP.t1, fixedSize: const Size(48, 48)),
                          onPressed: onBack,
                          icon: const BackButtonIcon(),
                        ),
                      ),
                    ),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(AP.s6, AP.s4, AP.s6, AP.s6),
                      child: child,
                    ),
                  ),
                  if (footer != null) Padding(padding: const EdgeInsets.fromLTRB(AP.s6, AP.s2, AP.s6, AP.s5), child: footer),
                ],
              ),
            ),
          ],
        ),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF4F4F1),
      body: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 11, child: art),
                Expanded(flex: 10, child: card),
              ],
            )
          : LayoutBuilder(
              builder: (context, box) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: art),
                  // The card takes what it needs, always leaving a strip of art for Back.
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxHeight: box.maxHeight - (keyboard ? 72 : 120)),
                      child: card,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// The title block of a page: a handwritten line, a light headline, a short line below.
/// As the page scrolls the big title shrinks and fades; the small title in the top bar stays.
class ApHero extends StatefulWidget {
  const ApHero({super.key, required this.title, this.script, this.sub, this.badge, this.size = 36});
  final String title;
  final String? script;
  final String? sub;
  final Widget? badge;
  final double size;
  @override
  State<ApHero> createState() => _ApHeroState();
}

class _ApHeroState extends State<ApHero> {
  ScrollPosition? _position;
  double _progress = 0;

  void _onScroll() {
    final p = _position;
    if (p == null || !p.hasPixels) return;
    final next = ((p.pixels - 8) / 90).clamp(0.0, 1.0);
    if ((next - _progress).abs() > .01) setState(() => _progress = next);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (next != _position) {
      _position?.removeListener(_onScroll);
      _position = next?..addListener(_onScroll);
    }
  }

  @override
  void dispose() {
    _position?.removeListener(_onScroll);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final t = still ? 0.0 : _progress;
    final body = Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.script != null) ...[HandText(widget.script!), const SizedBox(height: 2)],
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            children: [
              Text(widget.title, style: TextStyle(fontSize: widget.size, fontWeight: FontWeight.w300, letterSpacing: -widget.size * .025, height: 1.08)),
              ?widget.badge,
            ],
          ),
          if (widget.sub != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(widget.sub!, style: const TextStyle(fontSize: 14.5, color: AP.t2, height: 1.45))),
        ],
      ),
    );
    if (t == 0) return body;
    return Opacity(
      opacity: 1 - t * .85,
      child: Transform.scale(scale: 1 - .08 * t, alignment: AlignmentDirectional.topStart, child: body),
    );
  }
}
