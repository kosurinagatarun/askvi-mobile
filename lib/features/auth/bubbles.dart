import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import '../../design/icons.dart';

/// A screen full of glass bubbles that come and go: AI team faces, the jobs AskVi takes off your hands
/// (invoices, VAT, payroll, visas, licences...) and a dark centre bubble that says who looks after what.
/// They drift, move away from a finger and pop when tapped. Decoration only.
class FloatingBubbles extends StatefulWidget {
  const FloatingBubbles({super.key, required this.labels, required this.team});

  /// The jobs, in the person's language: "Invoices", "VAT", "Payroll"...
  final List<String> labels;

  /// Lines for the centre bubble: "Akash · Books", "Raya · Payroll"...
  final List<String> team;

  @override
  State<FloatingBubbles> createState() => _FloatingBubblesState();
}

enum _Kind { face, label, icon, plain, hero }

const _faces = ['assets/photos/agents/akash.webp', 'assets/photos/agents/raya.webp', 'assets/photos/agents/sarah.webp'];
const _icons = [TI.invoices, TI.vat, TI.payroll, TI.compliance, TI.documents, TI.bank, TI.starFilled, TI.expenses];

class _B {
  _B(this.kind, this.r);
  final _Kind kind;
  double r;
  Offset p = Offset.zero;
  Offset v = Offset.zero;
  int variant = 0;
  double born = 0;
  double life = 8;
  double popStart = -1;
  double rim = 0;
  double scale = 1;
  double opacity = 1;
}

