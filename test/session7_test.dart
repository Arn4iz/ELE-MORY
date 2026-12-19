import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/periodic_table_layout.dart';
import 'package:myapp/session3.dart';
import 'package:myapp/session7.dart';

Finder keyed(String key) => find.byKey(ValueKey(key));
String text(WidgetTester tester, String key) =>
    tester.widget<Text>(keyed(key)).data!;
Future<void> tap(WidgetTester tester, String key) async {
  await tester.tap(keyed(key));
  await tester.pumpAndSettle();
}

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
      home: Session7Screen(
        random: Random(42),
        soundPlayer: (file) async {
          sounds?.add(file);
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> place(
  WidgetTester tester,
  int number,
  int slot, {
  bool placed = false,
}) async {
  await tap(tester, 'session7-${placed ? 'placed' : 'source'}-$number');
  await tap(tester, 'session7-order-slot-$slot');
}

BoxDecoration decoration(WidgetTester tester, String key) =>
    tester
            .widget<Container>(
              find
                  .descendant(of: keyed(key), matching: find.byType(Container))
                  .first,
            )
            .decoration!
        as BoxDecoration;

void main() {
  test(
    'five complete lessons and scientifically accurate positions and trends',
    () {
      expect(session7Lessons.length, 5);
      for (final lesson in session7Lessons) {
        expect([
          lesson.term,
          lesson.definition,
          lesson.example,
          lesson.importance,
        ], everyElement(isNotEmpty));
      }
      for (final element in session7Elements) {
        expect(
          PeriodicTableLayout.atomicNumberAt(
            element.period - 1,
            element.group - 1,
          ),
          element.number,
        );
      }
      expect(session7Alkali, [3, 11, 19, 37, 55]);
      expect(session7Halogens, [9, 17, 35, 53]);
      expect(session7Comparisons.map((pair) => pair.correct), [
        19,
        19,
        9,
        17,
        11,
        17,
      ]);
      expect(
        session7Questions.map((question) => question.answers[question.correct]),
        [
          'K (Potassium)',
          'F (Fluorine)',
          'Alkali Metals',
          'Noble Gases',
          'How easily an element reacts with other substances.',
        ],
      );
    },
  );

  test('ordering supports swaps, displacement, retry, and independent reset without losing cards', () {
    final order = Session7Order(session7Alkali);
    expect(order.check(), isNull);
    for (var slot = 0; slot < 5; slot++) {
      order.place(session7Alkali.reversed.toList()[slot], slot);
    }
    expect(order.check(), isFalse);
    expect(order.check(), isNull);
    order.retry();
    expect(order.slots, [null, null, 19, null, null]);
    order.place(3, 0);
    order.place(11, 1);
    order.place(3, 1);
    expect(order.slots.take(2), [11, 3]);
    order.place(37, 0);
    expect(order.slots, [37, 3, 19, null, null]);
    order.remove(37);
    expect(order.slots.first, isNull);
    order.reset();
    for (var slot = 0; slot < 5; slot++) {
      order.place(session7Alkali[slot], slot);
    }
    expect(order.check(), isTrue);
    expect(order.correct, isTrue);
    expect(order.check(), isNull);
    expect(() => order.place(9, 0), throwsArgumentError);
    expect(() => order.place(3, 5), throwsRangeError);
    final halogens = Session7Order(session7Halogens.reversed.toList());
    halogens.place(53, 0);
    halogens.reset();
    expect(order.correct, isTrue);
  });

  testWidgets(
    'objectives, five paged lessons, opposite trends, and tab progress',
    (tester) async {
      await openSession(tester);
      expect(
        find.textContaining("Explain the relationship between an element"),
        findsOneWidget,
      );
      expect(
        find.textContaining('Compare the reactivity of selected elements'),
        findsOneWidget,
      );
      expect(find.textContaining('Demonstrate awareness'), findsOneWidget);
      await tap(tester, 'session7-learn-button');
      expect(
        tester.widget<InkWell>(keyed('session7-lesson-previous')).onTap,
        isNull,
      );
      await tap(tester, 'session7-trend-tab-1');
      expect(
        text(tester, 'session7-trend-explanation'),
        contains('decreases down Group 17'),
      );
      expect(keyed('session7-trend-element-53'), findsOneWidget);
      await tap(tester, 'session7-trend-tab-2');
      expect(
        text(tester, 'session7-trend-explanation'),
        contains('no single universal direction'),
      );
      expect(
        find.textContaining('This arrow shows atomic size'),
        findsOneWidget,
      );
      await tap(tester, 'session7-replay-trend');
      await tap(tester, 'session7-trend-tab-0');
      expect(
        text(tester, 'session7-trend-explanation'),
        contains('increases down Group 1'),
      );
      for (var index = 0; index < 5; index++) {
        expect(
          text(tester, 'session7-lesson-title'),
          contains('${index + 1} / 5'),
        );
        expect(
          text(tester, 'session7-definition'),
          'Definition: ${session7Lessons[index].definition}',
        );
        expect(
          find.text('Real-life example: ${session7Lessons[index].example}'),
          findsOneWidget,
        );
        expect(
          find.text('Why it matters: ${session7Lessons[index].importance}'),
          findsOneWidget,
        );
        if (index == 3) {
          expect(text(tester, 'session7-trend-title'), contains('Period 3'));
        }
        await tap(tester, 'session7-lesson-next');
      }
      expect(keyed('session7-explore-activity'), findsOneWidget);
      expect(text(tester, 'session7-progress'), '1 / 4');
      await tap(tester, 'session7-learn-button');
      expect(
        text(tester, 'session7-lesson-title'),
        contains('Reactivity Trend'),
      );
      await tap(tester, 'session7-lesson-previous');
      expect(text(tester, 'session7-lesson-title'), contains('Periodic Trend'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'comparisons show locations, explain answers, allow retry, and retain choices',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await tap(tester, 'session7-explore-button');
      await tap(tester, 'session7-compare-3');
      expect(
        text(tester, 'session7-comparison-feedback'),
        contains('Potassium is more reactive'),
      );
      expect(sounds, ['wrong.MP3']);
      await tap(tester, 'session7-comparison-retry');
      for (var index = 0; index < session7Comparisons.length; index++) {
        final pair = session7Comparisons[index];
        for (final number in [pair.a, pair.b]) {
          final element = session7Elements.singleWhere(
            (value) => value.number == number,
          );
          expect(
            text(tester, 'session7-compare-position-$number'),
            'Period ${element.period} · Group ${element.group}',
          );
        }
        expect(text(tester, 'session7-comparison-question'), pair.prompt);
        await tap(tester, 'session7-compare-${pair.correct}');
        expect(
          text(tester, 'session7-comparison-feedback'),
          contains(pair.explanation),
        );
        await tap(tester, 'session7-play-button');
        await tap(tester, 'session7-explore-button');
        expect(
          tester
              .widget<InkWell>(keyed('session7-compare-${pair.correct}'))
              .onTap,
          isNull,
        );
        if (index < session7Comparisons.length - 1) {
          await tap(tester, 'session7-comparison-next');
        }
      }
      expect(sounds.skip(1), List.filled(6, 'success.MP3'));
      expect(text(tester, 'session7-progress'), '1 / 4');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'real dragging snaps cards, swaps occupied slots, and returns displaced cards to tray',
    (tester) async {
      await openSession(tester);
      await tap(tester, 'session7-simulate-button');
      await tester.drag(
        keyed('session7-source-3'),
        tester.getCenter(keyed('session7-order-slot-1')) -
            tester.getCenter(keyed('session7-source-3')),
      );
      await tester.pumpAndSettle();
      expect(keyed('session7-source-3'), findsNothing);
      expect(keyed('session7-placed-3'), findsOneWidget);
      await place(tester, 11, 0);
      await tester.drag(
        keyed('session7-placed-3'),
        tester.getCenter(keyed('session7-order-slot-0')) -
            tester.getCenter(keyed('session7-placed-3')),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: keyed('session7-order-slot-0'),
          matching: keyed('session7-placed-3'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: keyed('session7-order-slot-1'),
          matching: keyed('session7-placed-11'),
        ),
        findsOneWidget,
      );
      await place(tester, 19, 1);
      expect(keyed('session7-source-11'), findsOneWidget);
      expect(keyed('session7-placed-11'), findsNothing);
      await tester.drag(
        keyed('session7-placed-19'),
        tester.getCenter(keyed('session7-order-tray')) -
            tester.getCenter(keyed('session7-placed-19')),
      );
      await tester.pumpAndSettle();
      expect(keyed('session7-source-19'), findsOneWidget);
      expect(
        tester.widget<InkWell>(keyed('session7-check-order')).onTap,
        isNull,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ordering checks only full orders, preserves correct slots on retry, and keeps modes independent',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await tap(tester, 'session7-simulate-button');
      for (var slot = 0; slot < 5; slot++) {
        await place(tester, session7Alkali.reversed.toList()[slot], slot);
      }
      await tap(tester, 'session7-check-order');
      expect(sounds, ['wrong.MP3']);
      expect(
        text(tester, 'session7-order-feedback'),
        contains('increases down Group 1'),
      );
      await tap(tester, 'session7-retry-order');
      expect(keyed('session7-placed-19'), findsOneWidget);
      expect(keyed('session7-source-19'), findsNothing);
      for (var slot = 0; slot < 5; slot++) {
        if (slot != 2) {
          await place(tester, session7Alkali[slot], slot);
        }
      }
      await tap(tester, 'session7-check-order');
      expect(
        text(tester, 'session7-order-feedback'),
        contains('Correct order!'),
      );
      expect(
        tester.widget<InkWell>(keyed('session7-check-order')).onTap,
        isNull,
      );
      expect(sounds, ['wrong.MP3', 'success.MP3']);
      await tap(tester, 'session7-sort-family-1');
      for (var slot = 0; slot < 4; slot++) {
        await place(tester, session7Halogens.reversed.toList()[slot], slot);
      }
      await tap(tester, 'session7-check-order');
      expect(
        text(tester, 'session7-order-feedback'),
        contains('I → Br → Cl → F'),
      );
      await tap(tester, 'session7-reset-order');
      expect(keyed('session7-source-53'), findsOneWidget);
      await tap(tester, 'session7-sort-family-0');
      expect(
        text(tester, 'session7-order-feedback'),
        contains('Correct order!'),
      );
      await tap(tester, 'session7-learn-button');
      await tap(tester, 'session7-simulate-button');
      expect(keyed('session7-placed-55'), findsOneWidget);
      expect(text(tester, 'session7-progress'), '1 / 4');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'quiz shuffles answers, scores once, gives colored feedback, retains progress, and replays',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await tap(tester, 'session7-simulate-button');
      await place(tester, 3, 0);
      await tap(tester, 'session7-play-button');
      final positions = <Offset>[];
      for (var index = 0; index < 5; index++) {
        final question = session7Questions[index];
        expect(
          text(tester, 'session7-question-progress'),
          contains('Question ${index + 1} / 5'),
        );
        expect(text(tester, 'session7-question'), question.prompt);
        positions.add(
          tester.getTopLeft(keyed('session7-answer-${question.correct}')),
        );
        for (var answer = 0; answer < 4; answer++) {
          expect(keyed('session7-answer-$answer'), findsOneWidget);
        }
        final answer = index == 0 ? 0 : question.correct;
        await tap(tester, 'session7-answer-$answer');
        expect(
          decoration(
            tester,
            'session7-answer-${question.correct}',
          ).border!.top.color,
          const Color(0xFF43FF96),
        );
        if (index == 0) {
          expect(
            decoration(tester, 'session7-answer-0').border!.top.color,
            const Color(0xFFFF657C).withValues(alpha: .5),
          );
        }
        expect(
          tester.widget<InkWell>(keyed('session7-answer-$answer')).onTap,
          isNull,
        );
        await tap(tester, 'session7-learn-button');
        await tap(tester, 'session7-play-button');
        expect(text(tester, 'session7-score'), 'Score: ${index * 10} / 50');
        await tap(tester, 'session7-next-question');
      }
      expect(positions.toSet().length, greaterThan(1));
      expect(text(tester, 'session7-results'), contains('40 / 50'));
      expect(sounds, ['wrong.MP3', ...List.filled(4, 'success.MP3')]);
      await tap(tester, 'session7-next-question');
      expect(text(tester, 'session7-score'), 'Score: 0 / 50');
      await tap(tester, 'session7-simulate-button');
      expect(keyed('session7-placed-3'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'header and five navigation buttons exactly match Session 3 styling and geometry',
    (tester) async {
      tester.view.physicalSize = const Size(960, 540);
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          home: Session3Screen(
            progress: Session3Progress(),
            soundPlayer: (_) async {},
          ),
        ),
      );
      await tester.pump();
      final reference =
          <
            String,
            ({
              Rect rect,
              Decoration? decoration,
              EdgeInsetsGeometry? padding,
              TextStyle? style,
            })
          >{};
      for (final name in ['overview', 'learn', 'explore', 'simulate', 'play']) {
        final key = keyed('session3-$name-button');
        final container = tester.widget<Container>(
          find.descendant(of: key, matching: find.byType(Container)).first,
        );
        reference[name] = (
          rect: tester.getRect(key),
          decoration: container.decoration,
          padding: container.padding,
          style: tester
              .widget<Text>(
                find.descendant(of: key, matching: find.byType(Text)),
              )
              .style,
        );
      }
      final back = tester.getRect(find.bySemanticsLabel('Back'));
      final home = tester.getRect(find.bySemanticsLabel('Home'));
      await openSession(tester);
      expect(tester.getRect(find.bySemanticsLabel('Back')), back);
      expect(tester.getRect(find.bySemanticsLabel('Home')), home);
      for (final name in reference.keys) {
        final key = keyed('session7-$name-button');
        final container = tester.widget<Container>(
          find.descendant(of: key, matching: find.byType(Container)).first,
        );
        expect(tester.getRect(key), reference[name]!.rect);
        expect(container.decoration, reference[name]!.decoration);
        expect(container.padding, reference[name]!.padding);
        expect(
          tester
              .widget<Text>(
                find.descendant(of: key, matching: find.byType(Text)),
              )
              .style,
          reference[name]!.style,
        );
      }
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
    testWidgets('all five sections fit $size without scrolling or overflow', (
      tester,
    ) async {
      await openSession(tester, size: size);
      final bounds = tester.getRect(keyed('session7-artboard'));
      expect(bounds.width, closeTo(size.width, .01));
      expect(bounds.height, closeTo(size.height, .01));
      for (final mode in ['overview', 'learn', 'explore', 'simulate', 'play']) {
        await tap(tester, 'session7-$mode-button');
        expect(keyed('session7-$mode-activity'), findsOneWidget);
        final content = tester.getRect(keyed('session7-$mode-activity'));
        final buttons = [
          for (final name in [
            'overview',
            'learn',
            'explore',
            'simulate',
            'play',
          ])
            tester.getRect(keyed('session7-$name-button')),
        ];
        for (final button in buttons) {
          expect(button.width, closeTo(buttons.first.width, .01));
          expect(button.height, closeTo(buttons.first.height, .01));
          expect(content.bottom, lessThan(button.top));
          expect(bounds.contains(button.bottomRight), isTrue);
        }
        expect(find.byType(Scrollable), findsNothing);
        expect(tester.takeException(), isNull);
      }
      await tap(tester, 'session7-learn-button');
      for (var trend = 0; trend < 3; trend++) {
        await tap(tester, 'session7-trend-tab-$trend');
        expect(tester.takeException(), isNull);
      }
      await tap(tester, 'session7-simulate-button');
      await tap(tester, 'session7-sort-family-1');
      expect(tester.takeException(), isNull);
    });
  }
}
