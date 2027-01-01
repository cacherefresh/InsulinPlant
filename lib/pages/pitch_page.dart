import 'package:flutter/material.dart';

import '../data/slides.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/safflower_backdrop.dart';


/// The deck as a page of its own, reached from the icon in the top bar rather
/// than from the tab row.
class PitchDeckPage extends StatelessWidget {
  const PitchDeckPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Pitch deck')),
        body: const SafflowerBackdrop(child: PitchPage()),
      );
}

/// Swipeable 10-slide deck. Content lives in pitch_deck/*.md.
class PitchPage extends StatefulWidget {
  const PitchPage({super.key});

  @override
  State<PitchPage> createState() => _PitchPageState();
}

class _PitchPageState extends State<PitchPage> {
  late final Future<List<Slide>> _slides = loadSlides();
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go(int page) => _controller.animateToPage(page,
      duration: const Duration(milliseconds: 250), curve: Curves.easeOut);

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Slide>>(
      future: _slides,
      builder: (context, snap) {
        if (snap.hasError) return Center(child: Text('Could not load slides: ${snap.error}'));
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final slides = snap.data!;
        return Column(children: [
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (p) => setState(() => _page = p),
              children: [
                for (final (i, s) in slides.indexed)
                  _SlideView(slide: s, number: i + 1, total: slides.length),
              ],
            ),
          ),
          _DeckControls(
            page: _page,
            total: slides.length,
            onPrev: _page > 0 ? () => _go(_page - 1) : null,
            onNext: _page < slides.length - 1 ? () => _go(_page + 1) : null,
          ),
        ]);
      },
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide, required this.number, required this.total});
  final Slide slide;
  final int number;
  final int total;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    return PageBody(children: [
      Text('SLIDE $number OF $total',
          style: t.labelMedium?.copyWith(
              color: c.primary, fontFamily: Tone.mono, letterSpacing: 1.2)),
      Text(slide.title, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w600)),
      if (slide.headline != null)
        Card(
          color: c.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(slide.headline!,
                style: t.headlineSmall?.copyWith(
                    color: c.onPrimaryContainer, fontWeight: FontWeight.w600)),
          ),
        ),
      if (slide.paragraphs.isNotEmpty || slide.bullets.isNotEmpty)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final p in slide.paragraphs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: RichLine(p, style: t.bodyLarge),
                  ),
                for (final b in slide.bullets)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('•  ', style: t.bodyLarge),
                      Expanded(child: RichLine(b, style: t.bodyLarge)),
                    ]),
                  ),
              ],
            ),
          ),
        ),
      for (final g in slide.groups) _SlideGroupCard(g),
      if (slide.robWords != null) _RobWords(slide),
      if (slide.robPlaceholder != null) RobPlaceholder(slide.robPlaceholder!),
      if (slide.tags.isNotEmpty || slide.sources.isNotEmpty)
        Wrap(spacing: 6, runSpacing: 6, children: [
          for (final tag in slide.tags) Tag(tag, warning: tag == 'Estimate'),
          for (final s in slide.sources) SourceLink(s),
        ]),
      if (slide.notes.isNotEmpty)
        Card(
          child: ExpansionTile(
            leading: const Icon(Icons.record_voice_over_outlined),
            title: const Text('Speaker notes'),
            shape: const Border(),
            childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [for (final n in slide.notes) RichLine(n, style: t.bodyMedium)],
          ),
        ),
    ]);
  }
}

class _DeckControls extends StatelessWidget {
  const _DeckControls({
    required this.page,
    required this.total,
    required this.onPrev,
    required this.onNext,
  });
  final int page;
  final int total;
  final VoidCallback? onPrev;
  final VoidCallback? onNext;

  /// Both sides reserve the same width, so hiding Previous on slide one does
  /// not shift the dots off centre.
  static const _buttonWidth = 76.0;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final atEnd = page == total - 1;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Center(
        // Held to the width of the text column, so the arrows sit beside the
        // slide rather than out at the edges of the window.
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: _buttonWidth,
                // Nothing to go back to on the first slide.
                child: page == 0
                    ? null
                    : IconTextButton(
                        icon: Icons.chevron_left,
                        label: 'Previous',
                        tooltip: 'Previous slide',
                        onPressed: onPrev,
                      ),
              ),
              const SizedBox(width: 12),
              for (var i = 0; i < total; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == page ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: i == page ? c.primary : c.outlineVariant,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              const SizedBox(width: 12),
              SizedBox(
                width: _buttonWidth,
                child: IconTextButton(
                  icon: Icons.chevron_right,
                  // The last slide says where you are instead of offering more.
                  label: atEnd ? 'End' : 'Next',
                  tooltip: atEnd ? 'End of the deck' : 'Next slide',
                  onPressed: onNext,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideGroupCard extends StatelessWidget {
  const _SlideGroupCard(this.group);
  final SlideGroup group;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(group.title,
                style: t.titleSmall
                    ?.copyWith(color: c.primary, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            for (final p in group.paragraphs)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: RichLine(p, style: t.bodyLarge),
              ),
            for (final b in group.bullets)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('•  ', style: t.bodyLarge),
                  Expanded(child: RichLine(b, style: t.bodyLarge)),
                ]),
              ),
          ],
        ),
      ),
    );
  }
}

/// Rob's own words on a slide: personal text he wrote himself, folded away so
/// the ask stays the point of the slide.
///
/// Orange marks a box he has filled in. Red, in [RobPlaceholder], marks one
/// still waiting on him. Both say the words are his and never an agent's.
class _RobWords extends StatelessWidget {
  const _RobWords(this.slide);
  final Slide slide;

  /// Fixed so it reads as orange in light and dark mode alike.
  static const accent = Color(0xFFF57C00);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: accent, width: 1.5),
      ),
      child: ExpansionTile(
        leading: const Icon(Icons.format_quote, color: accent),
        collapsedIconColor: accent,
        iconColor: accent,
        title: Text("Rob's Personal Words",
            style: t.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        subtitle: slide.robWords!.isEmpty ? null : Text(slide.robWords!),
        shape: const Border(),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final p in slide.robWordsParagraphs)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RichLine(p, style: t.bodyMedium),
            ),
          for (final b in slide.robWordsBullets) ...[
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('•  ', style: t.bodyMedium),
                Expanded(child: RichLine(b.text, style: t.bodyMedium)),
              ]),
            ),
            for (final child in b.children)
              Padding(
                padding: const EdgeInsets.only(left: 18, bottom: 10),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('–  ', style: t.bodyMedium),
                  Expanded(child: RichLine(child, style: t.bodyMedium)),
                ]),
              ),
          ],
        ],
      ),
    );
  }
}

/// Text with `**bold**` spans.
class RichLine extends StatelessWidget {
  const RichLine(this.text, {super.key, this.style});
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final parts = text.split('**');
    return Text.rich(TextSpan(style: style, children: [
      for (final (i, p) in parts.indexed)
        TextSpan(
            text: p,
            style: i.isOdd ? const TextStyle(fontWeight: FontWeight.w700) : null),
    ]));
  }
}
