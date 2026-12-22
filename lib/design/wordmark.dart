import 'package:flutter/material.dart';
import 'tokens.dart';

/// The website's logo: three lines and "askvi" with an amber dot.
class Wordmark extends StatelessWidget {
  const Wordmark({super.key, this.size = 24});
  final double size;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'AskVi',
    child: ExcludeSemantics(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final c in const [AP.mid, Color(0xFFFFB84D), AP.mid])
              Container(
                width: size * .16,
                height: size * .66,
                margin: EdgeInsets.only(right: size * .1, bottom: size * .24),
                decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(size)),
              ),
            SizedBox(width: size * .08),
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text('askv\u0131', textScaler: TextScaler.noScaling, style: TextStyle(fontSize: size, height: 1.2, fontWeight: FontWeight.w700, letterSpacing: -size * .035, color: AP.t1)),
                Positioned(
                  right: 0,
                  top: size * .12,
                  child: Container(width: size * .23, height: size * .23, decoration: const BoxDecoration(color: Color(0xFFFFB84D), shape: BoxShape.circle)),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

/// The website's ribbon in the far corner from where reading starts (top left in Arabic).
/// Smaller on a narrow phone or with large text, so it never sits behind the words.
class RibbonCorner extends StatelessWidget {
  const RibbonCorner({super.key});
  @override
  Widget build(BuildContext context) {
    final small = MediaQuery.sizeOf(context).width < 360 || MediaQuery.textScalerOf(context).scale(10) >= 13;
    final k = small ? .65 : 1.0;
    return PositionedDirectional(
      top: 0,
      end: -58 * k,
      child: IgnorePointer(
        child: Transform.flip(
          flipX: Directionality.of(context) == TextDirection.rtl,
          child: Image.asset('assets/brand/ribbon-right.png', width: 215 * k, height: 262 * k, fit: BoxFit.cover, alignment: Alignment.topRight, excludeFromSemantics: true),
        ),
      ),
    );
  }
}
