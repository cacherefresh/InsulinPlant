import 'dart:math' as math;

import 'package:flutter/material.dart';

const _flame = Color(0xFFFF8A1F);
const _gold = Color(0xFFFFD23F);

/// The page background: a safflower drawn in light on the page, with a
/// few petals drifting down past it. Purely decorative; it takes no taps and
/// sits behind [child].
class SafflowerBackdrop extends StatefulWidget {
  const SafflowerBackdrop({super.key, required this.child});
  final Widget child;

  /// Whether the petals move. Tests turn this off, because an animation that
  /// never ends would keep them waiting forever. Readers who ask their device
  /// for reduced motion get still petals too.
  static bool petalsFall = true;

  @override
  State<SafflowerBackdrop> createState() => _SafflowerBackdropState();
}

class _SafflowerBackdropState extends State<SafflowerBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 90),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = !SafflowerBackdrop.petalsFall ||
        MediaQuery.disableAnimationsOf(context);
    if (still) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _PlantPainter(Theme.of(context).colorScheme.primary),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: _PetalPainter(_clock)),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

/// A point on the curve from [a] to [b] bent toward [c], and which way the
/// curve is heading there.
(Offset, double) _along(Offset a, Offset c, Offset b, double t) {
  final u = 1 - t;
  final p = a * (u * u) + c * (2 * u * t) + b * (t * t);
  final d = (c - a) * (2 * u) + (b - c) * (2 * t);
  return (p, d.direction);
}

/// The plant. Drawn once, in units of its own height, standing at the lower
/// left of the page.
class _PlantPainter extends CustomPainter {
  const _PlantPainter(this._stem);

  /// The green of the stem and leaves, from the theme in use.
  final Color _stem;

  @override
  void paint(Canvas canvas, Size size) {
    final narrow = size.width < 700;
    final h = math.min(size.height * 0.96, 860.0);
    // On the left, clear of the "In short" panel on the right.
    final baseX = narrow ? 58.0 : math.max(150.0, h * 0.30);
    // Fainter on a phone, where it sits behind the text.
    final strength = narrow ? 0.42 : 1.0;

    // A haze of light behind it, so it glows rather than sits flat.
    final haze = Offset(baseX, size.height - h * 0.62);
    canvas.drawCircle(
      haze,
      h * 0.55,
      Paint()
        ..shader = RadialGradient(colors: [
          _stem.withValues(alpha: 0.10 * strength),
          _flame.withValues(alpha: 0.04 * strength),
          Colors.transparent,
        ], stops: const [0, 0.55, 1])
            .createShader(Rect.fromCircle(center: haze, radius: h * 0.55)),
    );

    canvas.save();
    canvas.translate(baseX, size.height + 4);
    canvas.scale(h);

    final rnd = math.Random(7);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = _stem.withValues(alpha: 0.42 * strength);

    void stroke(Offset a, Offset c, Offset b, double width) {
      canvas.drawPath(
        Path()
          ..moveTo(a.dx, a.dy)
          ..quadraticBezierTo(c.dx, c.dy, b.dx, b.dy),
        line..strokeWidth = width,
      );
    }

    void leaf(Offset at, double angle, double length) {
      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(angle);
      final w = length * 0.17;
      final shape = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(length * 0.45, -w, length, 0)
        ..quadraticBezierTo(length * 0.45, w, 0, 0);
      canvas.drawPath(
          shape, Paint()..color = _stem.withValues(alpha: 0.07 * strength));
      canvas.drawPath(shape, line..strokeWidth = 0.0022);
      canvas.drawLine(Offset.zero, Offset(length * 0.92, 0),
          line..strokeWidth = 0.0014);
      // Safflower is a thistle: the leaf edges carry small spines.
      for (var i = 1; i <= 4; i++) {
        final x = length * (0.18 + i * 0.16);
        final edge = w * (0.62 - (i - 2.2).abs() * 0.10);
        for (final side in const [-1.0, 1.0]) {
          canvas.drawLine(
            Offset(x, side * edge),
            Offset(x + length * 0.05, side * (edge + length * 0.045)),
            line..strokeWidth = 0.0012,
          );
        }
      }
      canvas.restore();
    }

    void head(Offset at, double angle, double s) {
      canvas.save();
      canvas.translate(at.dx, at.dy);
      // Local x runs along the stem, out through the flower.
      canvas.rotate(angle);

      // The glow of the florets.
      canvas.drawCircle(
        Offset(s * 1.5, 0),
        s * 1.5,
        Paint()
          ..color = _flame.withValues(alpha: 0.20 * strength)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.9),
      );

      // Bracts: the ring of pointed leaves cupping the bud.
      for (var i = -2; i <= 2; i++) {
        canvas.save();
        canvas.rotate(i * 0.5);
        final bract = Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(s * 0.5, -s * 0.22, s * 1.05, 0)
          ..quadraticBezierTo(s * 0.5, s * 0.22, 0, 0);
        canvas.drawPath(
            bract, Paint()..color = _stem.withValues(alpha: 0.10 * strength));
        canvas.drawPath(bract, line..strokeWidth = 0.0016);
        canvas.restore();
      }

      // The bud.
      final bud = Rect.fromCenter(
          center: Offset(s * 0.55, 0), width: s * 1.15, height: s * 0.95);
      canvas.drawOval(
          bud, Paint()..color = _stem.withValues(alpha: 0.16 * strength));
      canvas.drawOval(bud, line..strokeWidth = 0.002);

      // The florets: a tuft of orange threads out of the top of the bud.
      final thread = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 0.0026;
      const count = 26;
      for (var i = 0; i < count; i++) {
        final spread = (i / (count - 1) - 0.5) * 1.9;
        final reach = s * (1.05 + rnd.nextDouble() * 0.55) *
            (1 - spread.abs() * 0.22);
        final from = Offset(s * 0.95, spread * s * 0.22);
        final to = from + Offset.fromDirection(spread * 0.62, reach);
        final bend = from +
            Offset.fromDirection(spread * 0.30, reach * 0.55);
        thread.color = Color.lerp(_flame, _gold, rnd.nextDouble())!
            .withValues(alpha: 0.72 * strength);
        canvas.drawPath(
          Path()
            ..moveTo(from.dx, from.dy)
            ..quadraticBezierTo(bend.dx, bend.dy, to.dx, to.dy),
          thread,
        );
      }
      canvas.restore();
    }

