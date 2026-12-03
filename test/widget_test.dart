import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:insulin_plant/data/capacity.dart';
import 'package:insulin_plant/data/slides.dart';
import 'package:insulin_plant/data/robs_words.dart';
import 'package:insulin_plant/main.dart';
import 'package:insulin_plant/widgets/mission_statement_dialog.dart';

/// Pump the app and let real asset I/O finish. The test clock is fake, so
/// [rootBundle] / [DefaultAssetBundle] loads will not complete without
/// [WidgetTester.runAsync].
Future<void> pumpInsulinPlantApp(WidgetTester tester) async {
  await tester.pumpWidget(const InsulinPlantApp());
  await tester.runAsync(() async {
    await loadRobsWords();
    await Future<void>.delayed(const Duration(milliseconds: 500));
  });
  await tester.pump();
}

void main() {
  setUp(() {
    // Drop any Future cached against a previous test's asset bundle.
    resetRobsWordsCache();
  });

  test('capacity math matches the notes', () {
    expect(Capacity.acres(2070000), closeTo(1656, 1));
    expect(Capacity.acres(9500000), closeTo(7600, 1));
    expect(Capacity.acres(1) * Capacity.sqFtPerAcre, closeTo(34.8, 0.1));
    expect(commas(1234567), '1,234,567');
  });

  test('all 10 slides parse with a title and headline', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final slides = await loadSlides();
    expect(slides, hasLength(10));
    for (final s in slides) {
      expect(s.title, isNotEmpty);
      expect(s.headline, isNotNull, reason: s.title);
    }
    expect(slides.last.robPlaceholder, isNotNull);
  });

  testWidgets('every tab and About render at phone width without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpInsulinPlantApp(tester);

    for (final label in ['Home', 'Pitch', 'Patent', 'Farm', 'Sites', 'Emerging']) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      // Scroll to the bottom so every card gets laid out.
      final list = find.byType(Scrollable).hitTestable().first;
      await tester.fling(list, const Offset(0, -20000), 5000);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: label);
      if (label == 'Pitch') {
        for (var i = 2; i <= 10; i++) {
          await tester.tap(find.byTooltip('Next slide'));
          await tester.pumpAndSettle();
          expect(find.text('SLIDE $i OF 10'), findsOneWidget);
          await tester.fling(
              find.byType(Scrollable).hitTestable().first, const Offset(0, -20000), 5000);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: 'slide $i');
        }
      }
    }

    await tester.tap(find.byTooltip('About me'));
    await tester.pumpAndSettle();
    expect(find.text('Rob Coffman'), findsOneWidget);
    await tester.fling(find.byType(Scrollable).last, const Offset(0, -20000), 5000);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Mission Statement button opens and closes the dialog at 360px',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpInsulinPlantApp(tester);

    expect(find.byTooltip('Mission Statement'), findsOneWidget);

    await tester.tap(find.byTooltip('Mission Statement'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump();

    final dialog = find.byType(MissionStatementDialog);
    expect(dialog, findsOneWidget);
    expect(find.descendant(of: dialog, matching: find.text("ROB'S DRAFT")), findsOneWidget);
    expect(
      find.descendant(
        of: dialog,
        matching: find.textContaining('Eliminate fear of lack of insulin'),
      ),
      findsAtLeastNWidgets(1),
    );

    // The exact-words box sits under Rob's draft and can be below the fold
    // at 360px, so scroll it on-screen before asserting (offstage finds skip it).
    await tester.scrollUntilVisible(
      find.descendant(of: dialog, matching: find.text("Rob's exact words")).first,
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(
      find.descendant(of: dialog, matching: find.text("Rob's exact words")),
      findsAtLeastNWidgets(1),
    );
    expect(
      find.descendant(
        of: dialog,
        matching: find.textContaining('The mission statement is:'),
      ),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.descendant(
        of: dialog,
        matching: find.textContaining('precedent for all companies'),
      ),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    expect(
      find.descendant(
        of: dialog,
        matching: find.textContaining('precedent for all companies'),
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Alternative draft (Lead Scientist)'),
      400,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Alternative draft (Lead Scientist)'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.tap(find.widgetWithText(TextButton, 'Close'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Eliminate fear of lack of insulin'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
