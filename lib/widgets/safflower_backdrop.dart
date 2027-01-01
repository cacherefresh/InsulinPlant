import 'dart:math' as math;

import 'package:flutter/material.dart';

const _flame = Color(0xFFFF8A1F);
const _gold = Color(0xFFFFD23F);

/// The page background: a safflower drawn in light on the page, with a
/// few petals drifting down past it. A magnifying glass over one branch shows
/// the gene that is added to it. One flower drops seeds that turn to oil
/// and fill a vial, and the filled vials ride a line along the bottom of the
/// page and out through a door to the patient. Purely decorative; it takes no taps and sits behind [child].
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
              child: CustomPaint(
                painter: _LensPainter(
                  _clock,
                  accent: Theme.of(context).colorScheme.primary,
                  page: Theme.of(context).colorScheme.surface,
                  ink: Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: _PetalPainter(_clock),
                foregroundPainter: _LinePainter(
                  _clock,
                  ink: Theme.of(context).colorScheme.onSurface,
                  accent: Theme.of(context).colorScheme.primary,
                  page: Theme.of(context).colorScheme.surface,
                ),
              ),
            ),
          ),
        ),
        widget.child,
      ],
    );
  }
}

/// Where the plant stands on a page of [size]: its height, where its root
/// sits, and whether the page is phone-narrow.
({double h, double baseX, bool narrow}) _stand(Size size) {
  final narrow = size.width < 700;
  final h = math.min(size.height * 0.96, 860.0);
  // On the left, clear of the "In short" panel on the right.
  return (h: h, baseX: narrow ? 58.0 : math.max(150.0, h * 0.30), narrow: narrow);
}

/// The tip of the branch whose flower drops the seeds, in plant units. It is
/// a high flower to the right of the stem: the seeds get a long fall, the
/// vial under it stands clear of the stem, and on a wide page both stay in
/// the margin beside the text.
const _seedTip = Offset(0.16, -0.83);

/// Where the magnifying glass hovers, in plant units: over the lowest of the
/// left-hand branches, about halfway up the plant.
const _lensAt = Offset(-0.15, -0.53);

