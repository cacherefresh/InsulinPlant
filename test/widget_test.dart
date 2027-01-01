import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:insulin_plant/data/capacity.dart';
import 'package:insulin_plant/data/contact.dart';
import 'package:insulin_plant/data/publications.dart';
import 'package:insulin_plant/data/slides.dart';
import 'package:insulin_plant/data/theme_mode.dart';
import 'package:insulin_plant/data/how_it_works.dart';
import 'package:insulin_plant/widgets/how_it_works_panel.dart';
import 'package:insulin_plant/widgets/safflower_backdrop.dart';
import 'package:insulin_plant/main.dart';
import 'package:insulin_plant/pages/contact_page.dart';
import 'package:insulin_plant/theme.dart';
import 'package:insulin_plant/widgets/crystal.dart';

void main() {
  // The falling petals never stop, which would keep pumpAndSettle waiting.
  setUp(() => SafflowerBackdrop.petalsFall = false);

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
    // Slide 10 carries Rob's own words, written by him, as a folded box.
    final ask = slides.last;
    expect(ask.robWords, 'Why me, why now. My words only.');
    expect(ask.robWordsParagraphs, isNotEmpty);
    expect(ask.robWordsBullets, hasLength(9));
    expect(ask.robPlaceholder, isNull, reason: 'no longer waiting on Rob');
    // Two asks, one per audience, each in its own labelled group.
    expect(ask.groups.map((g) => g.title),
        ['If you are Cost Plus', 'If you are anyone else']);
    expect(ask.groups[0].bullets, hasLength(3));
    expect(ask.groups[1].bullets, hasLength(3));
    expect(ask.groups[1].paragraphs.single, contains('virtual'));
    // The Cost Plus seed figure stays on the Cost Plus ask only.
    expect(ask.groups[0].bullets.join(), contains(r'$3–8M'));
    expect(ask.groups[1].bullets.join(), isNot(contains(r'$')));
    // Forward-looking claims about simulation are tagged.
    expect(ask.tags, contains('Estimate'));
    // His words stay in their own box, and out of both asks.
    expect(ask.bullets, isEmpty);
    expect(ask.notes.first, 'End on the ask. Then stop talking.');
    expect(ask.robWordsBullets.first.text,
        contains('Type 1 since I was 8 years old'));
    // The Lead Engineer bullet carries one sub-bullet per company.
    final lead = ask.robWordsBullets.last;
    expect(lead.text, contains('Lead Engineer'));
    expect(lead.children, hasLength(2));
    expect(lead.children[0], contains('Euler Hermes'));
    expect(lead.children[1], contains('Dedrone'));
  });

  testWidgets('every tab and About render at phone width without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const InsulinPlantApp());
    // Slides load from assets; give that real time to finish so a spinner
    // doesn't keep pumpAndSettle from settling.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump();

    for (final label in [
      'Home',
      'Patent',
      'Farm',
      'Sites',
      'Emerging',
      'Scientific Publications',
    ]) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      // Scroll to the bottom so every card gets laid out.
      final list = find.byType(Scrollable).hitTestable().first;
      await tester.fling(list, const Offset(0, -20000), 5000);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: label);
    }

    // The deck is reached from About me, not the tab row and not the shell.
    expect(find.byTooltip('Pitch deck'), findsNothing);
    expect(
        find.descendant(
            of: find.byType(NavigationBar), matching: find.text('Pitch')),
        findsNothing);

    await tester.tap(find.byTooltip('About me'));
    await tester.pumpAndSettle();
    expect(find.text('Rob Coffman'), findsOneWidget);
    expect(find.byTooltip('Pitch deck'), findsOneWidget);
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

  Future<void> settleWith(WidgetTester tester) async {
    // Fixed pumps instead of pumpAndSettle: the pitch tab keeps a loading
    // indicator alive until its assets arrive, which can stop settling.
    for (var k = 0; k < 6; k++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 200)));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  for (final size in [const Size(360, 800), const Size(1280, 900)]) {
    testWidgets('the Publications tab opens the publications page at '
        '${size.width.toInt()}px', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const InsulinPlantApp());
      await settleWith(tester);

      // Publications is the last destination in the one tab bar, not a second
      // row of its own.
      final bar = find.byType(NavigationBar);
      expect(bar, findsOneWidget);
      expect(find.descendant(of: bar, matching: find.text('Scientific Publications')),
          findsOneWidget);
      expect(find.descendant(of: bar, matching: find.text('All')), findsNothing);

      await tester.tap(find.descendant(of: bar, matching: find.text('Scientific Publications')));
      await settleWith(tester);
      expect(find.text('Technical reviews and protocol outline'), findsOneWidget);
      // Embedded as a tab: the shell's app bar, not a second one.
      expect(find.byType(AppBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('every publication opens in the app from the Publications tab',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const InsulinPlantApp());
    await settleWith(tester);

    for (final p in publications) {
      await tester.tap(find.descendant(
          of: find.byType(NavigationBar), matching: find.text('Scientific Publications')));
      await settleWith(tester);
      final read = find.descendant(
        of: find.ancestor(
            of: find.text(p.shortTitle), matching: find.byType(Card)),
        matching: find.text('Read in app'),
      );
      await tester.scrollUntilVisible(read, 150,
          scrollable: find.byType(Scrollable).hitTestable().first);
      await settleWith(tester);
      await tester.tap(read);
      await settleWith(tester);
      expect(find.byTooltip('Open standalone page'), findsOneWidget, reason: p.asset);
      expect(find.textContaining('No FDA-approved plant-made insulin exists'),
          findsWidgets,
          reason: p.asset);
      await tester.fling(find.byType(Scrollable).hitTestable().first,
          const Offset(0, -40000), 8000);
      await settleWith(tester);
      expect(tester.takeException(), isNull, reason: p.asset);
      await tester.pageBack();
      await settleWith(tester);
    }
  });

  testWidgets("Rob's Personal Words opens on slide 10 at phone width",
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const InsulinPlantApp());
    await settleWith(tester);
    await tester.tap(find.byTooltip('About me'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pitch deck'));
    // The deck keeps a spinner alive until its slide assets arrive, which
    // pumpAndSettle would wait on forever.
    await settleWith(tester);
    expect(find.text('SLIDE 1 OF 10'), findsOneWidget);
    // Nothing to go back to on the first slide.
    expect(find.text('Previous'), findsNothing);
    expect(find.text('Next'), findsOneWidget);
    for (var i = 2; i <= 10; i++) {
      await tester.tap(find.byTooltip('Next slide'));
      await tester.pumpAndSettle();
      expect(find.text('SLIDE $i OF 10'), findsOneWidget);
      // Scroll the slide out to the end so every card is laid out.
      for (var k = 0; k < 4; k++) {
        await tester.dragFrom(const Offset(180, 500), const Offset(0, -260));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull, reason: 'slide $i');
      await tester.dragFrom(const Offset(180, 300), const Offset(0, 4000));
      await tester.pumpAndSettle();
    }

    // At the end: Previous is there, and Next becomes a greyed-out "End".
    expect(find.text('Previous'), findsOneWidget);
    expect(find.text('Next'), findsNothing);
    expect(find.text('End'), findsOneWidget);
    expect(find.byTooltip('End of the deck'), findsOneWidget);

    // A vertical drag inside the slide goes to its list, not to the
    // horizontal PageView that carries the slides.
    Future<void> dragUp() async {
      await tester.dragFrom(const Offset(180, 500), const Offset(0, -220));
      await tester.pumpAndSettle();
    }

    // Folded by default, so the ask stays the point of the slide.
    final title = find.text("Rob's Personal Words");
    for (var k = 0; k < 8 && title.evaluate().isEmpty; k++) {
      await dragUp();
    }
    expect(title, findsOneWidget);
    // Bring it fully into view: a tap on a half-scrolled tile does nothing.
    await tester.ensureVisible(title);
    await tester.pumpAndSettle();
    expect(find.textContaining('Type 1 since I was 8 years old'), findsNothing);
    // The red "still to write" box is gone from this slide.
    expect(find.text('🔴 [ROB — YOUR WORDS]'), findsNothing);

    await tester.tap(title);
    await tester.pumpAndSettle();

    // His words run past one screen, so scroll through and collect them.
    // Each bullet has to lay out at phone width without overflowing.
    const wanted = {
      'Type 1 since I was 8 years old',
      'Johns Hopkins',
      'NIH Strategic Programs Division',
      'Euler Hermes',
      'Dedrone',
      'Why me, why now. My words only.',
    };
    final seen = <String>{};
    for (var k = 0; k < 16; k++) {
      for (final w in wanted) {
        if (find.textContaining(w).evaluate().isNotEmpty) seen.add(w);
      }
      // No family member appears on the public site, at any scroll position.
      expect(find.textContaining('sister'), findsNothing);
      expect(tester.takeException(), isNull);
      await dragUp();
    }
    expect(seen, wanted);
  });

  test('the contact message puts the purpose in front of the subject', () {
    const m = ContactMessage(
      purpose: 'Funding Support',
      firstName: 'Ada',
      lastName: 'Lovelace',
      email: 'ada@example.com',
      subject: 'A question about the seed round',
      message: 'Hello.',
      organization: 'Analytical Engines',
      phone: '555 0100',
    );
    expect(m.fullSubject, 'Funding Support: A question about the seed round');
    expect(m.body, contains('Purpose: Funding Support'));
    expect(m.body, contains('Name: Ada Lovelace'));
    expect(m.body, contains('Organization: Analytical Engines'));
    expect(m.body, contains('Phone: 555 0100'));
    expect(m.body, endsWith('Hello.'));

    // The optional fields leave no empty lines behind.
    const bare = ContactMessage(
      purpose: 'Other Questions',
      firstName: 'Ada',
      lastName: 'Lovelace',
      email: 'ada@example.com',
      subject: 'Hi',
      message: 'Hello.',
    );
    expect(bare.body, isNot(contains('Organization')));
    expect(bare.body, isNot(contains('Phone')));

    final uri = contactMailto(m);
    expect(uri.scheme, 'mailto');
    expect(uri.path, contactAddress);
    expect(uri.query, contains(Uri.encodeComponent(m.fullSubject)));
  });

  testWidgets('the funding bar opens the contact form, with every field',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const InsulinPlantApp());
    await settleWith(tester);

    expect(find.text('I Need Funding!'), findsOneWidget);
    expect(find.text('contact'), findsOneWidget);
    expect(find.text('coffee'), findsOneWidget);

    // It follows the reader to the other tabs.
    await tester.tap(find.descendant(
        of: find.byType(NavigationBar), matching: find.text('Farm')));
    await tester.pumpAndSettle();
    expect(find.text('I Need Funding!'), findsOneWidget);

    await tester.tap(find.text('contact'));
    await tester.pumpAndSettle();
    expect(find.text('Get in touch'), findsOneWidget);
    for (final label in [
      'Purpose',
      'First name',
      'Last name',
      'Email',
      'Organization (optional)',
      'Phone number (optional)',
      'Subject',
      'Message',
    ]) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    // The other purposes exist only while the menu is open.
    expect(find.text(contactPurposes.first), findsOneWidget);
    final purpose = find.byType(DropdownButtonFormField<String>);
    await tester.ensureVisible(purpose);
    await tester.pumpAndSettle();
    await tester.tap(purpose);
    await tester.pumpAndSettle();
    for (final p in contactPurposes) {
      expect(find.text(p), findsWidgets, reason: p);
    }
    await tester.tap(find.text('Science Support').last);
    await tester.pumpAndSettle();
    expect(find.text('Science Support'), findsOneWidget);

    // Submitting an empty form asks for what is missing and sends nothing.
    final submit = find.widgetWithText(FilledButton, 'Submit');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('This one is needed'), findsWidgets);
    // Still on the form: nothing was handed to a mail program.
    expect(find.text('Get in touch'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the how-it-works panel sits beside the home page when wide',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const InsulinPlantApp());
    await settleWith(tester);

    expect(find.byType(HowItWorksPanel), findsOneWidget);
    expect(find.text('In short:'), findsOneWidget);
    expect(find.text('What we do'), findsOneWidget);
    expect(find.text('What a fill-finish partner does'), findsOneWidget);
    for (final step in [...ourSteps, ...partnerSteps]) {
      expect(find.text(step.text), findsOneWidget, reason: step.text);
    }
    // No company is named on the fill-finish side.
    expect(find.textContaining('Cost Plus'), findsNothing);
    // The panel is to the right of the page body.
    expect(tester.getTopLeft(find.byType(HowItWorksPanel)).dx,
        greaterThan(1280 / 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the panel slides out from the left at phone width, on Home only',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const InsulinPlantApp());
    await settleWith(tester);

    // Not beside the page at this width: it waits in the drawer.
    expect(find.byType(HowItWorksPanel), findsNothing);
    await tester.tap(find.text('See how it works'));
    await settleWith(tester);
    expect(find.byType(HowItWorksPanel), findsOneWidget);
    expect(find.text('What we do'), findsOneWidget);
    // Drawers open from the left.
    expect(tester.getTopLeft(find.byType(Drawer)).dx, 0);

    await tester.tapAt(const Offset(340, 400)); // outside the drawer
    await settleWith(tester);
    await tester.tap(find.descendant(
        of: find.byType(NavigationBar), matching: find.text('Farm')));
    await settleWith(tester);
    // Other tabs get no drawer, so no drawer button either.
    expect(find.byTooltip('Open navigation menu'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the layout toggle overrides the automatic choice', (tester) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const InsulinPlantApp());
    await settleWith(tester);

    expect(find.byTooltip('Layout: automatic (desktop)'), findsOneWidget);
    expect(find.byType(HowItWorksPanel), findsOneWidget);

    await tester.tap(find.byTooltip('Layout: automatic (desktop)'));
    await settleWith(tester);
    // Forced to mobile: the side panel goes away and the drawer appears.
    expect(find.byTooltip('Layout: mobile'), findsOneWidget);
    expect(find.byType(HowItWorksPanel), findsNothing);
    expect(find.text('See how it works'), findsOneWidget);

    await tester.tap(find.byTooltip('Layout: mobile'));
    await settleWith(tester);
    expect(find.byTooltip('Layout: desktop'), findsOneWidget);
    expect(find.byType(HowItWorksPanel), findsOneWidget);

    await tester.tap(find.byTooltip('Layout: desktop'));
    await settleWith(tester);
    expect(find.byTooltip('Layout: automatic (desktop)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the publications page lists all three documents', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    Future<void> settle() => settleWith(tester);

    await tester.pumpWidget(const InsulinPlantApp());
    await settle();

    await tester.tap(find.descendant(
        of: find.byType(NavigationBar), matching: find.text('Scientific Publications')));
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

  testWidgets('the theme toggle goes automatic, light, dark', (tester) async {
    addTearDown(() => themeMode.value = ThemeMode.system);
    await tester.pumpWidget(const InsulinPlantApp());
    await settleWith(tester);

    Brightness shown() =>
        Theme.of(tester.element(find.byType(NavigationBar))).brightness;

    // The test device is set to light, so automatic means light, and both
    // toggles carry the word "auto".
    expect(find.byTooltip('Theme: automatic (light)'), findsOneWidget);
    expect(find.text('auto'), findsNWidgets(2));
    expect(shown(), Brightness.light);

    await tester.tap(find.byTooltip('Theme: automatic (light)'));
    await settleWith(tester);
    expect(find.byTooltip('Theme: light'), findsOneWidget);
    expect(find.text('auto'), findsOneWidget);
    expect(shown(), Brightness.light);

    await tester.tap(find.byTooltip('Theme: light'));
    await settleWith(tester);
    expect(find.byTooltip('Theme: dark'), findsOneWidget);
    expect(shown(), Brightness.dark);

    await tester.tap(find.byTooltip('Theme: dark'));
    await settleWith(tester);
    expect(find.byTooltip('Theme: automatic (light)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  group('contact form', () {
    const endpoint = 'https://contact.example.invalid/exec';
    late List<Uri> launched;
    late List<http.Request> requests;

    setUp(() {
      launched = [];
      requests = [];
    });

    MockClient mock(Future<http.Response> Function(http.Request) handler) =>
        MockClient((request) {
          requests.add(request);
          return handler(request);
        });

    Future<void> open(
      WidgetTester tester, {
      String target = '',
      http.Client? client,
      Size size = const Size(360, 1600),
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          theme: buildTheme(Palette.light),
          home: ContactPage(
            endpoint: target,
            // A default mock ensures no test can reach the network.
            client:
                client ?? mock((_) async => http.Response('{"ok":true}', 200)),
            launcher: (uri) async {
              launched.add(uri);
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> fill(WidgetTester tester) async {
      const values = {
        'First name': 'Ada',
        'Last name': 'Lovelace',
        'Email': 'ada@example.com',
        'Organization (optional)': 'Analytical Engines',
        'Phone number (optional)': '555 0100',
        'Subject': 'Seeds & plants',
        'Message': 'Hello + café = good.\nSecond line.',
      };
      for (final entry in values.entries) {
        final field = find.widgetWithText(TextFormField, entry.key);
        await tester.ensureVisible(field);
        await tester.enterText(field, entry.value);
      }
    }

    Future<void> pressSubmit(WidgetTester tester) async {
      final button = find.widgetWithText(FilledButton, 'Submit');
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pump();
    }

    String messageText(WidgetTester tester) => tester
        .widget<TextFormField>(find.widgetWithText(TextFormField, 'Message'))
        .controller!
        .text;

    for (final direct in [false, true]) {
      final mode = direct ? 'direct' : 'mailto';
      final target = direct ? endpoint : '';

      testWidgets('validates required fields and email ($mode)', (
        tester,
      ) async {
        await open(tester, target: target);
        await pressSubmit(tester);
        await tester.pumpAndSettle();
        expect(find.text('This one is needed'), findsNWidgets(5));
        expect(launched, isEmpty);
        expect(requests, isEmpty);

        await fill(tester);
        await tester.enterText(
          find.widgetWithText(TextFormField, 'Email'),
          'not-an-email',
        );
        await pressSubmit(tester);
        await tester.pumpAndSettle();
        expect(
          find.text('That does not look like an email address'),
          findsOneWidget,
        );
        expect(launched, isEmpty);
        expect(requests, isEmpty);
      });

      for (final width in [360.0, 1280.0]) {
        testWidgets('renders without overflow at ${width.toInt()}px ($mode)', (
          tester,
        ) async {
          await open(tester, target: target, size: Size(width, 800));
          expect(tester.takeException(), isNull);
          await tester.scrollUntilVisible(
            find.widgetWithText(FilledButton, 'Submit'),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          expect(find.widgetWithText(FilledButton, 'Submit'), findsOneWidget);
          expect(tester.takeException(), isNull);
        });
      }
    }

    testWidgets('honeypot exists, hidden and not focusable', (tester) async {
      await open(tester, target: endpoint);
      final honeypot = find.byKey(
        const Key('contact_honeypot'),
        skipOffstage: false,
      );
      expect(honeypot, findsOneWidget);
      expect(find.byKey(const Key('contact_honeypot')), findsNothing);
      final field = tester.widget<TextField>(honeypot);
      expect(field.controller!.text, isEmpty);
      expect(field.focusNode!.canRequestFocus, isFalse);
      field.focusNode!.requestFocus();
      await tester.pump();
      expect(field.focusNode!.hasFocus, isFalse);

      await fill(tester);
      field.controller!.text = 'spam';
      await pressSubmit(tester);
      await tester.pumpAndSettle();
      // The server decides to drop it silently.
      expect(Uri.splitQueryString(requests.single.body)['website'], 'spam');
    });

    testWidgets('an empty endpoint uses the mailto path', (tester) async {
      await open(tester);
      expect(
        find.textContaining('your own mail program opens'),
        findsOneWidget,
      );
      await fill(tester);
      await pressSubmit(tester);
      await tester.pumpAndSettle();
      expect(requests, isEmpty);
      expect(launched, hasLength(1));
      expect(launched.single.scheme, 'mailto');
      expect(launched.single.path, contactAddress);
      expect(
        launched.single.queryParameters['subject'],
        'Funding Support: Seeds & plants',
      );
    });

    testWidgets('posts form-encoded fields and shows sending and success', (
      tester,
    ) async {
      final pending = Completer<http.Response>();
      await open(tester, target: endpoint, client: mock((_) => pending.future));
      expect(find.textContaining('your own mail program opens'), findsNothing);
      expect(find.textContaining('send your message directly'), findsOneWidget);
      await fill(tester);
      await pressSubmit(tester);

      final sending = find.widgetWithText(FilledButton, 'Sending');
      expect(sending, findsOneWidget);
      expect(tester.widget<FilledButton>(sending).onPressed, isNull);
      expect(requests, hasLength(1));

      final request = requests.single;
      expect(request.method, 'POST');
      expect(request.url.toString(), endpoint);
      expect(request.headers, {
        'content-type': 'application/x-www-form-urlencoded',
      });
      expect(Uri.splitQueryString(request.body), {
        'purpose': 'Funding Support',
        'name': 'Ada Lovelace',
        'firstName': 'Ada',
        'lastName': 'Lovelace',
        'email': 'ada@example.com',
        'organization': 'Analytical Engines',
        'phone': '555 0100',
        'subject': 'Seeds & plants',
        'message': 'Hello + café = good.\nSecond line.',
        'website': '',
      });

      pending.complete(http.Response('{"ok":true}', 200));
      await tester.pumpAndSettle();
      expect(find.text('Thanks, your message was sent'), findsOneWidget);
      expect(launched, isEmpty);
      expect(messageText(tester), isEmpty);
    });

    final failures = <String, Future<http.Response> Function(http.Request)>{
      'server error': (_) async => http.Response(
        '{"ok":false,"error":"Failed","code":"send_failed"}',
        200,
      ),
      'rate limit': (_) async => http.Response(
        '{"ok":false,"error":"Too many","code":"rate_limited"}',
        200,
      ),
      'http error': (_) async => http.Response('error', 500),
      'forbidden': (_) async =>
          http.Response('<html>Sign in</html>', 403),
      'unauthorized': (_) async => http.Response('{"ok":true}', 401),
      'redirect': (_) async => http.Response('', 302),
      'empty response': (_) async => http.Response('', 200),
      'unexpected response': (_) async => http.Response('<html></html>', 200),
      'network error': (_) async => throw const SocketException('offline'),
    };

    failures.forEach((name, handler) {
      testWidgets('failure keeps the message and offers mailto: $name', (
        tester,
      ) async {
        await open(tester, target: endpoint, client: mock(handler));
        await fill(tester);
        await pressSubmit(tester);
        await tester.pumpAndSettle();
        expect(find.text('Thanks, your message was sent'), findsNothing);
        expect(launched, isEmpty);
        expect(messageText(tester), contains('Hello + café'));
        final fallback = find.byKey(const Key('contact_mailto_fallback'));
        expect(fallback, findsOneWidget);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(fallback);
        await tester.tap(fallback);
        await tester.pumpAndSettle();
        expect(launched.single.scheme, 'mailto');
      });
    });

    double contrast(Color a, Color b) {
      final x = a.computeLuminance();
      final y = b.computeLuminance();
      return (x > y ? x + 0.05 : y + 0.05) /
          (x > y ? y + 0.05 : x + 0.05);
    }

    for (final palette in [Palette.light, Palette.dark]) {
      final themeName = palette.isDark ? 'dark' : 'light';

      Future<void> openThemed(WidgetTester tester, http.Client client) async {
        tester.view.physicalSize = const Size(360, 1600);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(MaterialApp(
          theme: buildTheme(palette),
          home: ContactPage(
            endpoint: endpoint,
            client: client,
            launcher: (uri) async {
              launched.add(uri);
              return true;
            },
          ),
        ));
        await tester.pumpAndSettle();
      }

      FilledButton submitButton(WidgetTester tester) => tester
          .widget<FilledButton>(find.byKey(const Key('contact_submit')));

      Color overlay(WidgetTester tester) {
        final box = tester.widget<DecoratedBox>(find
            .descendant(
              of: find.byKey(const Key('contact_submit_background')),
              matching: find.byType(DecoratedBox),
            )
            .first);
        return (box.decoration as BoxDecoration).color!;
      }

      testWidgets('submit button shows sending, success, and resets on edit in $themeName theme',
          (tester) async {
        var pending = Completer<http.Response>();
        await openThemed(tester, mock((_) => pending.future));

        expect(find.widgetWithText(FilledButton, 'Submit'), findsOneWidget);
        expect(submitButton(tester).onPressed, isNotNull);
        expect(overlay(tester).a, 0);
        expect(
            tester
                .widget<Crystal>(
                    find.byKey(const Key('contact_submit_crystal')))
                .color,
            palette.accent);

        await fill(tester);
        await pressSubmit(tester);
        expect(find.widgetWithText(FilledButton, 'Sending'), findsOneWidget);
        expect(submitButton(tester).onPressed, isNull);
        expect(
            find.descendant(
              of: find.byKey(const Key('contact_submit')),
              matching: find.byType(CircularProgressIndicator),
            ),
            findsOneWidget);
        await tester.tap(find.byKey(const Key('contact_submit')));
        await tester.pump();
        expect(requests, hasLength(1));

        pending.complete(http.Response('{"ok":true}', 200));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(FilledButton, 'Submitted'), findsOneWidget);
        expect(submitButton(tester).onPressed, isNull);
        expect(overlay(tester), palette.submitted);
        expect(tester.widget<Text>(find.text('Submitted')).style!.color,
            palette.onSubmitted);
        expect(contrast(palette.submitted, palette.onSubmitted),
            greaterThanOrEqualTo(4.5));
        expect(contrast(palette.submitted, palette.page),
            greaterThanOrEqualTo(3));
        expect(find.text('Thanks, your message was sent'), findsOneWidget);

        await tester.tap(find.byKey(const Key('contact_submit')));
        await tester.pumpAndSettle();
        expect(requests, hasLength(1));

        await tester.enterText(
            find.widgetWithText(TextFormField, 'First name'), 'Grace');
        await tester.pumpAndSettle();
        expect(find.widgetWithText(FilledButton, 'Submit'), findsOneWidget);
        expect(submitButton(tester).onPressed, isNotNull);
        expect(overlay(tester).a, 0);

        pending = Completer<http.Response>();
        await fill(tester);
        await pressSubmit(tester);
        pending.complete(http.Response('{"ok":true}', 200));
        await tester.pumpAndSettle();
        expect(requests, hasLength(2));
        expect(find.widgetWithText(FilledButton, 'Submitted'), findsOneWidget);

        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Science Support').last);
        await tester.pumpAndSettle();
        expect(find.widgetWithText(FilledButton, 'Submit'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('submit button reverts after failure in $themeName theme',
          (tester) async {
        await openThemed(
          tester,
          mock((_) async => http.Response(
              '{"ok":false,"error":"Failed","code":"send_failed"}', 200)),
        );
        await fill(tester);
        await pressSubmit(tester);
        await tester.pumpAndSettle();

        expect(find.widgetWithText(FilledButton, 'Submit'), findsOneWidget);
        expect(find.text('Submitted'), findsNothing);
        expect(find.text('Sending'), findsNothing);
        expect(submitButton(tester).onPressed, isNotNull);
        expect(overlay(tester).a, 0);
        final crystal = tester.widget<Crystal>(
            find.byKey(const Key('contact_submit_crystal')));
        expect(crystal.color, palette.accent);
        expect(crystal.enabled, isTrue);
        expect(
            find.text(
                'Could not confirm that your message was sent. Your text is still here.'),
            findsOneWidget);
        expect(find.byKey(const Key('contact_mailto_fallback')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
