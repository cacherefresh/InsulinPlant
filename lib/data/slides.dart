import 'package:flutter/services.dart';

import 'sources.dart';

/// One of Rob's bullets, which may carry indented sub-bullets under it.
class RobBullet {
  RobBullet(this.text);
  final String text;
  final List<String> children = [];
}

/// A labelled block of a slide, introduced by `### `. Slide 10 uses one per
/// audience, so the two asks stay apart.
class SlideGroup {
  SlideGroup(this.title);
  final String title;
  final List<String> paragraphs = [];
  final List<String> bullets = [];
}

/// One pitch slide, parsed from pitch_deck/slide_NN_*.md. The format is
/// documented in pitch_deck/README.md.
class Slide {
  Slide({required this.title});

  final String title;
  String? headline;
  final List<String> paragraphs = [];
  final List<String> bullets = [];
  final List<String> notes = [];
  final List<String> tags = [];
  final List<Source> sources = [];
  final List<SlideGroup> groups = [];

  /// Set when Rob has still to write this slide's personal text: shown as a
  /// red "to write" box.
  String? robPlaceholder;

  /// Set when he has written it. The subtitle sits under the box's heading,
  /// then the paragraphs, then the bullets.
  String? robWords;
  final List<String> robWordsParagraphs = [];
  final List<RobBullet> robWordsBullets = [];
}

final _link = RegExp(r'^- \[(.+)\]\((https?://[^)]+)\)$');
const _robMarker = '🔴 [ROB — YOUR WORDS]';
const _robWordsMarker = "💬 [ROB'S OWN WORDS]";

Slide parseSlide(String markdown) {
  late Slide slide;
  var inSources = false;
  // Everything after the "Rob's own words" marker belongs to that box, until
  // a speaker note, a tag, sources, or the next heading ends it.
  var inRobWords = false;
  SlideGroup? group;
  for (final raw in markdown.split('\n')) {
    final line = raw.trim();
    // Two spaces or a tab in front of a bullet makes it a sub-bullet.
    final indented = raw.startsWith('  ') || raw.startsWith('\t');
    if (line.isEmpty) continue;
    if (line.startsWith('### ')) {
      group = SlideGroup(line.substring(4));
      slide.groups.add(group);
      inRobWords = false;
    } else if (line.startsWith('# ')) {
      slide = Slide(title: line.substring(2));
      inRobWords = false;
      group = null;
    } else if (line.startsWith('## ')) {
      slide.headline = line.substring(3);
      inRobWords = false;
      group = null;
    } else if (line == 'Sources:') {
      inSources = true;
      inRobWords = false;
      group = null;
    } else if (inSources && _link.hasMatch(line)) {
      final m = _link.firstMatch(line)!;
      slide.sources.add(Source(m[1]!, m[2]!));
    } else if (line == '!estimate') {
      slide.tags.add('Estimate');
      inRobWords = false;
      group = null;
    } else if (line == '!claim') {
      slide.tags.add('Company claim');
      inRobWords = false;
      group = null;
    } else if (line.startsWith('> ')) {
      slide.notes.add(line.substring(2));
      inRobWords = false;
      group = null;
    } else if (line.startsWith(_robWordsMarker)) {
      slide.robWords = line.substring(_robWordsMarker.length).trim();
      inRobWords = true;
      group = null;
    } else if (line.startsWith(_robMarker)) {
      slide.robPlaceholder = line.substring(_robMarker.length).trim();
    } else if (line.startsWith('- ')) {
      final text = line.substring(2);
      if (inRobWords) {
        if (indented && slide.robWordsBullets.isNotEmpty) {
          slide.robWordsBullets.last.children.add(text);
        } else {
          slide.robWordsBullets.add(RobBullet(text));
        }
      } else if (group != null) {
        group.bullets.add(text);
      } else {
        slide.bullets.add(text);
      }
    } else {
      if (inRobWords) {
        slide.robWordsParagraphs.add(line);
      } else if (group != null) {
        group.paragraphs.add(line);
      } else {
        slide.paragraphs.add(line);
      }
    }
  }
  return slide;
}

Future<List<Slide>> loadSlides([AssetBundle? bundle]) async {
  final b = bundle ?? rootBundle;
  final manifest = await AssetManifest.loadFromAssetBundle(b);
  final paths = manifest
      .listAssets()
      .where((p) => p.startsWith('pitch_deck/slide_') && p.endsWith('.md'))
      .toList()
    ..sort();
  return [for (final p in paths) parseSlide(await b.loadString(p))];
}
