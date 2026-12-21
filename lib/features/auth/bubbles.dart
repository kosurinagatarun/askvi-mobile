import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import '../../design/icons.dart';

/// Soft glass bubbles that drift around and move away from a finger. Each holds one of the AI team's
/// faces or a small icon (invoices, payroll, VAT, licences). They are decoration only: nothing here is tapped.
class FloatingBubbles extends StatefulWidget {
  const FloatingBubbles({super.key});
  @override
  State<FloatingBubbles> createState() => _FloatingBubblesState();
}

class _Spec {
  const _Spec(this.radius, {this.photo, this.icon, this.tint});
  final double radius;
  final String? photo;
  final IconData? icon;
  final Color? tint;
}

const _specs = <_Spec>[
  _Spec(46, photo: 'assets/photos/agents/sarah.webp'),
  _Spec(40, icon: TI.invoices, tint: Color(0xFFFFFFFF)),
  _Spec(54, photo: 'assets/photos/agents/akash.webp'),
  _Spec(32, icon: TI.vat, tint: Color(0xFFFFD27A)),
  _Spec(42, photo: 'assets/photos/agents/raya.webp'),
  _Spec(36, icon: TI.payroll, tint: Color(0xFFFFFFFF)),
  _Spec(30, icon: TI.compliance, tint: Color(0xFFFFD27A)),
  _Spec(26, icon: TI.starFilled, tint: Color(0xFFF5A30F)),
  _Spec(34, icon: TI.documents, tint: Color(0xFFFFFFFF)),
];

class _FloatingBubblesState extends State<FloatingBubbles> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _random = math.Random(11);
  final _pos = <Offset>[];
  final _vel = <Offset>[];
  Size _size = Size.zero;
  Offset? _touch;
  Duration _last = Duration.zero;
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
    final still = MediaQuery.disableAnimationsOf(context) || inTest;
    if (still) {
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

  void _seed(Size size) {
    _size = size;
    _pos.clear();
    _vel.clear();
    for (final s in _specs) {
      _pos.add(Offset(s.radius + _random.nextDouble() * math.max(1, size.width - 2 * s.radius), s.radius + _random.nextDouble() * math.max(1, size.height - 2 * s.radius)));
      _vel.add(Offset((_random.nextDouble() - .5) * 26, (_random.nextDouble() - .5) * 26));
    }
    // Spread them out so none start on top of another.
    for (var round = 0; round < 40; round++) {
      _separate();
    }
  }

  void _separate() {
    for (var i = 0; i < _specs.length; i++) {
      for (var j = i + 1; j < _specs.length; j++) {
        final d = _pos[j] - _pos[i];
        final dist = d.distance;
        final min = _specs[i].radius + _specs[j].radius + 6;
        if (dist < min && dist > .001) {
          final push = d / dist * ((min - dist) / 2);
          _pos[i] -= push;
          _pos[j] += push;
        }
      }
    }
  }

  void _step(Duration now) {
    if (_pos.isEmpty) return;
    final dt = _last == Duration.zero ? .016 : math.min(.05, (now - _last).inMicroseconds / 1e6);
    _last = now;
    final t = now.inMilliseconds / 1000;
    for (var i = 0; i < _specs.length; i++) {
      final r = _specs[i].radius;
      var v = _vel[i];
      // A slow wander so they never settle.
      v += Offset(math.sin(t * .7 + i * 1.7), math.cos(t * .6 + i * 2.3)) * (9 * dt);
      final touch = _touch;
      if (touch != null) {
        final d = _pos[i] - touch;
        final dist = d.distance;
        if (dist < 130 && dist > .5) v += d / dist * ((130 - dist) * 9 * dt);
      }
      v *= math.pow(.985, dt * 60).toDouble();
      final speed = v.distance;
      if (speed > 140) v = v / speed * 140;
      if (speed < 10 && speed > 0) v = v / speed * 10;
      var p = _pos[i] + v * dt;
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
      _pos[i] = p;
      _vel[i] = v;
    }
    _separate();
    _tick.value++;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final size = Size(c.maxWidth, c.maxHeight);
      if (_pos.isEmpty || (size.width - _size.width).abs() + (size.height - _size.height).abs() > 40) _seed(size);
      return ExcludeSemantics(
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (e) => _touch = e.localPosition,
          onPointerMove: (e) => _touch = e.localPosition,
          onPointerUp: (_) => _touch = null,
          onPointerCancel: (_) => _touch = null,
          child: ClipRect(
            child: ValueListenableBuilder<int>(
              valueListenable: _tick,
              builder: (_, _, _) => Stack(
                clipBehavior: Clip.none,
                children: [
                  for (var i = 0; i < _specs.length; i++)
                    Positioned(
                      left: _pos[i].dx - _specs[i].radius,
                      top: _pos[i].dy - _specs[i].radius,
                      width: _specs[i].radius * 2,
                      height: _specs[i].radius * 2,
                      child: RepaintBoundary(child: _Glass(_specs[i])),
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
  const _Glass(this.spec);
  final _Spec spec;
  @override
  Widget build(BuildContext context) {
    final r = spec.radius;
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(center: Alignment(-.4, -.5), radius: 1.0, colors: [Color(0x55FFFFFF), Color(0x14FFFFFF)]),
        border: Border.all(color: const Color(0x66FFFFFF), width: 1.2),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 8))],
      ),
      child: Padding(
        padding: EdgeInsets.all(spec.photo != null ? 4 : 0),
        child: spec.photo != null
            ? ClipOval(child: Image.asset(spec.photo!, fit: BoxFit.cover, cacheWidth: (r * 4).round()))
            : Icon(spec.icon, size: r * .8, color: spec.tint),
      ),
    );
  }
}
