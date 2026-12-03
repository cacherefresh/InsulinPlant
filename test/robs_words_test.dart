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
      if (entry.source != null) {
        expect(entry.source, isNotEmpty);
      }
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
    final precedent = robsWordsById(entries, 'cure_patent_precedent');
    expect(
      precedent.text.trim(),
      'We aim to set a precedent for all companies that own the patents to cures, '
      'so that people with the disease that needs the cure to live control and own it.',
    );
    expect(precedent.source, 'dictated by voice Nov 30, 2026');
    expect(precedent.group, 'governance');
  });
}
