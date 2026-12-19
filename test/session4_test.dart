import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/element_tile.dart';
import 'package:myapp/session3.dart';
import 'package:myapp/session4.dart';

Finder keyed(String key) => find.byKey(ValueKey(key));
String text(WidgetTester tester, String key) =>
    tester.widget<Text>(keyed(key)).data!;
String answer(WidgetTester tester, int index) => tester
    .widget<Text>(
      find.descendant(
        of: keyed('session4-answer-$index'),
        matching: find.byType(Text),
      ),
    )
    .data!;

Future<void> openSession(
  WidgetTester tester, {
  Size size = const Size(960, 540),
  List<String>? sounds,
}) async {
  rootBundle.clear();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  addTearDown(() async => tester.pumpWidget(const SizedBox.shrink()));
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      home: Session4Screen(
        random: Random(42),
        soundPlayer: (file) async {
          sounds?.add(file);
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tap(WidgetTester tester, String key) async {
  await tester.tap(keyed(key));
  await tester.pumpAndSettle();
}

void main() {
  test('verified layout contains all elements and correct group locations', () {
    for (var number = 1; number <= 118; number++) {
      final location = session4Location(number);
      expect(location.period, inInclusiveRange(1, 7));
      if (location.group != null) {
        expect(location.group, inInclusiveRange(1, 18));
      }
    }
    for (final number in [1, 3, 11, 19, 37, 55, 87]) {
      expect(session4Location(number).group, 1);
    }
    expect(session4Location(4), (period: 2, group: 2));
    expect(session4Location(17), (period: 3, group: 17));
    expect(session4Location(10), (period: 2, group: 18));
    expect(session4Location(118), (period: 7, group: 18));
    expect(session4Location(57), (period: 6, group: null));
    expect(session4Location(89), (period: 7, group: null));
  });

  testWidgets(
    'all 18 groups work and family comparisons show locations and chemistry',
    (tester) async {
      await openSession(tester);
      expect(find.byType(ElementTile), findsNWidgets(118));
      for (var group = 1; group <= 18; group++) {
        await tap(tester, 'session4-column-$group');
        expect(
          text(tester, 'session4-group-name'),
          startsWith('Group $group ·'),
        );
        expect(text(tester, 'session4-group-info'), isNotEmpty);
      }
      await tap(tester, 'session4-element-1');
      expect(
        text(tester, 'session4-group-info'),
        contains('not an alkali metal'),
      );
      for (final entry in [
        (1, 19, 'Potassium', 4),
        (2, 20, 'Calcium', 4),
        (17, 35, 'Bromine', 4),
        (18, 54, 'Xenon', 5),
      ]) {
        await tap(tester, 'session4-compare-group-${entry.$1}');
        await tap(tester, 'session4-slot-0');
        await tap(tester, 'session4-member-${entry.$2}');
        final details = text(tester, 'session4-comparison-0');
        expect(details, contains(entry.$3));
        expect(details, contains('Z=${entry.$2}'));
        expect(details, contains('P${entry.$4}, G${entry.$1}'));
      }
      for (final label in [
        'LAB OVERVIEW',
        'LEARN',
        'EXPLORE',
        'SIMULATE',
        'PLAY',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'scientific words show all definitions and pause the active clock',
    (tester) async {
      await openSession(tester);
      await tap(tester, 'session4-quiz-action');
      await tester.pump(const Duration(seconds: 3));
      expect(text(tester, 'session4-countdown'), '00:17');
      await tap(tester, 'session4-scientific-words');
      await tester.pump(const Duration(seconds: 30));
      for (final entry in [
        (0, 'A vertical column'),
        (1, 'similar chemical properties'),
        (2, 'during a chemical reaction'),
        (3, 'Characteristics shared'),
      ]) {
        await tap(tester, 'session4-word-${entry.$1}');
        expect(text(tester, 'session4-word-definition'), contains(entry.$2));
      }
      expect(text(tester, 'session4-countdown'), '00:17');
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      expect(text(tester, 'session4-countdown'), '00:16');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'wrong drops retain cards, correct drops snap and remove sources, retry is local',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      Future<void> drag(int number, int group) async {
        final start = tester.getCenter(keyed('session4-card-$number'));
        await tester.dragFrom(
          start,
          tester.getCenter(keyed('session4-target-$group')) - start,
        );
        await tester.pumpAndSettle();
      }

      await drag(3, 18);
      expect(
        text(tester, 'session4-drop-feedback'),
        '✗ Check the periodic table again.',
      );
      expect(keyed('session4-card-3'), findsOneWidget);
      await drag(3, 1);
      expect(text(tester, 'session4-drop-feedback'), '✓ Correct Group!');
      expect(keyed('session4-card-3'), findsNothing);
      expect(keyed('session4-placed-3'), findsOneWidget);
      await drag(17, 1);
      expect(keyed('session4-placed-3'), findsOneWidget);
      expect(keyed('session4-card-17'), findsOneWidget);
      for (final entry in [(17, 17), (11, 1), (10, 18), (19, 1), (9, 17)]) {
        await tap(tester, 'session4-card-${entry.$1}');
        await tap(tester, 'session4-target-${entry.$2}');
        expect(keyed('session4-card-${entry.$1}'), findsNothing);
        expect(keyed('session4-placed-${entry.$1}'), findsOneWidget);
      }
      expect(text(tester, 'session4-placed-count'), startsWith('6 / 6'));
      expect(sounds, [
        'wrong.MP3',
        'success.MP3',
        'wrong.MP3',
        ...List.filled(5, 'success.MP3'),
      ]);
      await tap(tester, 'session4-family-2');
      await tap(tester, 'session4-retry');
      expect(text(tester, 'session4-group-name'), contains('Group 2'));
      expect(text(tester, 'session4-placed-count'), startsWith('0 / 6'));
      for (final number in [3, 17, 11, 10, 19, 9]) {
        expect(keyed('session4-card-$number'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'quiz randomizes choices, scores once, colors feedback, and replays independently',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await tap(tester, 'session4-card-3');
      await tap(tester, 'session4-target-1');
      await tap(tester, 'session4-quiz-action');
      final correctPositions = <int>[];
      for (var index = 0; index < 5; index++) {
        expect(
          text(tester, 'session4-question-number'),
          contains('${index + 1} / 5'),
        );
        expect(text(tester, 'session4-countdown'), '00:20');
        final label = index == 4
            ? '18 groups'
            : 'Group ${session4Questions[index].correct}';
        final position = List.generate(
          4,
          (n) => n,
        ).singleWhere((n) => answer(tester, n) == label);
        correctPositions.add(position);
        final chosen = index == 0 ? (position + 1) % 4 : position;
        await tap(tester, 'session4-answer-$chosen');
        final container = tester.widget<Container>(
          find
              .descendant(
                of: keyed('session4-answer-$position'),
                matching: find.byType(Container),
              )
              .first,
        );
        expect(
          ((container.decoration as BoxDecoration).border! as Border).top.color,
          const Color(0xFF43FF96),
        );
        if (index == 0) {
          final wrong = tester.widget<Container>(
            find
                .descendant(
                  of: keyed('session4-answer-$chosen'),
                  matching: find.byType(Container),
                )
                .first,
          );
          expect(
            ((wrong.decoration as BoxDecoration).border! as Border).top.color,
            const Color(0xFFFF657C).withValues(alpha: .5),
          );
        }
        await tap(tester, 'session4-answer-$chosen');
        await tester.pump(const Duration(seconds: 2));
        expect(text(tester, 'session4-score'), 'Score: ${index * 10} / 50');
        await tap(tester, 'session4-quiz-action');
        if (index == 0) {
          await tap(tester, 'session4-play-button');
        }
      }
      expect(correctPositions.toSet().length, greaterThan(1));
      expect(text(tester, 'session4-results'), contains('40 / 50'));
      expect(sounds.skip(1), ['wrong.MP3', ...List.filled(4, 'success.MP3')]);
      await tap(tester, 'session4-quiz-action');
      expect(text(tester, 'session4-score'), 'Score: 0 / 50');
      expect(text(tester, 'session4-countdown'), '00:20');
      await tap(tester, 'session4-overview-button');
      expect(keyed('session4-placed-3'), findsOneWidget);
    },
  );

  testWidgets('countdown expires once and backgrounding pauses it', (
    tester,
  ) async {
    final sounds = <String>[];
    await openSession(tester, sounds: sounds);
    await tap(tester, 'session4-quiz-action');
    await tester.pump(const Duration(seconds: 5));
    expect(text(tester, 'session4-countdown'), '00:15');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 30));
    expect(text(tester, 'session4-countdown'), '00:15');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 15));
    await tester.pumpAndSettle();
    expect(text(tester, 'session4-countdown'), '00:00');
    expect(text(tester, 'session4-quiz-feedback'), startsWith('Time’s up!'));
    expect(sounds, ['wrong.MP3']);
    await tester.pump(const Duration(seconds: 10));
    expect(sounds, ['wrong.MP3']);
    await tap(tester, 'session4-quiz-action');
    expect(text(tester, 'session4-countdown'), '00:20');
  });

  testWidgets(
    'navigation and header match Session 3 geometry and button styling',
    (tester) async {
      tester.view.physicalSize = const Size(960, 540);
      tester.view.devicePixelRatio = 1;
      rootBundle.clear();
      const activities = ['overview', 'learn', 'explore', 'simulate', 'play'];
      await tester.pumpWidget(
        MaterialApp(
          home: Session3Screen(
            progress: Session3Progress(),
            soundPlayer: (_) async {},
          ),
        ),
      );
      // Header/footer geometry is available independently of lesson loading.
      await tester.pump();
      final template =
          <
            String,
            ({
              Rect rect,
              Decoration? decoration,
              EdgeInsetsGeometry? padding,
              TextStyle? style,
            })
          >{};
      for (final activity in activities) {
        final button = keyed('session3-$activity-button');
        final container = tester.widget<Container>(
          find.descendant(of: button, matching: find.byType(Container)).first,
        );
        final label = tester.widget<Text>(
          find.descendant(of: button, matching: find.byType(Text)),
        );
        template[activity] = (
          rect: tester.getRect(button),
          decoration: container.decoration,
          padding: container.padding,
          style: label.style,
        );
      }
      final back = tester.getRect(find.bySemanticsLabel('Back'));
      final home = tester.getRect(find.bySemanticsLabel('Home'));
      await openSession(tester);
      expect(tester.getRect(find.bySemanticsLabel('Back')), back);
      expect(tester.getRect(find.bySemanticsLabel('Home')), home);
      for (final activity in activities) {
        final button = keyed('session4-$activity-button');
        final container = tester.widget<Container>(
          find.descendant(of: button, matching: find.byType(Container)).first,
        );
        final label = tester.widget<Text>(
          find.descendant(of: button, matching: find.byType(Text)),
        );
        expect(tester.getRect(button), template[activity]!.rect);
        expect(container.decoration, template[activity]!.decoration);
        expect(container.padding, template[activity]!.padding);
        expect(label.style, template[activity]!.style);
      }
    },
  );

  testWidgets(
    'section navigation retains learning, comparisons, placements, and quiz work',
    (tester) async {
      await openSession(tester);
      await tap(tester, 'session4-card-3');
      await tap(tester, 'session4-target-1');
      await tap(tester, 'session4-learn-button');
      expect(keyed('session4-learn-activity'), findsOneWidget);
      for (final term in [
        'Group',
        'Element Family',
        'Chemical Property',
        'Similar Properties',
      ]) {
        expect(text(tester, 'session4-lesson-title'), contains(term));
        await tap(tester, 'session4-lesson-next');
      }
      expect(keyed('session4-explore-activity'), findsOneWidget);
      await tap(tester, 'session4-compare-group-17');
      await tap(tester, 'session4-member-35');
      final comparison = text(tester, 'session4-comparison-0');
      await tap(tester, 'session4-simulate-button');
      expect(keyed('session4-placed-3'), findsOneWidget);
      await tap(tester, 'session4-play-button');
      expect(keyed('session4-play-activity'), findsOneWidget);
      await tap(tester, 'session4-quiz-action');
      await tester.pump(const Duration(seconds: 3));
      expect(text(tester, 'session4-countdown'), '00:17');
      await tap(tester, 'session4-explore-button');
      await tester.pump(const Duration(seconds: 30));
      expect(text(tester, 'session4-comparison-0'), comparison);
      await tap(tester, 'session4-play-button');
      expect(text(tester, 'session4-countdown'), '00:17');
      final correct = List.generate(
        4,
        (n) => n,
      ).singleWhere((n) => answer(tester, n) == 'Group 17');
      await tap(tester, 'session4-answer-$correct');
      expect(text(tester, 'session4-score'), 'Score: 10 / 50');
      await tap(tester, 'session4-overview-button');
      expect(text(tester, 'session4-score'), 'Score: 10 / 50');
      expect(keyed('session4-placed-3'), findsOneWidget);
      await tap(tester, 'session4-learn-button');
      expect(
        text(tester, 'session4-lesson-title'),
        contains('Similar Properties'),
      );
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in [
    const Size(480, 320),
    const Size(740, 320),
    const Size(844, 390),
    const Size(960, 540),
    const Size(1024, 600),
    const Size(1280, 720),
  ]) {
    testWidgets('dashboard and popups fit $size without scrolling or overlap', (
      tester,
    ) async {
      await openSession(tester, size: size);
      final bounds = tester.getRect(keyed('session4-artboard'));
      expect(bounds.width, closeTo(size.width, .01));
      expect(bounds.height, closeTo(size.height, .01));
      for (final section in [
        'overview',
        'learn',
        'explore',
        'simulate',
        'play',
      ]) {
        await tap(tester, 'session4-$section-button');
        expect(keyed('session4-$section-activity'), findsOneWidget);
        final buttons = [
          for (final name in [
            'overview',
            'learn',
            'explore',
            'simulate',
            'play',
          ])
            tester.getRect(keyed('session4-$name-button')),
        ];
        final content = tester.getRect(keyed('session4-$section-activity'));
        for (var index = 0; index < buttons.length; index++) {
          expect(buttons[index].width, closeTo(buttons.first.width, .01));
          expect(buttons[index].height, closeTo(buttons.first.height, .01));
          expect(content.bottom, lessThan(buttons[index].top));
          expect(bounds.contains(buttons[index].bottomRight), isTrue);
          if (index > 0) {
            expect(buttons[index].left, greaterThan(buttons[index - 1].right));
          }
        }
        expect(find.byType(Scrollable), findsNothing);
        expect(tester.takeException(), isNull);
      }
      await tap(tester, 'session4-overview-button');
      for (final group in [1, 2, 17, 18]) {
        await tap(tester, 'session4-family-$group');
      }
      expect(tester.takeException(), isNull);
      await tap(tester, 'session4-scientific-words');
      for (var word = 0; word < 4; word++) {
        await tap(tester, 'session4-word-$word');
      }
      expect(find.byType(Scrollable), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      await tap(tester, 'session4-zoom-table');
      await tester.tap(keyed('session4-column-18').last);
      await tester.pumpAndSettle();
      expect(find.byType(Scrollable), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
