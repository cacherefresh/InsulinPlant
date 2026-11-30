import 'package:flutter/services.dart';

/// One block of Rob's exact words, loaded from [robsWordsAsset].
class RobsWordsEntry {
  const RobsWordsEntry({
    required this.id,
    required this.group,
    required this.pageLocation,
    required this.text,
    this.source,
  });

  final String id;
  final String group;
  final String pageLocation;
  final String text;
  /// Optional attribution, such as when the words were dictated.
  final String? source;

  /// True when this box is deliberately left unfilled.
  bool get isPlaceholder =>
      text == placeholderRobsExactWords ||
      text == '$placeholderRobsExactWords\n';
}

/// Exact text used for every vacant box. Do not invent wording to fill one.
const placeholderRobsExactWords = "Placeholder Rob's exact Words here";

const robsWordsAsset = 'content/robs_words.yaml';

final _cachedLoads = <AssetBundle, Future<List<RobsWordsEntry>>>{};

/// Loads and parses [robsWordsAsset]. Futures are cached per [AssetBundle]
/// so a load started against a disposed test binding is not reused.
Future<List<RobsWordsEntry>> loadRobsWords([AssetBundle? bundle]) {
  final b = bundle ?? rootBundle;
  return _cachedLoads[b] ??= b.loadString(robsWordsAsset).then(parseRobsWordsYaml);
}

/// Clears the per-bundle cache. For tests only.
void resetRobsWordsCache() {
  _cachedLoads.clear();
}

/// Minimal parser for the flat schema used by [robsWordsAsset]:
/// a list of maps with `id`, `group`, `page_location`, and a `|` block
/// for `text`. An optional `source` line is allowed. Comments and blank
/// lines outside a block are ignored.
List<RobsWordsEntry> parseRobsWordsYaml(String source) {
  final lines = source.split('\n');
  final entries = <RobsWordsEntry>[];
  final current = <String, String>{};

  void flush() {
    if (current.isEmpty) return;
    final id = current['id'];
    final group = current['group'];
    final pageLocation = current['page_location'];
    final text = current['text'];
    if (id == null ||
        group == null ||
        pageLocation == null ||
        text == null ||
        id.isEmpty ||
        group.isEmpty ||
        pageLocation.isEmpty) {
      throw FormatException(
        'Each Rob\'s exact words entry needs id, group, page_location, and text.',
      );
    }
    final source = current['source'];
    entries.add(RobsWordsEntry(
      id: id,
      group: group,
      pageLocation: pageLocation,
      text: text,
      source: (source == null || source.isEmpty) ? null : source,
    ));
    current.clear();
  }

  var i = 0;
  while (i < lines.length) {
    final line = lines[i];
    final stripped = line.trim();
    if (stripped.isEmpty || stripped.startsWith('#')) {
      i += 1;
      continue;
    }
    final noLead = line.trimLeft();
    if (noLead.startsWith('- ')) {
      flush();
      final rest = noLead.substring(2);
      final sep = rest.indexOf(':');
      if (sep < 0) {
        throw FormatException('Expected a key on list item: $line');
      }
      current[rest.substring(0, sep).trim()] = rest.substring(sep + 1).trim();
      i += 1;
      continue;
    }
    if (current.isNotEmpty &&
        line.startsWith('  ') &&
        !line.startsWith('    ')) {
      final rest = line.substring(2);
      final sep = rest.indexOf(':');
      if (sep < 0) {
        throw FormatException('Expected a key: $line');
      }
      final key = rest.substring(0, sep).trim();
      final val = rest.substring(sep + 1).trim();
      if (val == '|') {
        i += 1;
        final block = <String>[];
        while (i < lines.length) {
          final ln = lines[i];
          if (ln.startsWith('    ')) {
            block.add(ln.substring(4));
            i += 1;
          } else if (ln.trim().isEmpty) {
            var j = i + 1;
            while (j < lines.length && lines[j].trim().isEmpty) {
              j += 1;
            }
            if (j < lines.length && lines[j].startsWith('    ')) {
              block.add('');
              i += 1;
            } else {
              break;
            }
          } else {
            break;
          }
        }
        current[key] = '${block.join('\n')}\n';
      } else {
        current[key] = val;
        i += 1;
      }
      continue;
    }
    throw FormatException('Could not parse line ${i + 1}: $line');
  }
  flush();
  return entries;
}

RobsWordsEntry robsWordsById(List<RobsWordsEntry> entries, String id) {
  for (final entry in entries) {
    if (entry.id == id) return entry;
  }
  throw StateError('No Rob\'s exact words entry with id "$id".');
}
