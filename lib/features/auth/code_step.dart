import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../design/tokens.dart';
import '../../l10n/l10n.dart';

/// True while the "Verified" moment plays after a right code, so the router waits before moving on.
final authHold = ValueNotifier<bool>(false);

/// How long "Verified" stays on screen (none in tests, which wait for the screen to go quiet).
Duration verifiedPause(BuildContext context) =>
    (!kIsWeb && Platform.environment['FLUTTER_TEST'] == 'true') ||
        MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 1700);

/// Six boxes for the emailed code. One real field lies over them, so typing,
/// pasting and the phone's code suggestion all work as usual.
class CodeBoxes extends StatefulWidget {
  const CodeBoxes({
    super.key,
    required this.controller,
    this.error,
    this.onSubmitted,
    this.checking = false,
    this.verified = false,
  });

  /// The code is being checked: the boxes fold into a ring of petals that spins.
  final bool checking;

  /// The code was right: a circle fills, a tick draws itself slowly, and "Verified" fades in.
  final bool verified;
  final TextEditingController controller;
  final String? error;
  final ValueChanged<String>? onSubmitted;
  @override
  State<CodeBoxes> createState() => _CodeBoxesState();
}

class _CodeBoxesState extends State<CodeBoxes> with TickerProviderStateMixin {
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final AnimationController _spin = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  );
  bool get _still =>
      (!kIsWeb && Platform.environment['FLUTTER_TEST'] == 'true') ||
      MediaQuery.disableAnimationsOf(context);

  void _changed() => setState(() {});

  @override
  void didUpdateWidget(CodeBoxes old) {
    super.didUpdateWidget(old);
    if (old.error == null && widget.error != null && !_still)
      _shake.forward(from: 0);
    if (widget.checking && !old.checking && !_still) _spin.repeat();
    if (!widget.checking && old.checking) _spin.stop();
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_changed);
    _shake.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // A code reads left to right in every language.
        Directionality(
          textDirection: TextDirection.ltr,
          child: SizedBox(
            height: 58,
            child: Stack(
              children: [
                ExcludeSemantics(
                  child: widget.verified
                      ? const _Verified()
                      : widget.checking && code.length == 6
                      ? _Petals(_spin, still: _still)
                      : AnimatedBuilder(
                          animation: _shake,
                          builder: (_, child) => Transform.translate(
                            offset: Offset(
                              math.sin(_shake.value * math.pi * 6) *
                                  9 *
                                  (1 - _shake.value),
                              0,
                            ),
                            child: child,
                          ),
                          child: Row(
                            children: [
                              for (var i = 0; i < 6; i++) ...[
                                if (i > 0) const SizedBox(width: 8),
                                Expanded(
                                  child: Container(
                                    height: 58,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(18),
                                      border: Border.all(
                                        color: widget.error != null
                                            ? AP.neg
                                            : (i == code.length
                                                  ? AP.mid
                                                  : AP.line3),
                                        width: i == code.length ? 1.6 : 1,
                                      ),
                                    ),
                                    child: i < code.length
                                        ? TweenAnimationBuilder<double>(
                                            key: ValueKey('$i${code[i]}'),
                                            tween: Tween(
                                              begin: _still ? 1 : .4,
                                              end: 1,
                                            ),
                                            duration: const Duration(
                                              milliseconds: 380,
                                            ),
                                            curve: Curves.elasticOut,
                                            builder: (_, v, child) =>
                                                Transform.scale(
                                                  scale: v,
                                                  child: child,
                                                ),
                                            child: Text(
                                              code[i],
                                              style: const TextStyle(
                                                fontSize: 22,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                ),
                Positioned.fill(
                  child: Semantics(
                    label: context.l10n.sixDigitCode,
                    child: Opacity(
                      opacity: 0,
                      alwaysIncludeSemantics: true,
                      child: TextField(
                        controller: widget.controller,
                        autofocus: true,
                        expands: true,
                        maxLines: null,
                        showCursor: false,
                        keyboardType: TextInputType.number,
                        autofillHints: const [AutofillHints.oneTimeCode],
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        textInputAction: TextInputAction.done,
                        onSubmitted: widget.onSubmitted,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (widget.error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                widget.error!,
                style: const TextStyle(color: AP.neg, fontSize: 12.5),
              ),
            ),
          ),
      ],
    );
  }
}

/// Eight petals in the brand blue and amber, turning round while the code is checked.
class _Petals extends StatelessWidget {
  const _Petals(this.spin, {required this.still});
  final Animation<double> spin;
  final bool still;
  static const _colors = [
    Color(0xFF2B5BE0),
    Color(0xFFF5A30F),
    Color(0xFF3F6CF0),
    Color(0xFFFFC247),
    Color(0xFF1E3A8A),
    Color(0xFFF5A30F),
    Color(0xFF2B5BE0),
    Color(0xFFFFC247),
  ];
  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox(
      width: 58,
      height: 58,
      child: AnimatedBuilder(
        animation: spin,
        builder: (_, _) =>
            CustomPaint(painter: _PetalPainter(still ? 0 : spin.value)),
      ),
    ),
  );
}

class _PetalPainter extends CustomPainter {
  _PetalPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4 + t * math.pi * 2;
      final breathe = .75 + .25 * math.sin(t * math.pi * 2 + i);
      canvas.save();
      canvas.translate(c.dx + math.cos(a) * 20, c.dy + math.sin(a) * 20);
      canvas.rotate(a);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: 14 * breathe + 4,
          height: 9 * breathe + 3,
        ),
        Paint()..color = _Petals._colors[i],
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PetalPainter old) => old.t != t;
}

/// A blue circle that grows, a tick that draws itself, then the word "Verified": slow on purpose.
class _Verified extends StatelessWidget {
  const _Verified();
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 1500),
    builder: (_, t, _) {
      final grow = Curves.easeOutBack.transform((t / .35).clamp(0.0, 1.0));
      final tick = Curves.easeInOut.transform(((t - .3) / .45).clamp(0.0, 1.0));
      final word = Curves.easeOut.transform(((t - .65) / .35).clamp(0.0, 1.0));
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Transform.scale(
            scale: grow,
            child: SizedBox(
              width: 50,
              height: 50,
              child: CustomPaint(painter: _TickPainter(tick)),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Opacity(
                opacity: word,
                child: Transform.translate(
                  offset: Offset((1 - word) * 10, 0),
                  child: Text(
                    context.l10n.codeVerified,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF2B5BE0),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

class _TickPainter extends CustomPainter {
  _TickPainter(this.t);
  final double t;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(
      c,
      size.width / 2,
      Paint()..color = const Color(0xFF2B5BE0),
    );
    final path = Path()
      ..moveTo(size.width * .28, size.height * .52)
      ..lineTo(size.width * .45, size.height * .68)
      ..lineTo(size.width * .74, size.height * .34);
    for (final m in path.computeMetrics()) {
      canvas.drawPath(
        m.extractPath(0, m.length * t),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4.5
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_TickPainter old) => old.t != t;
}
