import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/robs_words.dart';
import '../data/sources.dart';

/// Scrollable page body, centered and capped at a readable width.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      children: [
        for (final c in children)
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(width: double.infinity, child: c),
              ),
            ),
          ),
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(text,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(color: Theme.of(context).colorScheme.primary)),
    );
  }
}

/// The big opening statement at the top of a tab.
class Lead extends StatelessWidget {
  const Lead({super.key, required this.headline, this.body});
  final String headline;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(headline, style: t.headlineSmall?.copyWith(fontWeight: FontWeight.w600)),
        if (body != null) ...[
          const SizedBox(height: 8),
          Text(body!, style: t.bodyLarge),
        ],
      ],
    );
  }
}

class SourceLink extends StatelessWidget {
  const SourceLink(this.source, {super.key});
  final Source source;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.open_in_new, size: 16),
      label: Text(source.label),
      labelStyle: Theme.of(context).textTheme.labelSmall,
      visualDensity: VisualDensity.compact,
      onPressed: () => launchUrl(Uri.parse(source.url), webOnlyWindowName: '_blank'),
    );
  }
}

/// Marks a number that is an estimate or a company's own claim, not a
/// measured fact.
class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.warning = true});
  const Tag.estimate({super.key})
      : text = 'Estimate',
        warning = true;
  const Tag.claim({super.key})
      : text = 'Company claim',
        warning = false;

  final String text;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final bg = warning ? c.tertiaryContainer : c.secondaryContainer;
    final fg = warning ? c.onTertiaryContainer : c.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
      child: Text(text, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg)),
    );
  }
}

/// The workhorse card: optional big value, title, body, badges, sources.
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    this.icon,
    this.value,
    required this.title,
    this.body,
    this.bullets = const [],
    this.badges = const [],
    this.sources = const [],
    this.highlight = false,
    this.child,
  });

  final IconData? icon;
  final String? value;
  final String title;
  final String? body;
  final List<String> bullets;
  final List<Widget> badges;
  final List<Source> sources;
  final bool highlight;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Card(
      color: highlight ? c.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (value != null)
              Text(value!,
                  style: t.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: highlight ? c.onPrimaryContainer : c.primary)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: c.primary),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(title,
                      style: t.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            if (body != null) ...[
              const SizedBox(height: 6),
              Text(body!, style: t.bodyMedium),
            ],
            for (final b in bullets)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('•  '),
                    Expanded(child: Text(b, style: t.bodyMedium)),
                  ],
                ),
              ),
            if (child != null) ...[const SizedBox(height: 10), child!],
            if (badges.isNotEmpty || sources.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [...badges, for (final s in sources) SourceLink(s)],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Two-column fact table inside a card.
class FactTable extends StatelessWidget {
  const FactTable(this.rows, {super.key});
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final (k, v) in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 110,
                  child: Text(k,
                      style: t.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ),
                Expanded(child: Text(v, style: t.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Vertical timeline of dated events.
class Timeline extends StatelessWidget {
  const Timeline(this.events, {super.key});
  final List<(String, String, Source?)> events;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    return Column(
      children: [
        for (final (date, text, source) in events)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  width: 72,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(date,
                        style: t.labelMedium?.copyWith(
                            color: c.primary, fontWeight: FontWeight.w600)),
                  ),
                ),
                Container(width: 2, color: c.outlineVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(text, style: t.bodyMedium),
                        if (source != null) ...[
                          const SizedBox(height: 4),
                          SourceLink(source),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// A red box for Rob's exact words, loaded from content/robs_words.yaml
/// by [entryId]. Agents do not invent text for a vacant box.
class RobPlaceholder extends StatefulWidget {
  const RobPlaceholder({super.key, required this.entryId});
  final String entryId;

  @override
  State<RobPlaceholder> createState() => _RobPlaceholderState();
}

class _RobPlaceholderState extends State<RobPlaceholder> {
  Future<List<RobsWordsEntry>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Capture the future once. Creating a new Future in build() would reset
    // FutureBuilder and can miss a load that already finished.
    _future ??= loadRobsWords(DefaultAssetBundle.of(context));
  }

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final labelStyle = Theme.of(context)
        .textTheme
        .labelLarge
        ?.copyWith(color: c.error, fontWeight: FontWeight.w700);
    final bodyStyle = Theme.of(context).textTheme.bodyMedium;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.errorContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: c.error, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Rob's exact words", style: labelStyle),
          const SizedBox(height: 6),
          FutureBuilder<List<RobsWordsEntry>>(
            future: _future,
            builder: (context, snap) {
              if (snap.hasError) {
                return Text(
                  "Could not load Rob's exact words.",
                  style: bodyStyle,
                );
              }
              if (!snap.hasData) {
                // A static gap only. An animated spinner would stop
                // pumpAndSettle from ever finishing in widget tests.
                return const SizedBox(height: 24);
              }
              final entry = robsWordsById(snap.data!, widget.entryId);
              return Text(entry.text, style: bodyStyle);
            },
          ),
        ],
      ),
    );
  }
}


/// Text with `**bold**` and `*italic*` spans. Used by the Pitch tab and the
/// Mission pane.
class RichLine extends StatelessWidget {
  const RichLine(this.text, {super.key, this.style});
  final String text;
  final TextStyle? style;

  static List<InlineSpan> _italicSpans(String text, TextStyle? style) {
    final parts = text.split('*');
    if (parts.length == 1 || parts.length.isEven) {
      return [TextSpan(text: text, style: style)];
    }
    return [
      for (final (i, part) in parts.indexed)
        TextSpan(
          text: part,
          style: i.isOdd
              ? (style ?? const TextStyle()).merge(
                  const TextStyle(fontStyle: FontStyle.italic),
                )
              : style,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final parts = text.split('**');
    return Text.rich(TextSpan(style: style, children: [
      for (final (i, part) in parts.indexed)
        ..._italicSpans(
          part,
          i.isOdd
              ? (style ?? const TextStyle())
                  .merge(const TextStyle(fontWeight: FontWeight.w700))
              : style,
        ),
    ]));
  }
}
