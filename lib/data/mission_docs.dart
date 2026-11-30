import 'package:flutter/services.dart';

/// Loads the public mission and founder-letter markdown from assets.
/// Paths match the files in docs/, registered in pubspec.yaml.
Future<String> loadMissionMarkdown([AssetBundle? bundle]) {
  return (bundle ?? rootBundle).loadString('docs/MISSION.md');
}

Future<String> loadFounderLetterMarkdown([AssetBundle? bundle]) {
  return (bundle ?? rootBundle).loadString('docs/FOUNDER_LETTER.md');
}

Future<String> loadMissionAltMarkdown([AssetBundle? bundle]) {
  return (bundle ?? rootBundle).loadString('docs/MISSION_ALT_DRAFT.md');
}

Future<String> loadFounderLetterAltMarkdown([AssetBundle? bundle]) {
  return (bundle ?? rootBundle).loadString('docs/FOUNDER_LETTER_ALT_DRAFT.md');
}
