import 'package:flutter/material.dart';

/// A surface that looks like a lit piece of glass: a top-to-bottom gradient,
/// a bright rim, a gloss across the top half, a faint sheen of other colours,
/// a glow underneath and a hard edge below it so it reads as raised.
///
/// [solid] is the loud version, filled with [color]. Otherwise it is clear
/// glass tinted with [color]. [hot] is hovered or focused, [down] is pressed,
/// and [enabled] false drains the colour out.
class Crystal extends StatelessWidget {
  const Crystal({
    super.key,
    required this.color,
    required this.child,
    this.solid = false,
    this.hot = false,
    this.down = false,
    this.enabled = true,
    this.radius = 14,
  });

  final Color color;
  final Widget? child;
  final bool solid;
  final bool hot;
  final bool down;
  final bool enabled;
  final double radius;

  static Color _mix(Color a, Color b, double t) => Color.lerp(a, b, t)!;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final dark = Theme.of(context).brightness == Brightness.dark;
    // Fainter on a pale page, where the two tints would muddy clear glass.
    final sheen = dark ? 0.25 : 0.10;
    final tone = enabled ? color : const Color(0xFF6A6A80);
    final glow = !enabled ? 0.0 : (hot ? 0.55 : (solid ? 0.30 : 0.12));

    final fill = solid
        ? [
            _mix(tone, Colors.white, 0.50),
            tone,
            _mix(tone, Colors.black, 0.38),
          ]
        : [
            Colors.white.withValues(alpha: enabled ? 0.16 : 0.06),
            tone.withValues(alpha: 0.05),
            tone.withValues(alpha: enabled ? 0.20 : 0.06),
          ];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: r,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const [0, 0.48, 1],
          colors: fill,
        ),
        border: Border.all(
          color: solid
              ? Colors.white.withValues(alpha: enabled ? 0.60 : 0.15)
              : tone.withValues(alpha: hot ? 0.90 : 0.50),
        ),
        boxShadow: [
          if (glow > 0)
            BoxShadow(
              color: tone.withValues(alpha: glow),
              blurRadius: hot ? 26 : 14,
              offset: Offset(0, down ? 1 : 4),
            ),
          // The hard lower edge that makes it look raised off the page.
          BoxShadow(
            color: Colors.black.withValues(alpha: dark ? 0.55 : 0.22),
            blurRadius: 1,
            offset: Offset(0, down ? 0.5 : 2.5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Sheen: the shift of colour across a liquid crystal.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(-1, -0.6),
                    end: const Alignment(1, 0.6),
                    colors: [
                      const Color(0xFF66E0FF)
                          .withValues(alpha: enabled ? sheen : 0),
                      Colors.transparent,
                      const Color(0xFFB388FF)
                          .withValues(alpha: enabled ? sheen : 0),
                    ],
                  ),
                ),
              ),
            ),
            // Gloss: light caught on the upper half.
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: Alignment.topCenter,
                heightFactor: 0.5,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.white.withValues(
                            alpha: down ? 0.10 : (solid ? 0.45 : 0.20)),
                        Colors.white.withValues(alpha: solid ? 0.06 : 0.0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            ?child,
          ],
        ),
      ),
    );
  }
}
