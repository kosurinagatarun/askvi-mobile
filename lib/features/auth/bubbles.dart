import 'dart:io' show Platform;
import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import '../../design/icons.dart';
import '../../l10n/l10n.dart';
import '../vi/vi_agents.dart';

/// Five glass balloons, each a problem a business owner has. One pops by itself every few seconds
/// (or when tapped): the teammate who handles it appears, and a card says the work is done.
/// When all five have popped, new balloons float in and it starts again. Decoration only.
class ProblemBalloons extends StatefulWidget {
  const ProblemBalloons({super.key});
  @override
  State<ProblemBalloons> createState() => _ProblemBalloonsState();
}

class _Item {
  const _Item(this.agent, this.ring, this.dones, this.fx, this.fy);
  final ViAgent agent;
  final Color ring;
  final List<String Function(AppLocalizations)> dones;
  final double fx, fy; // where it floats, as a share of the balloon field
}

final _items = <_Item>[
  _Item(ViAgent.akash, const Color(0xFF4ADE9A), [(l) => l.doneInvoice], .08, .04),
  _Item(ViAgent.akash, const Color(0xFF4ADE9A), [(l) => l.doneExpense], .92, .16),
  _Item(ViAgent.raya, const Color(0xFFFF8A3D), [(l) => l.donePayroll], .12, .50),
  _Item(ViAgent.sarah, const Color(0xFFF5A30F), [(l) => l.doneReminder], .90, .66),
  _Item(ViAgent.sarah, const Color(0xFF7FB0FF), [(l) => l.doneVat, (l) => l.doneCt], .50, .90),
];

String _problem(AppLocalizations l, int i) => [l.problemInvoices, l.problemReceipts, l.problemPayroll, l.problemLicence, l.problemTax][i];

class _ProblemBalloonsState extends State<ProblemBalloons> with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final _tick = ValueNotifier<int>(0);
  final _popAt = List<double?>.filled(5, null);
  final _order = <int>[]; // balloons in the order they popped
  double _t = 0, _cycle = 0, _lastPop = 0, _doneAt = -1;
  bool _still = false;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_step);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final inTest = !kIsWeb && Platform.environment['FLUTTER_TEST'] == 'true' && Platform.environment['ASKVI_BUBBLES'] != '1';
    _still = MediaQuery.disableAnimationsOf(context) || inTest;
    if (_still) {
      _ticker.stop();
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _tick.dispose();
    super.dispose();
  }

  void _pop(int i) {
    if (_popAt[i] != null) return;
    _popAt[i] = _t;
    _order.add(i);
    _lastPop = _t;
    HapticFeedback.selectionClick();
  }

  void _step(Duration now) {
    _t = now.inMilliseconds / 1000;
    if (_order.length < 5) {
      if (_t - math.max(_lastPop, _cycle) > (_order.isEmpty ? 2.4 : 3.2)) {
        final next = List.generate(5, (i) => i).firstWhere((i) => _popAt[i] == null);
        _pop(next);
      }
    } else {
      _doneAt = _doneAt < 0 ? _t : _doneAt;
      if (_t - _doneAt > 2.4) {
        // New balloons float in and it starts again.
        for (var i = 0; i < 5; i++) {
          _popAt[i] = null;
        }
        _order.clear();
        _cycle = _t;
        _lastPop = _t;
        _doneAt = -1;
      }
    }
    _tick.value++;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, c) {
          final w = c.maxWidth, h = c.maxHeight;
          final showCards = h >= 380;
          final top = showCards ? 104.0 : 0.0; // the teammate's face
          final bottom = showCards ? 104.0 : 0.0; // the done cards
          final fieldH = math.max(120.0, h - top - bottom);
          final d = (math.min(w, fieldH * 1.1) * .26).clamp(66.0, 110.0);
          return ValueListenableBuilder<int>(
            valueListenable: _tick,
            builder: (_, _, _) {
              final children = <Widget>[];
              // Balloons.
              for (var i = 0; i < 5; i++) {
                final item = _items[i];
                final pop = _popAt[i];
                final age = pop == null ? -1.0 : _t - pop;
                final born = _still ? 1.0 : Curves.easeOutBack.transform(((_t - _cycle - i * .15) / .7).clamp(0.0, 1.0));
                // Each balloon wanders slowly over the whole field on its own loop.
                final rx = (w - d) / 2, ry = (fieldH - d) / 2;
                final px = _still ? item.fx * 2 - 1 : math.sin(_t * (.16 + i * .035) + i * 2.3);
                final py = _still ? item.fy * 2 - 1 : math.cos(_t * (.13 + i * .03) + i * 1.4);
                final cx = w / 2 + px * rx, cy = top + fieldH / 2 + py * ry;
                if (age > .5) continue;
                final scale = age < 0 ? born : 1 + age * .5;
                final opacity = age < 0 ? born.clamp(0.0, 1.0) : (1 - age / .5).clamp(0.0, 1.0);
                if (age >= 0) children.add(Positioned(left: cx - d, top: cy - d, width: d * 2, height: d * 2, child: CustomPaint(painter: _Burst(age / .5, item.ring))));
                children.add(
                  Positioned(
                    left: cx - d / 2,
                    top: cy - d / 2,
                    width: d,
                    height: d,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _still ? null : () => _pop(i),
                      child: Opacity(opacity: opacity, child: Transform.scale(scale: scale, child: _Balloon(_problem(l, i), item.ring))),
                    ),
                  ),
                );
              }
              // The teammate who is working now, and what is done.
              if (showCards) {
                final lastItem = _order.isEmpty ? null : _items[_order.last];
                if (lastItem != null) {
                  final key = '${lastItem.agent.name}${_order.length}';
                  children.add(
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 6,
                      height: top - 6,
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey(key),
                        tween: Tween(begin: .3, end: 1),
                        duration: const Duration(milliseconds: 600),
                        curve: Curves.elasticOut,
                        builder: (_, v, child) => Opacity(opacity: v.clamp(0.0, 1.0), child: Transform.scale(scale: v, child: child)),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: lastItem.agent.colour, width: 3), boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 14, offset: Offset(0, 6))]),
                              child: ViAgentFace(lastItem.agent, size: 58),
                            ),
                            const SizedBox(height: 4),
                            Text(lastItem.agent.fullName, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                // Done cards: the latest two, newest at the bottom.
                final cards = <(ViAgent, String, int)>[];
                for (final i in _order) {
                  for (final done in _items[i].dones) {
                    cards.add((_items[i].agent, done(l), cards.length));
                  }
                }
                final shown = cards.length > 2 ? cards.sublist(cards.length - 2) : cards;
                final fading = _doneAt >= 0 ? (1 - ((_t - _doneAt - 1.6) / .8)).clamp(0.0, 1.0) : 1.0;
                for (final (n, card) in shown.indexed) {
                  children.add(
                    Positioned(
                      left: 24,
                      right: 24,
                      bottom: 6 + (shown.length - 1 - n) * 48.0,
                      height: 42,
                      child: TweenAnimationBuilder<double>(
                        key: ValueKey('${card.$3}'),
                        tween: Tween(begin: 0, end: 1),
                        duration: const Duration(milliseconds: 450),
                        curve: Curves.easeOutCubic,
                        builder: (_, v, child) => Opacity(opacity: v * fading, child: Transform.translate(offset: Offset(0, (1 - v) * 18), child: child)),
                        child: _DoneCard(card.$1, card.$2),
                      ),
                    ),
                  );
                }
              }
              return GestureDetector(behavior: HitTestBehavior.translucent, child: Stack(clipBehavior: Clip.none, children: children));
            },
          );
        },
      ),
    );
  }
}