    // The main stem, base to crown.
    const root = Offset.zero;
    const bendAt = Offset(-0.07, -0.48);
    const crown = Offset(0.015, -0.84);
    stroke(root, bendAt, crown, 0.0075);

    // Side branches, alternating, each ending in a flower.
    const branches = [
      (0.26, Offset(-0.25, -0.50)),
      (0.38, Offset(0.23, -0.60)),
      (0.52, Offset(-0.19, -0.74)),
      (0.66, Offset(0.16, -0.83)),
    ];
    for (final (t, tip) in branches) {
      final (from, _) = _along(root, bendAt, crown, t);
      final via = Offset(from.dx + (tip.dx - from.dx) * 0.72,
          from.dy + (tip.dy - from.dy) * 0.22);
      stroke(from, via, tip, 0.0045);
      for (final lt in const [0.34, 0.66]) {
        final (p, dir) = _along(from, via, tip, lt);
        final side = tip.dx < 0 ? -1.0 : 1.0;
        leaf(p, dir + side * (lt < 0.5 ? 0.9 : -0.9), 0.085);
      }
      final (_, dir) = _along(from, via, tip, 1);
      head(tip, dir, 0.040);
    }

    // Leaves up the main stem, left then right.
    var side = 1.0;
    for (final t in const [0.08, 0.17, 0.32, 0.45, 0.59, 0.74]) {
      final (p, dir) = _along(root, bendAt, crown, t);
      leaf(p, dir + side * 1.0, 0.13 - t * 0.05);
      side = -side;
    }

    final (_, up) = _along(root, bendAt, crown, 1);
    head(crown, up, 0.052);

    canvas.restore();
  }

  @override
  bool shouldRepaint(_PlantPainter oldDelegate) => oldDelegate._stem != _stem;
}

class _Petal {
  _Petal(math.Random r)
      : x = 0.12 + r.nextDouble() * 0.88,
        phase = r.nextDouble(),
        falls = 2 + r.nextInt(3),
        sways = 3 + r.nextInt(4),
        spins = (r.nextBool() ? 1 : -1) * (2 + r.nextInt(3)),
        drift = 14 + r.nextDouble() * 26,
        length = 9 + r.nextDouble() * 9,
        warmth = r.nextDouble();

  final double x, phase, drift, length, warmth;

  /// Whole numbers of falls, sways and turns per lap of the clock, so the
  /// loop has no visible seam.
  final int falls, sways, spins;
}

/// The falling petals. Repaints on every tick of [clock]; the plant behind it
/// does not.
class _PetalPainter extends CustomPainter {
  _PetalPainter(this.clock) : super(repaint: clock);

  final Animation<double> clock;
  static final _petals = [
    for (var i = 0, r = math.Random(21); i < 18; i++) _Petal(r),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final v = clock.value;
    final count = size.width < 700 ? 9 : _petals.length;
    final paint = Paint();
    for (final p in _petals.take(count)) {
      final fall = (p.phase + v * p.falls) % 1.0;
      final turn = 2 * math.pi * (v * p.sways + p.phase);
      final at = Offset(
        p.x * size.width + math.sin(turn) * p.drift,
        -20 + fall * (size.height + 40),
      );
      // Fade in at the top and out at the bottom.
      final fade = math.min(1.0, math.min(fall, 1 - fall) * 8);
      paint.color = Color.lerp(_flame, _gold, p.warmth)!
          .withValues(alpha: 0.50 * fade);

      canvas.save();
      canvas.translate(at.dx, at.dy);
      canvas.rotate(2 * math.pi * (v * p.spins + p.phase) +
          math.sin(turn) * 0.5);
      final l = p.length;
      canvas.drawPath(
        Path()
          ..moveTo(-l / 2, 0)
          ..quadraticBezierTo(0, -l * 0.26, l / 2, 0)
          ..quadraticBezierTo(0, l * 0.26, -l / 2, 0),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PetalPainter oldDelegate) => false;
}
