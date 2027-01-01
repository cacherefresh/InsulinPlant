import 'package:flutter/material.dart';

import '../data/how_it_works.dart';
import '../pages/publications_page.dart';
import '../theme.dart';
import 'common.dart';

/// "In short": the route from plant to pharmacy, with our part in a glowing
/// green box and the fill-finish part in a purple one.
///
/// Sits beside the home page in the wide layout, and slides out from the left
/// in the narrow one.
class HowItWorksPanel extends StatelessWidget {
  const HowItWorksPanel({super.key, this.onNavigate});

  /// Called before opening the publications page, so the drawer can close
  /// first in the narrow layout.
  final VoidCallback? onNavigate;

  void _openPublications(BuildContext context) {
    onNavigate?.call();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PublicationsPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final palette = Palette.of(context);
    // The green of our side of the work, and the purple of the fill-finish
    // stage somebody else does.
    final ours = palette.accent;
    final theirs =
        palette.isDark ? const Color(0xFFA78BFA) : const Color(0xFF7E57C2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            icon: const Icon(Icons.arrow_forward, size: 18),
            label: const Text('See how it works and other scientific publications'),
            iconAlignment: IconAlignment.end,
            onPressed: () => _openPublications(context),
          ),
        ),
        const SizedBox(height: 16),
        Text('In short:', style: t.titleMedium),
        const SizedBox(height: 10),
        _StepBox(
          color: ours,
          glow: true,
          title: 'What we do',
          steps: ourSteps,
        ),
        const SizedBox(height: 12),
        _StepBox(
          color: theirs,
          glow: false,
          title: 'What a fill-finish partner does',
          note: partnerNote,
          steps: partnerSteps,
        ),
      ],
    );
  }
}

class _StepBox extends StatelessWidget {
  const _StepBox({
    required this.color,
    required this.glow,
    required this.title,
    required this.steps,
    this.note,
  });

  final Color color;
  final bool glow;
  final String title;
  final String? note;
  final List<ProcessStep> steps;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        // Mostly opaque, so the steps stay readable over the backdrop.
        color: Color.alphaBlend(
            color.withValues(alpha: 0.07), Tone.tint(Palette.of(context).panel, 0.90)),
        border: Border.all(color: color, width: 1.5),
        borderRadius: BorderRadius.circular(16),
        boxShadow: glow
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.35),
                  blurRadius: 18,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          if (note != null) ...[
            const SizedBox(height: 6),
            Text(note!, style: t.bodySmall),
            const SizedBox(height: 6),
            const Align(alignment: Alignment.centerLeft, child: Tag.estimate()),
          ],
          const SizedBox(height: 10),
          for (final s in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(s.icon, size: 20, color: color),
                  const SizedBox(width: 10),
                  Expanded(child: Text(s.text, style: t.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
