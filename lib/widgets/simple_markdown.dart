import 'package:flutter/material.dart';

import 'common.dart';

/// Renders a small subset of markdown the same way the Pitch tab does:
/// `#` / `##` headings, bullet lists, paragraphs, and `**bold**` / `*italic*` via [RichLine].
class SimpleMarkdown extends StatelessWidget {
  const SimpleMarkdown(
    this.markdown, {
    super.key,
    required this.bodyStyle,
    required this.headingStyle,
    this.subheadingStyle,
  });

  final String markdown;
  final TextStyle bodyStyle;
  final TextStyle headingStyle;
  final TextStyle? subheadingStyle;

  @override
  Widget build(BuildContext context) {
    final widgets = <Widget>[];
    for (final raw in markdown.split('\n')) {
      final line = raw.trimRight();
      if (line.trim().isEmpty) {
        widgets.add(const SizedBox(height: 12));
        continue;
      }
      if (line.startsWith('# ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Semantics(
            header: true,
            child: Text(line.substring(2), style: headingStyle),
          ),
        ));
      } else if (line.startsWith('## ')) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Semantics(
            header: true,
            child: Text(line.substring(3), style: subheadingStyle ?? headingStyle),
          ),
        ));
      } else if (line.trimLeft().startsWith('- ')) {
        final bullet = line.trimLeft().substring(2);
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('•  ', style: bodyStyle),
              Expanded(child: RichLine(bullet, style: bodyStyle)),
            ],
          ),
        ));
      } else {
        widgets.add(Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: RichLine(line, style: bodyStyle),
        ));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: widgets,
    );
  }
}