class _Balloon extends StatelessWidget {
  const _Balloon(this.text, this.ring);
  final String text;
  final Color ring;
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const RadialGradient(center: Alignment(-.35, -.45), radius: 1.0, colors: [Color(0x2EFFFFFF), Color(0x05FFFFFF)]),
          border: Border.all(color: ring.withValues(alpha: .75), width: 1.5),
          boxShadow: [BoxShadow(color: ring.withValues(alpha: .18), blurRadius: 18)],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Center(
            child: Text(text, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.25, fontWeight: FontWeight.w700)),
          ),
        ),
      ),
      Align(alignment: const Alignment(-.5, -.62), child: FractionallySizedBox(widthFactor: .26, heightFactor: .12, child: DecoratedBox(decoration: BoxDecoration(color: const Color(0x77FFFFFF), borderRadius: BorderRadius.circular(99))))),
    ],
  );
}

class _DoneCard extends StatelessWidget {
  const _DoneCard(this.agent, this.text);
  final ViAgent agent;
  final String text;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(color: const Color(0x2EFFFFFF), borderRadius: BorderRadius.circular(16), border: Border.all(color: agent.colour, width: 1.4)),
    child: Row(
      children: [
        ViAgentFace(agent, size: 28),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(children: [TextSpan(text: '${agent.name}  ', style: const TextStyle(fontWeight: FontWeight.w700)), TextSpan(text: text)]),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
        ),
        Container(width: 22, height: 22, decoration: const BoxDecoration(color: Color(0xFF2BB673), shape: BoxShape.circle), child: const Icon(TI.check, size: 14, color: Colors.white)),
      ],
    ),
  );
}

/// Sparks flying out when a balloon pops.
class _Burst extends CustomPainter {
  _Burst(this.t, this.colour);
  final double t;
  final Color colour;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r0 = size.width / 2 * .45;
    for (var i = 0; i < 14; i++) {
      final a = i * 2 * math.pi / 14;
      final dist = r0 + t * size.width * (.22 + (i % 3) * .05);
      final radius = (5 - (i % 3)) * (1 - t);
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * dist, math.max(0, radius), Paint()..color = (i.isEven ? colour : const Color(0xFFFFD27A)).withValues(alpha: 1 - t));
    }
  }

  @override
  bool shouldRepaint(_Burst old) => old.t != t;
}
