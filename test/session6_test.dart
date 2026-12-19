import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/periodic_table_layout.dart';
import 'package:myapp/session3.dart';
import 'package:myapp/session6.dart';

Finder keyed(String key) => find.byKey(ValueKey(key));
String text(WidgetTester tester, String key) =>
    tester.widget<Text>(keyed(key)).data!;
Session6Element element(int number) =>
    session6Elements.singleWhere((element) => element.number == number);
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
      home: Session6Screen(
        random: Random(42),
        soundPlayer: (file) async {
          sounds?.add(file);
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  test('all twelve topics are populated and example positions match the shared table', () {
    expect(session6Topics.length, 12);
    for (final topic in session6Topics) {
      expect([
        topic.definition,
        topic.example,
        topic.importance,
        topic.properties,
        topic.location,
      ], everyElement(isNotEmpty));
    }
    expect(session6Topics.take(9).map((topic) => topic.name), [
      'Alkali Metals',
      'Alkaline Earth Metals',
      'Transition Metals',
      'Halogens',
      'Noble Gases',
      'Boron Family',
      'Carbon Family',
      'Nitrogen Family',
      'Oxygen Family',
    ]);
    for (final value in session6Elements) {
      expect(
        PeriodicTableLayout.atomicNumberAt(value.period - 1, value.group - 1),
        value.number,
      );
    }
    expect(session6Members(3).map((value) => value.symbol), [
      'F',
      'Cl',
      'Br',
      'I',
    ]);
    expect(session6Members(0).any((value) => value.symbol == 'H'), isFalse);
    expect(element(1).family, isNull);
    expect(element(1).category, Session6Category.nonmetal);
    expect(session6Members(6), contains(element(14)));
    expect(session6Members(11), contains(element(14)));
    expect(session6Members(9), contains(element(29)));
    expect(session6Members(10), contains(element(1)));
    expect(() => session6Members(12), throwsRangeError);
  });

  testWidgets(
    'overview objectives and all twelve individual lessons remain available',
    (tester) async {
      await openSession(tester);
      expect(
        find.textContaining('Identify the major element families'),
        findsOneWidget,
      );
      expect(
        find.textContaining(
          'Classify elements into their appropriate families',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Value the usefulness'), findsOneWidget);
      await tap(tester, 'session6-learn-button');
      expect(
        tester.widget<InkWell>(keyed('session6-lesson-previous')).onTap,
        isNull,
      );
      for (var index = 0; index < 12; index++) {
        expect(
          text(tester, 'session6-lesson-title'),
          contains('${index + 1} / 12'),
        );
        expect(
          text(tester, 'session6-definition'),
          'Definition: ${session6Topics[index].definition}',
        );
        expect(
          find.text('Real-life example: ${session6Topics[index].example}'),
          findsOneWidget,
        );
        expect(
          find.text('Why it matters: ${session6Topics[index].importance}'),
          findsOneWidget,
        );
        await tap(tester, 'session6-lesson-next');
      }
      expect(keyed('session6-explore-activity'), findsOneWidget);
      expect(text(tester, 'session6-progress'), '1 / 4');
      await tap(tester, 'session6-learn-button');
      expect(text(tester, 'session6-lesson-title'), contains('Metalloids'));
      await tap(tester, 'session6-lesson-previous');
      expect(text(tester, 'session6-lesson-title'), contains('Nonmetals'));
      await tap(tester, 'session6-topic-0');
      expect(text(tester, 'session6-definition'), contains('except Hydrogen'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'family explorer compares properties and locations and distinguishes categories',
    (tester) async {
      await openSession(tester);
      await tap(tester, 'session6-explore-button');
      for (final number in [9, 17, 35, 53]) {
        expect(keyed('session6-member-$number'), findsOneWidget);
      }
      await tap(tester, 'session6-comparison-0');
      await tap(tester, 'session6-member-35');
      expect(text(tester, 'session6-element-name-0'), 'Bromine (Br)');
      expect(text(tester, 'session6-location-0'), 'Z 35 · Period 4 · Group 17');
      expect(text(tester, 'session6-property-0'), contains('Reactive liquid'));
      expect(
        text(tester, 'session6-comparison-feedback'),
        contains('Both belong to Halogens'),
      );
      for (var topic = 0; topic < 12; topic++) {
        await tap(tester, 'session6-topic-$topic');
        expect(
          text(tester, 'session6-selected-topic'),
          session6Topics[topic].name,
        );
        expect(
          keyed('session6-member-${session6Members(topic).first.number}'),
          findsOneWidget,
        );
      }
      await tap(tester, 'session6-topic-0');
      await tap(tester, 'session6-members-next');
      expect(keyed('session6-member-55'), findsOneWidget);
      await tap(tester, 'session6-comparison-1');
      await tap(tester, 'session6-member-55');
      expect(text(tester, 'session6-element-name-1'), 'Cesium (Cs)');
      await tap(tester, 'session6-members-previous');
      await tap(tester, 'session6-topic-6');
      await tap(tester, 'session6-comparison-0');
      await tap(tester, 'session6-member-14');
      expect(text(tester, 'session6-element-name-0'), 'Silicon (Si)');
      await tap(tester, 'session6-topic-11');
      expect(find.textContaining('Carbon Family · Metalloid'), findsOneWidget);
      await tap(tester, 'session6-topic-10');
      expect(text(tester, 'session6-element-name-0'), 'Hydrogen (H)');
      expect(
        text(tester, 'session6-property-0'),
        contains('not an alkali metal'),
      );
      await tap(tester, 'session6-learn-button');
      await tap(tester, 'session6-explore-button');
      expect(text(tester, 'session6-element-name-0'), 'Hydrogen (H)');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'sort validates every drop, names the correct family, and retains correct placements',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await tap(tester, 'session6-simulate-button');
      Future<void> drag(int number, int family) async {
        final start = tester.getCenter(keyed('session6-card-$number'));
        await tester.dragFrom(
          start,
          tester.getCenter(keyed('session6-target-$family')) - start,
        );
        await tester.pumpAndSettle();
      }

      for (final number in [11, 17, 12, 10, 19]) {
        expect(keyed('session6-card-$number'), findsOneWidget);
      }
      await drag(11, 3);
      expect(
        text(tester, 'session6-sort-feedback'),
        '✗ Try again. Na → Alkali Metals (Group 1).',
      );
      expect(keyed('session6-card-11'), findsOneWidget);
      await drag(11, 0);
      expect(
        text(tester, 'session6-sort-feedback'),
        '✓ Correct! Na → Alkali Metals (Group 1).',
      );
      expect(keyed('session6-card-11'), findsNothing);
      await drag(17, 1);
      expect(
        text(tester, 'session6-sort-feedback'),
        contains('Halogens (Group 17)'),
      );
      expect(keyed('session6-card-11'), findsNothing);
      for (final number in [17, 12, 10, 19]) {
        await tap(tester, 'session6-card-$number');
        expect(
          text(tester, 'session6-sort-clue'),
          contains('Group ${element(number).group}'),
        );
        await tap(tester, 'session6-target-${element(number).family}');
        expect(keyed('session6-card-$number'), findsNothing);
        expect(
          text(tester, 'session6-sort-feedback'),
          contains(element(number).familyName),
        );
      }
      expect(text(tester, 'session6-sort-progress'), startsWith('5 / 5'));
      expect(sounds, [
        'wrong.MP3',
        'success.MP3',
        'wrong.MP3',
        ...List.filled(4, 'success.MP3'),
      ]);
      await tap(tester, 'session6-explore-button');
      await tap(tester, 'session6-simulate-button');
      expect(text(tester, 'session6-sort-progress'), startsWith('5 / 5'));
      await tap(tester, 'session6-sort-retry');
      expect(text(tester, 'session6-sort-progress'), startsWith('0 / 5'));
      for (final number in [11, 17, 12, 10, 19]) {
        expect(keyed('session6-card-$number'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'random practice uses unique unambiguous elements across families and keeps other progress',
    (tester) async {
      await openSession(tester);
      await tap(tester, 'session6-learn-button');
      await tap(tester, 'session6-lesson-next');
      await tap(tester, 'session6-simulate-button');
      await tap(tester, 'session6-random-set');
      final cards = tester
          .widgetList<Draggable<int>>(find.byType(Draggable<int>))
          .map((card) => card.data!)
          .toList();
      expect(cards.length, 5);
      expect(cards.toSet().length, 5);
      expect(cards.map((number) => element(number).family).toSet().length, 5);
      for (final number in cards) {
        expect(element(number).family, isNotNull);
        await tap(tester, 'session6-card-$number');
        await tap(tester, 'session6-target-${element(number).family}');
      }
      expect(text(tester, 'session6-sort-progress'), startsWith('5 / 5'));
      await tap(tester, 'session6-learn-button');
      expect(text(tester, 'session6-lesson-title'), contains('2 / 12'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Family Match scores once, colors feedback, and awards a persistent Family Expert badge',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await tap(tester, 'session6-simulate-button');
      await tap(tester, 'session6-card-11');
      await tap(tester, 'session6-target-0');
      await tap(tester, 'session6-play-button');
      expect(keyed('session6-badge'), findsNothing);
      final positions = <Offset>[];
      for (var index = 0; index < 5; index++) {
        final question = session6Questions[index];
        expect(text(tester, 'session6-question'), question.prompt);
        expect(
          text(tester, 'session6-question-progress'),
          contains('${index + 1} / 5'),
        );
        expect(
          text(tester, 'session6-question-clue'),
          'Clue: ${question.clue}',
        );
        positions.add(tester.getCenter(keyed('session6-answer-3')));
        final chosen = index == 0 ? 0 : question.correct;
        await tap(tester, 'session6-answer-$chosen');
        expect(text(tester, 'session6-score'), 'Score: ${index * 10} / 50');
        final answer = tester.widget<Container>(
          find
              .descendant(
                of: keyed('session6-answer-${question.correct}'),
                matching: find.byType(Container),
              )
              .first,
        );
        expect(
          ((answer.decoration as BoxDecoration).border! as Border).top.color,
          const Color(0xFF43FF96),
        );
        if (index == 0) {
          final wrong = tester.widget<Container>(
            find
                .descendant(
                  of: keyed('session6-answer-$chosen'),
                  matching: find.byType(Container),
                )
                .first,
          );
          expect(
            ((wrong.decoration as BoxDecoration).border! as Border).top.color,
            const Color(0xFFFF657C).withValues(alpha: .5),
          );
          await tap(tester, 'session6-explore-button');
          await tap(tester, 'session6-play-button');
          expect(text(tester, 'session6-score'), 'Score: 0 / 50');
        }
        final count = sounds.length;
        await tap(tester, 'session6-answer-$chosen');
        expect(sounds.length, count);
        await tap(tester, 'session6-next-question');
      }
      expect(positions.toSet().length, greaterThan(1));
      expect(text(tester, 'session6-results'), contains('40 / 50'));
      expect(text(tester, 'session6-badge'), 'FAMILY EXPERT');
      expect(sounds.skip(1), ['wrong.MP3', ...List.filled(4, 'success.MP3')]);
      await tap(tester, 'session6-next-question');
      expect(text(tester, 'session6-score'), 'Score: 0 / 50');
      expect(keyed('session6-badge'), findsOneWidget);
      await tap(tester, 'session6-simulate-button');
      expect(keyed('session6-card-11'), findsNothing);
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
        final key = keyed('session6-$name-button');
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
      final bounds = tester.getRect(keyed('session6-artboard'));
      expect(bounds.width, closeTo(size.width, .01));
      expect(bounds.height, closeTo(size.height, .01));
      for (final mode in ['overview', 'learn', 'explore', 'simulate', 'play']) {
        await tap(tester, 'session6-$mode-button');
        expect(keyed('session6-$mode-activity'), findsOneWidget);
        final content = tester.getRect(keyed('session6-$mode-activity'));
        final buttons = [
          for (final name in [
            'overview',
            'learn',
            'explore',
            'simulate',
            'play',
          ])
            tester.getRect(keyed('session6-$name-button')),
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
      await tap(tester, 'session6-explore-button');
      for (final topic in [1, 2, 6, 9, 10, 11]) {
        await tap(tester, 'session6-topic-$topic');
        expect(tester.takeException(), isNull);
      }
    });
  }
}