/// The same spot on the page.
Offset _seedHead(Size size) {
  final at = _stand(size);
  return Offset(
      at.baseX + _seedTip.dx * at.h, size.height + 4 + _seedTip.dy * at.h);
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
    final (:h, :baseX, :narrow) = _stand(size);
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
      (0.66, _seedTip),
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

/// The line along the bottom of the page. A flower drops three seeds; on the
/// way down each turns into a drop of oil and lands in the empty vial waiting
/// below. Empty vials come in from the left. When the one under the flower is
/// full the line moves one place to the right, the vial is capped as it goes,
/// and the next empty one takes its place. At the right-hand end the capped
/// vials leave through a door marked "to Diabetic Patient".
class _LinePainter extends CustomPainter {
  _LinePainter(
    this.clock, {
    required this.ink,
    required this.accent,
    required this.page,
  }) : super(repaint: clock);

  final Animation<double> clock;

  /// The colour glass and the belt are drawn in, from the theme in use.
  final Color ink;

  /// The door's frame and sign, and the colour of the page behind it.
  final Color accent;
  final Color page;

  /// Vials filled per lap of the clock. A whole number, so the loop has no
  /// visible seam: at 90 seconds a lap, each vial takes six.
  static const _cycles = 15;

  /// The first part of each cycle, while the line moves one place along.
  static const _move = 0.15;

  /// When each of the three seeds lets go, and how long it takes to land.
  static const _starts = [0.15, 0.34, 0.53];
  static const _fall = 0.26;

  static const _spacing = 64.0;
  static const _seed = Color(0xFFF3E9D2);
  static const _oil = Color(0xFFFFC533);
  static const _insulin = Color(0xFFBFE9FF);

  static double _smooth(double t) {
    final x = t.clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = (clock.value * _cycles) % 1.0;
    final head = _seedHead(size);
    final strength = _stand(size).narrow ? 0.55 : 0.85;
    final beltY = size.height - 8;
    final moved = c < _move ? _smooth(c / _move) : 1.0;

    // The belt, with ticks that travel so it reads as moving.
    final rail = Paint()
      ..color = ink.withValues(alpha: 0.30 * strength)
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, beltY), Offset(size.width, beltY), rail);
    final start = head.dx % 16 - 16 + (moved * _spacing) % 16;
    for (var x = start; x < size.width + 16; x += 16) {
      canvas.drawLine(Offset(x, beltY + 2), Offset(x + 3, beltY + 6), rail);
    }

    // How full the vial under the flower is: a third for each drop landed.
    var level = 0.0;
    for (final at in _starts) {
      level += _smooth((c - at - _fall) / 0.05) / 3;
    }

    // Vials to the left of the flower are still empty, the one under it is
    // filling, and those to the right are full and capped.
    final door = Rect.fromLTRB(
        size.width - 58, beltY - 56, size.width - 14, beltY);
    _doorway(canvas, door, strength);
    canvas.save();
    // Vials vanish as they pass through the middle of the doorway.
    canvas.clipRect(Rect.fromLTRB(0, 0, door.center.dx, size.height));
    final done = -((size.width - head.dx) / _spacing).ceil() - 1;
    final waiting = (head.dx / _spacing).ceil() + 1;
    for (var m = done; m <= waiting; m++) {
      final x = head.dx - (m + 1 - moved) * _spacing;
      _vial(
        canvas,
        Offset(x, beltY),
        strength,
        fill: m < 0 ? 1 : (m == 0 ? level : 0),
        // The cap goes on as the vial pulls away from under the flower.
        sealed: m < -1 ? 1 : (m == -1 ? moved : 0),
      );
    }
    canvas.restore();
    _doorFrame(canvas, door, size, strength);

    // The seeds, and the oil they become.
    final mouth = Offset(head.dx, beltY - 34);
    for (var i = 0; i < _starts.length; i++) {
      final t = (c - _starts[i]) / _fall;
      if (t <= 0 || t >= 1) continue;
      final at = Offset(
        head.dx + math.sin(t * 7 + i * 2.1) * 4 * (1 - t),
        head.dy + (mouth.dy - head.dy) * math.pow(t, 1.7),
      );
      final turned = _smooth((t - 0.30) / 0.25);

      if (turned < 1) {
        canvas.save();
        canvas.translate(at.dx, at.dy);
        canvas.rotate(t * 5 + i);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 4.5, height: 9),
          Paint()..color = _seed.withValues(alpha: (1 - turned) * strength),
        );
        canvas.restore();
      }
      if (turned > 0) {
        const r = 3.6;
        canvas.drawCircle(
          at,
          r * 2.2,
          Paint()
            ..color = _oil.withValues(alpha: 0.30 * turned * strength)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
        );
        canvas.drawPath(
          Path()
            ..moveTo(at.dx, at.dy - r * 2.3)
            ..quadraticBezierTo(at.dx + r * 1.3, at.dy - r * 0.2, at.dx + r, at.dy + r * 0.3)
            ..arcToPoint(Offset(at.dx - r, at.dy + r * 0.3),
                radius: const Radius.circular(r))
            ..quadraticBezierTo(at.dx - r * 1.3, at.dy - r * 0.2, at.dx, at.dy - r * 2.3),
          Paint()..color = _oil.withValues(alpha: turned * strength),
        );
      }
    }
  }

  static RRect _arch(Rect door) => RRect.fromRectAndCorners(door,
      topLeft: const Radius.circular(20), topRight: const Radius.circular(20));

  /// The dark opening of the door, drawn under the vials.
  void _doorway(Canvas canvas, Rect door, double strength) {
    canvas.drawRRect(_arch(door), Paint()..color = page);
    canvas.drawRRect(
      _arch(door),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            accent.withValues(alpha: 0.04 * strength),
            accent.withValues(alpha: 0.30 * strength),
          ],
        ).createShader(door),
    );
  }

  /// The door's frame, its far half, and the sign over it, drawn over the
  /// vials so they are seen going in.
  void _doorFrame(Canvas canvas, Rect door, Size size, double strength) {
    canvas.drawRRect(
      _arch(door),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = accent.withValues(alpha: 0.75 * strength),
    );

    final sign = TextPainter(
      text: TextSpan(
        text: 'to Diabetic Patient',
        style: TextStyle(
          fontFamily: 'Exo 2',
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: accent.withValues(alpha: 0.95 * strength),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final plate = Rect.fromLTWH(
      size.width - 8 - sign.width - 14,
      door.top - sign.height - 14,
      sign.width + 14,
      sign.height + 8,
    );
    final shape = RRect.fromRectAndRadius(plate, const Radius.circular(6));
    canvas.drawRRect(shape, Paint()..color = page.withValues(alpha: 0.85));
    canvas.drawRRect(
      shape,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = accent.withValues(alpha: 0.55 * strength),
    );
    sign.paint(canvas, plate.topLeft + const Offset(7, 4));
  }

  /// How much of a full vial is liquid. The rest is the air left under the cap.
  static const _full = 0.9;

  /// One vial standing on the belt at [foot]. [fill] is how far along filling
  /// it is, 0 to 1, where 1 leaves a tenth of the vial as air.
  /// [sealed] is how far along it is from open and oil-gold to capped,
  /// labelled and clear.
  void _vial(Canvas canvas, Offset foot, double strength,
      {required double fill, required double sealed}) {
    final x = foot.dx;
    final y = foot.dy;
    final body = RRect.fromLTRBR(x - 10, y - 28, x + 10, y, const Radius.circular(4));
    final neck = Rect.fromLTRB(x - 5, y - 33, x + 5, y - 28);
    final lip = RRect.fromLTRBR(x - 7, y - 36, x + 7, y - 33, const Radius.circular(1.5));

    if (fill > 0) {
      canvas.save();
      canvas.clipRRect(body.deflate(1.5));
      canvas.drawRect(
        Rect.fromLTRB(x - 10, y - 1.5 - 25 * _full * fill, x + 10, y),
        Paint()
          ..color = Color.lerp(_oil, _insulin, sealed)!
              .withValues(alpha: 0.78 * strength),
      );
      canvas.restore();
    }

    final glass = Paint()..color = ink.withValues(alpha: 0.06 * strength);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = ink.withValues(alpha: 0.55 * strength);
    canvas.drawRRect(body, glass);
    canvas.drawRRect(body, edge);
    canvas.drawRect(neck, edge);
    canvas.drawRRect(lip, edge);

    if (sealed > 0) {
      // The label, then the cap.
      canvas.drawRect(
        Rect.fromLTRB(x - 8.5, y - 19, x + 8.5, y - 9),
        Paint()..color = ink.withValues(alpha: 0.22 * sealed * strength),
      );
      canvas.drawRRect(
        RRect.fromLTRBR(x - 8, y - 39 - 6 * (1 - sealed), x + 8,
            y - 33 - 6 * (1 - sealed), const Radius.circular(2)),
        Paint()..color = _flame.withValues(alpha: sealed * strength),
      );
    }
  }

  @override
  bool shouldRepaint(_LinePainter oldDelegate) =>
      oldDelegate.ink != ink ||
      oldDelegate.accent != accent ||
      oldDelegate.page != page;
}

/// Small text, centred on [at], used for the labels in the lens.
void _label(Canvas canvas, Offset at, String text, double size, Color color,
    {bool mono = false}) {
  final p = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: mono ? 'JetBrains Mono' : 'Exo 2',
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
        color: color,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  p.paint(canvas, at - Offset(p.width / 2, p.height / 2));
}

/// The magnifying glass over one branch, showing what makes the plant a
/// modified one: the branch's own DNA, and the gene cassette going into it.
///
/// The cassette is the real one from the patent behind this project, in the
/// order it is built: the phaseolin promoter, which switches the gene on in
/// the seed and nowhere else; oleosin, the oil-body protein the insulin rides
/// on; the trypsin-cleavable linker that later lets the insulin be cut free;
/// and the insulin itself.
class _LensPainter extends CustomPainter {
  _LensPainter(
    this.clock, {
    required this.accent,
    required this.page,
    required this.ink,
  }) : super(repaint: clock);

  final Animation<double> clock;
  final Color accent;
  final Color page;
  final Color ink;

  /// Gene insertions per lap of the clock. A whole number, so the loop has no
  /// seam: at 90 seconds a lap, one every fifteen.
  static const _cycles = 6;

  /// Turns of the helix per lap, also whole.
  static const _turns = 9;

  static const _parts = [
    ('PHAS', Color(0xFF6BA8FF)),
    ('OLEO', Color(0xFFFFC533)),
    ('LNK', Color(0xFFB59BFF)),
    ('INSULIN', Color(0xFF7EE787)),
  ];

  static double _smooth(double t) {
    final x = t.clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final at = _stand(size);
    final v = clock.value;
    final c = (v * _cycles) % 1.0;
    final r = at.narrow ? 46.0 : 74.0;
    final strength = at.narrow ? 0.7 : 1.0;

    // Held clear of the left edge, which the plant itself stands close to on
    // a narrow page.
    final home = Offset(
      math.max(r + 10, at.baseX + _lensAt.dx * at.h),
      size.height + 4 + _lensAt.dy * at.h,
    );
    // The drift: a slow, shallow wander, whole turns per lap.
    final centre = home +
        Offset(math.sin(2 * math.pi * v * 2) * 5,
            math.cos(2 * math.pi * v * 3) * 4);

    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: centre, radius: r)));
    canvas.translate(centre.dx, centre.dy);

    // The glass itself, lighter than the page behind it.
    canvas.drawCircle(
      Offset.zero,
      r,
      Paint()
        ..shader = RadialGradient(colors: [
          Color.lerp(page, accent, 0.10)!,
          Color.lerp(page, accent, 0.03)!,
        ]).createShader(Rect.fromCircle(center: Offset.zero, radius: r)),
    );

    _branch(canvas, r, strength);
    _helix(canvas, r, v, strength);
    _cassette(canvas, r, c, strength);

    // The curve of light across the glass.
    canvas.drawCircle(
      Offset(-r * 0.3, -r * 0.35),
      r * 0.62,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.05 * strength)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.35),
    );
    canvas.restore();

    _frame(canvas, centre, r, strength);
    _caption(canvas, centre, r, size, strength);
  }

  /// The magnified branch, running behind everything in the glass: far
  /// thicker than the real one, with the spines of its leaves showing.
  void _branch(Canvas canvas, double r, double strength) {
    final stem = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..color = accent.withValues(alpha: 0.22 * strength)
      ..strokeWidth = r * 0.34;
    canvas.drawPath(
      Path()
        ..moveTo(-r * 1.1, r * 0.62)
        ..quadraticBezierTo(0, r * 0.30, r * 1.1, r * 0.46),
      stem,
    );
    stem
      ..strokeWidth = 1.4
      ..color = accent.withValues(alpha: 0.40 * strength);
    for (var i = -1; i <= 1; i++) {
      final x = i * r * 0.52;
      canvas.drawLine(Offset(x, r * 0.40), Offset(x + r * 0.16, r * 0.18), stem);
    }
  }

  /// The double helix across the top half, turning slowly.
  void _helix(Canvas canvas, double r, double v, double strength) {
    final y = -r * 0.40;
    final from = -r * 0.80;
    final to = r * 0.80;
    final amp = r * 0.20;
    final phase = 2 * math.pi * v * _turns;
    double wave(double x, double side) =>
        y + math.sin((x - from) / (to - from) * 4 * math.pi + phase + side) * amp;

    // The rungs first, so the strands lie over them.
    final rung = Paint()..strokeWidth = 1.4;
    for (var i = 0; i <= 14; i++) {
      final x = from + (to - from) * i / 14;
      final a = wave(x, 0);
      final b = wave(x, math.pi);
      // Fainter where the strands cross, as they would be edge-on.
      rung.color = ink.withValues(
          alpha: 0.10 * strength + 0.26 * strength * ((a - b).abs() / (2 * amp)));
      canvas.drawLine(Offset(x, a), Offset(x, b), rung);
    }
    for (final side in const [0.0, math.pi]) {
      final path = Path();
      for (var i = 0; i <= 48; i++) {
        final x = from + (to - from) * i / 48;
        final p = Offset(x, wave(x, side));
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = (side == 0 ? accent : ink).withValues(alpha: 0.75 * strength),
      );
    }
    _label(canvas, Offset(0, -r * 0.82), 'DNA OF THE PLANT', r * 0.105,
        ink.withValues(alpha: 0.60 * strength),
        mono: true);
  }

  /// The gene cassette sliding into a gap in the strand below the helix.
  void _cassette(Canvas canvas, double r, double c, double strength) {
    final y = r * 0.05;
    final width = r * 1.44;
    final height = r * 0.26;
    // In from the left, then a moment settled, then gone again.
    final arriving = _smooth(c / 0.45);
    final leaving = _smooth((c - 0.88) / 0.12);
    final x = -r * 2.4 + (r * 2.4) * arriving + r * 2.4 * leaving;
    final landed = _smooth((c - 0.42) / 0.08) * (1 - leaving);

    // The strand it goes into, with a gap the cassette fills.
    final strand = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..color = ink.withValues(alpha: 0.45 * strength);
    for (final side in const [-1.0, 1.0]) {
      canvas.drawLine(Offset(side * r * 0.95, y), Offset(side * width / 2, y),
          strand);
    }

    if (landed > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
              center: Offset(0, y), width: width + 8, height: height + 8),
          const Radius.circular(6),
        ),
        Paint()
          ..color = accent.withValues(alpha: 0.35 * landed * strength)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
      );
    }

    canvas.save();
    canvas.translate(x, 0);
    var left = -width / 2;
    for (final (name, color) in _parts) {
      // INSULIN is the point of the whole thing, so it gets the room.
      final w = width * (name == 'INSULIN' ? 0.34 : 0.22);
      final box = RRect.fromRectAndRadius(
        Rect.fromLTWH(left, y - height / 2, w - 2, height),
        const Radius.circular(3),
      );
      canvas.drawRRect(box, Paint()..color = color.withValues(alpha: 0.85 * strength));
      _label(canvas, Offset(left + (w - 2) / 2, y), name, r * 0.10,
          const Color(0xFF0A0A12).withValues(alpha: 0.92 * strength),
          mono: true);
      left += w;
    }
    canvas.restore();
  }

  /// The rim and the handle.
  void _frame(Canvas canvas, Offset centre, double r, double strength) {
    final handle = Offset.fromDirection(0.85, r);
    canvas.drawLine(
      centre + handle,
      centre + handle * 1.55,
      Paint()
        ..strokeWidth = r * 0.17
        ..strokeCap = StrokeCap.round
        ..color = ink.withValues(alpha: 0.55 * strength),
    );
    canvas.drawCircle(
      centre,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.075
        ..color = ink.withValues(alpha: 0.65 * strength),
    );
    canvas.drawCircle(
      centre,
      r - r * 0.04,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = accent.withValues(alpha: 0.50 * strength),
    );
  }

  /// The line under the glass saying what the cassette is.
  void _caption(
      Canvas canvas, Offset centre, double r, Size size, double strength) {
    if (size.width < 420) return;
    final line = TextPainter(
      text: TextSpan(
        text: 'seed-only promoter + oil-body anchor + insulin',
        style: TextStyle(
          fontFamily: 'Exo 2',
          fontSize: r * 0.135,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.2,
          color: ink.withValues(alpha: 0.50 * strength),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    // Centred under the glass, but never off the edge of the page.
    final x = (centre.dx - line.width / 2)
        .clamp(10.0, math.max(10.0, size.width - line.width - 10))
        .toDouble();
    line.paint(canvas, Offset(x, centre.dy + r + 8));
  }

  @override
  bool shouldRepaint(_LensPainter oldDelegate) =>
      oldDelegate.accent != accent ||
      oldDelegate.page != page ||
      oldDelegate.ink != ink;
}