class _FloatingBubblesState extends State<FloatingBubbles> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _random = math.Random(11);
  final _bubbles = <_B>[];
  Size _size = Size.zero;
  Offset? _touch;
  Duration _last = Duration.zero;
  double _t = 0;
  bool _still = false;
  final _tick = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_step);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Tests (which wait for the screen to go quiet) get still bubbles unless they ask for motion.
    final inTest = !kIsWeb && Platform.environment['FLUTTER_TEST'] == 'true' && Platform.environment['ASKVI_BUBBLES'] != '1';
    _still = MediaQuery.disableAnimationsOf(context) || inTest;
    if (_still) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _tick.dispose();
    super.dispose();
  }

  double _rand(double a, double b) => a + _random.nextDouble() * (b - a);

  void _build(Size size) {
    _size = size;
    _bubbles.clear();
    final k = (size.shortestSide / 390).clamp(.8, 1.5);
    _B make(_Kind kind, double r) => _B(kind, r * k);
    _bubbles
      ..add(make(_Kind.hero, 62))
      ..addAll([for (var i = 0; i < 5; i++) make(_Kind.face, _rand(32, 50))])
      ..addAll([for (var i = 0; i < 9; i++) make(_Kind.label, _rand(31, 42))])
      ..addAll([for (var i = 0; i < 4; i++) make(_Kind.icon, _rand(22, 30))])
      ..addAll([for (var i = 0; i < 10; i++) make(_Kind.plain, _rand(7, 19))]);
    var face = 0;
    for (final b in _bubbles) {
      _place(b, initial: true);
      if (b.kind == _Kind.face) b.variant = face++;
    }
    for (var round = 0; round < 60; round++) {
      _separate();
    }
  }

  void _place(_B b, {bool initial = false}) {
    b.p = Offset(_rand(b.r, math.max(b.r + 1, _size.width - b.r)), _rand(b.r, math.max(b.r + 1, _size.height - b.r)));
    b.v = Offset(_rand(-22, 22), _rand(-22, 22));
    if (b.kind != _Kind.face) b.variant = _random.nextInt(1000);
    b.life = b.kind == _Kind.hero ? 1e9 : _rand(5, 13);
    b.born = initial ? _t - _rand(0, b.life * .8) : _t;
    b.popStart = -1;
    b.rim = _rand(0, 6.28);
  }

  void _separate() {
    for (var i = 0; i < _bubbles.length; i++) {
      for (var j = i + 1; j < _bubbles.length; j++) {
        final a = _bubbles[i], b = _bubbles[j];
        final d = b.p - a.p;
        final dist = d.distance;
        final min = (a.r + b.r) * .92;
        if (dist < min && dist > .001) {
          final push = d / dist * ((min - dist) / 2);
          a.p -= push;
          b.p += push;
        }
      }
    }
  }

  void _pop(_B b) {
    if (b.popStart < 0 && b.kind != _Kind.hero) b.popStart = _t;
  }

  void _step(Duration now) {
    if (_bubbles.isEmpty) return;
    final dt = _last == Duration.zero ? .016 : math.min(.05, (now - _last).inMicroseconds / 1e6);
    _last = now;
    _t = now.inMilliseconds / 1000;
    for (var i = 0; i < _bubbles.length; i++) {
      final b = _bubbles[i];
      final r = b.r;
      var v = b.v;
      v += Offset(math.sin(_t * .7 + i * 1.7), math.cos(_t * .6 + i * 2.3)) * (9 * dt);
      final touch = _touch;
      if (touch != null) {
        final d = b.p - touch;
        final dist = d.distance;
        if (dist < 120 && dist > .5) v += d / dist * ((120 - dist) * 8 * dt);
      }
      v *= math.pow(.985, dt * 60).toDouble();
      final speed = v.distance;
      if (speed > 120) v = v / speed * 120;
      if (speed < 8 && speed > 0) v = v / speed * 8;
      var p = b.p + v * dt;
      if (p.dx < r) {
        p = Offset(r, p.dy);
        v = Offset(v.dx.abs(), v.dy);
      } else if (p.dx > _size.width - r) {
        p = Offset(_size.width - r, p.dy);
        v = Offset(-v.dx.abs(), v.dy);
      }
      if (p.dy < r) {
        p = Offset(p.dx, r);
        v = Offset(v.dx, v.dy.abs());
      } else if (p.dy > _size.height - r) {
        p = Offset(p.dx, _size.height - r);
        v = Offset(v.dx, -v.dy.abs());
      }
      b.p = p;
      b.v = v;
      // Coming and going: grow in, live a while, pop, come back somewhere else.
      if (b.popStart < 0 && _t - b.born > b.life) b.popStart = _t;
      if (b.popStart >= 0) {
        final pt = ((_t - b.popStart) / .3).clamp(0.0, 1.0);
        b.scale = 1 + .35 * pt;
        b.opacity = 1 - pt;
        if (pt >= 1) _place(b);
      } else {
        final g = ((_t - b.born) / .7).clamp(0.0, 1.0);
        b.scale = Curves.easeOutBack.transform(g);
        b.opacity = g;
      }
    }
    _separate();
    _tick.value++;
  }

  void _down(Offset at) {
    _touch = at;
    if (_still) return;
    for (final b in _bubbles.reversed) {
      if (b.opacity > .5 && (b.p - at).distance < b.r * b.scale) {
        _pop(b);
        HapticFeedback.selectionClick();
        break;
      }
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final size = Size(c.maxWidth, c.maxHeight);
      if (_bubbles.isEmpty || (size.width - _size.width).abs() + (size.height - _size.height).abs() > 40) _build(size);
      return ExcludeSemantics(
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (e) => _down(e.localPosition),
          onPointerMove: (e) => _touch = e.localPosition,
          onPointerUp: (_) => _touch = null,
          onPointerCancel: (_) => _touch = null,
          child: ClipRect(
            child: ValueListenableBuilder<int>(
              valueListenable: _tick,
              builder: (_, _, _) => Stack(
                clipBehavior: Clip.none,
                children: [
                  for (final b in _bubbles)
                    Positioned(
                      left: b.p.dx - b.r,
                      top: b.p.dy - b.r,
                      width: b.r * 2,
                      height: b.r * 2,
                      child: Opacity(
                        opacity: _still ? 1 : b.opacity.clamp(0.0, 1.0),
                        child: Transform.scale(scale: _still ? 1 : b.scale, child: RepaintBoundary(child: _Glass(b, widget, _t))),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _Glass extends StatelessWidget {
  const _Glass(this.b, this.w, this.t);
  final _B b;
  final FloatingBubbles w;
  final double t;

  @override
  Widget build(BuildContext context) {
    final r = b.r;
    final hero = b.kind == _Kind.hero;
    Widget content;
    switch (b.kind) {
      case _Kind.face:
        content = Padding(
          padding: const EdgeInsets.all(3.5),
          child: ClipOval(child: Image.asset(_faces[b.variant % _faces.length], fit: BoxFit.cover, cacheWidth: (r * 4).round())),
        );
      case _Kind.label:
        final text = w.labels.isEmpty ? '' : w.labels[b.variant % w.labels.length];
        content = Padding(
          padding: EdgeInsets.all(r * .2),
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(text, maxLines: 1, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: .1)),
            ),
          ),
        );
      case _Kind.icon:
        content = Icon(_icons[b.variant % _icons.length], size: r * .85, color: b.variant.isEven ? Colors.white : const Color(0xFFFFD27A));
      case _Kind.plain:
        content = const SizedBox.shrink();
      case _Kind.hero:
        final line = w.team.isEmpty ? '' : w.team[(t / 2.4).floor() % w.team.length];
        final phase = (t % 2.4) / 2.4;
        final o = math.min(1.0, math.min(phase * 6, (1 - phase) * 6));
        content = Padding(
          padding: EdgeInsets.all(r * .16),
          child: Center(
            child: Opacity(
              opacity: o.clamp(0.0, 1.0),
              child: Text(line, textAlign: TextAlign.center, maxLines: 3, style: const TextStyle(color: Colors.white, fontSize: 14, height: 1.2, fontWeight: FontWeight.w700)),
            ),
          ),
        );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: hero
                ? const RadialGradient(center: Alignment(-.3, -.4), colors: [Color(0xCC1E3A8A), Color(0xE60B1B4D)])
                : const RadialGradient(center: Alignment(-.35, -.45), radius: 1.0, colors: [Color(0x48FFFFFF), Color(0x0FFFFFFF)]),
            boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 14, offset: Offset(0, 6))],
          ),
          child: content,
        ),
        CustomPaint(painter: _Rim(b.rim, hero)),
        if (r > 16)
          Align(
            alignment: const Alignment(-.5, -.6),
            child: FractionallySizedBox(widthFactor: .28, heightFactor: .14, child: DecoratedBox(decoration: BoxDecoration(color: const Color(0x66FFFFFF), borderRadius: BorderRadius.circular(99)))),
          ),
      ],
    );
  }
}

/// The rainbow edge a soap bubble has.
class _Rim extends CustomPainter {
  const _Rim(this.angle, this.hero);
  final double angle;
  final bool hero;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = hero ? 3 : (size.width > 44 ? 2 : 1.3)
      ..shader = SweepGradient(
        transform: GradientRotation(angle),
        colors: hero
            ? const [Color(0xFFF5A30F), Color(0xFFFFD27A), Color(0xFFF5A30F), Color(0xFFFFB84D), Color(0xFFF5A30F)]
            : const [Color(0xCCFF9AD5), Color(0xCC7FE3FF), Color(0xCCFFE98A), Color(0xCCB69CFF), Color(0xCCFF9AD5)],
      ).createShader(rect);
    canvas.drawCircle(size.center(Offset.zero), size.width / 2 - 1.2, paint);
  }

  @override
  bool shouldRepaint(_Rim old) => old.angle != angle || old.hero != hero;
}
