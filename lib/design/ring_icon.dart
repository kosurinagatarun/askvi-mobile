import 'package:flutter/material.dart';
import 'tokens.dart';

/// The board's big icon: a rounded tile inside two soft rings that breathe a few
/// times and then rest (still when the phone asks for less motion).
class ApRingIcon extends StatefulWidget {
  const ApRingIcon(this.icon, {super.key, this.amber = false});
  final IconData icon;
  final bool amber;
  @override
  State<ApRingIcon> createState() => _ApRingIconState();
}

class _ApRingIconState extends State<ApRingIcon> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 4200));
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started || MediaQuery.disableAnimationsOf(context)) return;
    _started = true;
    _pulse.forward();
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.amber ? const Color(0xFFF5A30F) : const Color(0xFF2B5BE0);
    Widget circle(double size, {Color? fill, Color? line}) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: fill, border: line == null ? null : Border.all(color: line)),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: 216,
        height: 216,
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, tile) {
            // Three breaths: 0 → 1 → 0 each.
            final t = (_pulse.value * 3) % 1;
            final grow = 1 + .06 * (t < .5 ? t * 2 : (1 - t) * 2);
            return Stack(
              alignment: Alignment.center,
              children: [
                Transform.scale(scale: grow, child: circle(210, line: color.withValues(alpha: .3))),
                Transform.scale(scale: grow, child: circle(168, fill: color.withValues(alpha: .13))),
                circle(122, fill: Colors.white.withValues(alpha: .75)),
                tile!,
              ],
            );
          },
          child: Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AP.rMomentXl - 8)),
            child: Icon(widget.icon, size: 36, color: widget.amber ? AP.t1 : Colors.white),
          ),
        ),
      ),
    );
  }
}
