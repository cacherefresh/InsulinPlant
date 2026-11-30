import 'package:flutter_test/flutter_test.dart';
import 'package:insulin_plant/data/robs_words.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('robs_words.yaml entries have required fields and a placeholder', () async {
    resetRobsWordsCache();
    final entries = await loadRobsWords();
    expect(entries, isNotEmpty);
    final ids = <String>{};
    var placeholders = 0;
    for (final entry in entries) {
      expect(entry.id, isNotEmpty);
      expect(entry.group, isNotEmpty);
      expect(entry.pageLocation, isNotEmpty);
      expect(entry.text, isNotEmpty);
      expect(ids.add(entry.id), isTrue, reason: 'duplicate id ${entry.id}');
      if (entry.isPlaceholder) placeholders += 1;
    }
    expect(placeholders, greaterThanOrEqualTo(1));
  });

  test('verbatim blocks keep typographic detail, including trailing spaces', () async {
    resetRobsWordsCache();
    final entries = await loadRobsWords();
    final immune = robsWordsById(entries, 'immunosuppression');
    expect(immune.text.contains('tradeing diabetes for aids \n'), isTrue);
    expect(robsWordsById(entries, 'mission').text.startsWith('The mission statement is:'), isTrue);
    expect(
      robsWordsById(entries, 'founder_letter_raw').text.startsWith('Subject: InsulinPlant'),
      isTrue,
    );
  });
}
