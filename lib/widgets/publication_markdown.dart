import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Renders the small Markdown subset used by docs/publications/: headings,
/// paragraphs, bullet and numbered lists, block quotes, pipe tables, and
/// inline bold, italic, code, and links.
class PublicationMarkdown extends StatelessWidget {
  const PublicationMarkdown(this.markdown, {super.key});
  final String markdown;

  @override
  Widget build(BuildContext context) {
    final blocks = _parse(markdown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [for (final b in blocks) _block(context, b)],
    );
  }

  Widget _block(BuildContext context, _Block b) {
    final t = Theme.of(context).textTheme;
    final c = Theme.of(context).colorScheme;
    switch (b.kind) {
      case _Kind.h1:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Semantics(
            header: true,
            child: _rich(context, b.text, t.headlineSmall!.copyWith(fontWeight: FontWeight.w600)),
          ),
        );
      case _Kind.h2:
        return Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 6),
          child: Semantics(
            header: true,
            child: _rich(context, b.text,
                t.titleMedium!.copyWith(color: c.primary, fontWeight: FontWeight.w600)),
          ),
        );
      case _Kind.quote:
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: c.tertiaryContainer.withValues(alpha: 0.45),
            border: Border(left: BorderSide(color: c.tertiary, width: 5)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Semantics(
            label: 'Regulatory honesty disclaimer',
            child: _rich(context, b.text, t.bodyMedium!),
          ),
        );
      case _Kind.bullet:
      case _Kind.number:
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, item) in b.items.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 26,
                        child: Text(b.kind == _Kind.number ? '${i + 1}.' : '\u2022',
                            style: t.bodyMedium),
                      ),
                      Expanded(child: _rich(context, item, t.bodyMedium!)),
                    ],
                  ),
                ),
            ],
          ),
        );
      case _Kind.table:
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Table(
              defaultColumnWidth: const IntrinsicColumnWidth(),
              border: TableBorder.all(color: c.outlineVariant),
              children: [
                for (final (r, row) in b.rows.indexed)
                  TableRow(
                    decoration: r == 0 ? BoxDecoration(color: c.surfaceContainerHighest) : null,
                    children: [
                      for (final cell in row)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 260),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: _rich(context, cell,
                                r == 0 ? t.bodyMedium!.copyWith(fontWeight: FontWeight.w600) : t.bodyMedium!),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        );
      case _Kind.paragraph:
        final meta = b.text.startsWith('**Author:**') ||
            b.text.startsWith('**Date:**') ||
            b.text.startsWith('**Document status:**') ||
            b.text.startsWith('**Suggested citation:**');
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _rich(context, b.text,
              meta ? t.bodySmall!.copyWith(color: c.onSurfaceVariant) : t.bodyMedium!),
        );
    }
  }
}

enum _Kind { h1, h2, paragraph, quote, bullet, number, table }

class _Block {
  _Block(this.kind, {this.text = '', this.items = const [], this.rows = const []});
  final _Kind kind;
  final String text;
  final List<String> items;
  final List<List<String>> rows;
}

final _numbered = RegExp(r'^\d+\.\s+(.*)$');

List<_Block> _parse(String md) {
  final lines = md.split('\n');
  final out = <_Block>[];
  var i = 0;
  while (i < lines.length) {
    final s = lines[i].trim();
    if (s.isEmpty) {
      i++;
      continue;
    }
    if (s.startsWith('# ')) {
      out.add(_Block(_Kind.h1, text: s.substring(2)));
      i++;
    } else if (s.startsWith('## ')) {
      out.add(_Block(_Kind.h2, text: s.substring(3)));
      i++;
    } else if (s.startsWith('> ')) {
      final buf = <String>[];
      while (i < lines.length && lines[i].startsWith('> ')) {
        buf.add(lines[i].substring(2).trim());
        i++;
      }
      out.add(_Block(_Kind.quote, text: buf.join(' ')));
    } else if (s.startsWith('|')) {
      final rows = <List<String>>[];
      while (i < lines.length && lines[i].trim().startsWith('|')) {
        final raw = lines[i].trim();
        final cells = raw.substring(1, raw.endsWith('|') ? raw.length - 1 : raw.length)
            .split('|')
            .map((c) => c.trim())
            .toList();
        final separator = cells.every((c) => RegExp(r'^:?-+:?$').hasMatch(c));
        if (!separator) rows.add(cells);
        i++;
      }
      out.add(_Block(_Kind.table, rows: rows));
    } else if (s.startsWith('- ') || _numbered.hasMatch(s)) {
      final ordered = !s.startsWith('- ');
      final items = <String>[];
      while (i < lines.length) {
        final s2 = lines[i].trim();
        if (!ordered && s2.startsWith('- ')) {
          items.add(s2.substring(2));
        } else if (ordered && _numbered.hasMatch(s2)) {
          items.add(_numbered.firstMatch(s2)![1]!);
        } else {
          break;
        }
        i++;
      }
      out.add(_Block(ordered ? _Kind.number : _Kind.bullet, items: items));
    } else {
      final buf = <String>[s];
      i++;
      while (i < lines.length) {
        final s2 = lines[i].trim();
        if (s2.isEmpty ||
            s2.startsWith('#') ||
            s2.startsWith('> ') ||
            s2.startsWith('|') ||
            s2.startsWith('- ') ||
            _numbered.hasMatch(s2)) {
          break;
        }
        buf.add(s2);
        i++;
      }
      out.add(_Block(_Kind.paragraph, text: buf.join(' ')));
    }
  }
  return out;
}

final _inline = RegExp(
  r'\*\*(.+?)\*\*|\*(.+?)\*|`([^`]+)`|\[(.+?)\]\(([^)\s]+)\)',
);

Widget _rich(BuildContext context, String text, TextStyle style) {
  final c = Theme.of(context).colorScheme;
  final spans = <InlineSpan>[];
  var last = 0;
  for (final m in _inline.allMatches(text)) {
    if (m.start > last) spans.add(TextSpan(text: text.substring(last, m.start)));
    if (m[1] != null) {
      spans.add(TextSpan(text: m[1], style: const TextStyle(fontWeight: FontWeight.w700)));
    } else if (m[2] != null) {
      spans.add(TextSpan(text: m[2], style: const TextStyle(fontStyle: FontStyle.italic)));
    } else if (m[3] != null) {
      spans.add(TextSpan(text: m[3], style: const TextStyle(fontFamily: 'monospace')));
    } else {
      final url = m[5]!;
      spans.add(WidgetSpan(
        alignment: PlaceholderAlignment.baseline,
        baseline: TextBaseline.alphabetic,
        child: InkWell(
          onTap: () => launchUrl(Uri.base.resolve(url), webOnlyWindowName: '_blank'),
          child: Text(
            m[4]!,
            style: style.copyWith(
              color: c.primary,
              decoration: TextDecoration.underline,
              decorationColor: c.primary,
            ),
          ),
        ),
      ));
    }
    last = m.end;
  }
  if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
  return Text.rich(TextSpan(style: style, children: spans));
}
