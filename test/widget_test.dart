import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:insulin_plant/data/capacity.dart';
import 'package:insulin_plant/data/publications.dart';
import 'package:insulin_plant/data/slides.dart';
import 'package:insulin_plant/widgets/publications_footer.dart';
import 'package:insulin_plant/main.dart';

void main() {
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

    await tester.pumpWidget(const InsulinPlantApp());
    // The Pitch tab loads its slides from assets; give that real time to finish
    // so its spinner doesn't keep pumpAndSettle from settling.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump();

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

  test('publication markdown assets load with title and honesty box', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(publications, hasLength(3));
    for (final p in publications) {
      final md = await p.load();
      expect(md, startsWith('# '), reason: p.asset);
      expect(md, contains('No FDA-approved plant-made insulin exists'), reason: p.asset);
      expect(md, isNot(contains('\u2014')), reason: '${p.asset} has an em-dash');
    }
    expect(publications.last.footerLabel, 'Protocol');
  });

  for (final size in [const Size(360, 800), const Size(1280, 900)]) {
    testWidgets('publications footer shows three entries at ${size.width.toInt()}px',
        (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const InsulinPlantApp());
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 500)));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      final footer = find.byType(PublicationsFooter);
      expect(footer, findsOneWidget);
      for (final label in ['Expression', 'Downstream', 'Protocol']) {
        expect(find.descendant(of: footer, matching: find.text(label)), findsOneWidget,
            reason: label);
      }
      expect(find.descendant(of: footer, matching: find.byIcon(Icons.description_outlined)),
          findsOneWidget);
      expect(find.descendant(of: footer, matching: find.byIcon(Icons.article_outlined)),
          findsOneWidget);
      expect(find.descendant(of: footer, matching: find.byIcon(Icons.menu_book_outlined)),
          findsOneWidget);
      // The footer sits above the tab bar.
      expect(tester.getBottomLeft(footer).dy,
          lessThanOrEqualTo(tester.getTopLeft(find.byType(NavigationBar)).dy));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('publications open in the app from the footer at phone width',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Fixed pumps instead of pumpAndSettle: the pitch tab keeps a loading
    // indicator alive until its assets arrive, which can stop settling.
    Future<void> settle() async {
      for (var k = 0; k < 6; k++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 200)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    await tester.pumpWidget(const InsulinPlantApp());
    await settle();

    for (final p in publications) {
      await tester.tap(find.descendant(
          of: find.byType(PublicationsFooter), matching: find.text(p.footerLabel)));
      await settle();
      expect(find.byTooltip('Open standalone page'), findsOneWidget, reason: p.asset);
      expect(find.textContaining('No FDA-approved plant-made insulin exists'),
          findsWidgets,
          reason: p.asset);
      await tester.fling(find.byType(Scrollable).hitTestable().first,
          const Offset(0, -40000), 8000);
      await settle();
      expect(tester.takeException(), isNull, reason: p.asset);
      await tester.pageBack();
      await settle();
    }

    await tester.tap(find.byTooltip('Publications'));
    await settle();
    expect(find.text('Technical reviews and protocol outline'), findsOneWidget);
    final list = find.byType(Scrollable).hitTestable().first;
    for (var k = 0; k < 4; k++) {
      await tester.drag(list, const Offset(0, -300));
      await settle();
      expect(tester.takeException(), isNull);
    }
    // Every card is reached by scrolling; count each title once across the scroll.
    final seen = <String>{};
    for (final p in publications) {
      if (find.text(p.shortTitle).evaluate().isNotEmpty) seen.add(p.shortTitle);
    }
    for (var k = 0; k < 4; k++) {
      await tester.drag(list, const Offset(0, 300));
      await settle();
      for (final p in publications) {
        if (find.text(p.shortTitle).evaluate().isNotEmpty) seen.add(p.shortTitle);
      }
    }
    expect(seen, hasLength(3));
    expect(find.text('Standalone page'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
