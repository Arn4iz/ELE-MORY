import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/periodic_table_layout.dart';
import 'package:myapp/session3.dart';
import 'package:myapp/session8.dart';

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
      home: Session8Screen(
        random: Random(42),
        soundPlayer: (file) async {
          sounds?.add(file);
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> fill(
  WidgetTester tester,
  Session8Element element, {
  Session8Field? wrongField,
}) async {
  for (final field in session8BuildFields) {
    await tap(tester, 'session8-field-${field.name}');
    final value = field == wrongField
        ? (field == Session8Field.period ? 'Period 1' : 'Group 18')
        : element.value(field);
    await tap(tester, 'session8-draft-choice-$value');
  }
}

Session8Element playingElement(WidgetTester tester) =>
    session8Elements.singleWhere(
      (element) => text(
        tester,
        'session8-clues',
      ).startsWith('${element.number} protons'),
    );

void main() {
  test('eight complete concepts and accurate neutral atoms, positions, and choice sets', () {
    expect(session8Lessons.length, 8);
    expect(session8Lessons[0].example, contains('carbon-12'));
    for (final lesson in session8Lessons) {
      expect([
        lesson.term,
        lesson.definition,
        lesson.example,
        lesson.importance,
      ], everyElement(isNotEmpty));
    }
    for (final element in session8Elements) {
      expect(element.shells.reduce((a, b) => a + b), element.number);
      expect(
        PeriodicTableLayout.atomicNumberAt(
          element.period - 1,
          element.group - 1,
        ),
        element.number,
      );
      for (final field in Session8Field.values) {
        final choices = session8Choices(element, field, Random(42));
        expect(choices.length, 4);
        expect(choices.toSet().length, 4);
        expect(
          choices.where((choice) => choice == element.value(field)).length,
          1,
        );
        expect(element.explain(field), isNotEmpty);
      }
    }
    final chlorine = session8Elements.first;
    expect(
      [
        chlorine.name,
        chlorine.symbol,
        chlorine.arrangement,
        chlorine.valence,
        chlorine.period,
        chlorine.group,
        chlorine.family,
        chlorine.reactivity,
      ],
      [
        'Chlorine',
        'Cl',
        '2–8–7',
        7,
        3,
        17,
        'Halogens',
        'Relatively reactive nonmetal',
      ],
    );
  });

  test('card validation waits for all fields; retry keeps correct entries and reset is local', () {
    final build = Session8Build(session8Elements.first, session8BuildFields);
    final independent = Session8Build(session8Elements[1], session8BuildFields);
    expect(build.check(), isNull);
    for (final field in build.fields) {
      build.select(field, build.element.value(field));
    }
    build.select(Session8Field.period, 'Period 1');
    expect(build.check(), isFalse);
    expect(build.check(), isNull);
    build.select(Session8Field.period, 'Period 3');
    expect(build.answers[Session8Field.period], 'Period 1');
    build.retry();
    expect(build.answers.length, 5);
    expect(build.answers[Session8Field.element], 'Chlorine');
    expect(build.answers.containsKey(Session8Field.period), isFalse);
    expect(build.currentField, 2);
    build.select(Session8Field.period, 'Period 3');
    expect(build.check(), isTrue);
    expect(build.correct, isTrue);
    build.retry();
    expect(build.correct, isTrue);
    independent.select(Session8Field.element, 'Sodium');
    build.reset();
    expect(build.answers, isEmpty);
    expect(independent.answers[Session8Field.element], 'Sodium');
    expect(
      () => build.select(Session8Field.reactivity, 'Anything'),
      throwsArgumentError,
    );
  });

  testWidgets(
    'connection-map nodes review all terms; eight lessons mark their own progress',
    (tester) async {
      await openSession(tester);
      expect(
        find.textContaining(
          'Explain how atomic structure and chemical properties',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Analyze the periodic table'), findsOneWidget);
      expect(
        find.textContaining('Appreciate the periodic table'),
        findsOneWidget,
      );
      await tap(tester, 'session8-learn-button');
      for (var index = 0; index < 8; index++) {
        await tap(tester, 'session8-map-$index');
        expect(
          text(tester, 'session8-lesson-title'),
          contains(session8Lessons[index].term),
        );
        expect(
          text(tester, 'session8-definition'),
          'Definition: ${session8Lessons[index].definition}',
        );
        expect(
          find.text('Real-life example: ${session8Lessons[index].example}'),
          findsOneWidget,
        );
        expect(
          find.text('Why it matters: ${session8Lessons[index].importance}'),
          findsOneWidget,
        );
      }
      expect(text(tester, 'session8-progress'), '0 / 4');
      await tap(tester, 'session8-map-0');
      expect(
        tester.widget<InkWell>(keyed('session8-lesson-previous')).onTap,
        isNull,
      );
      for (var index = 0; index < 8; index++) {
        await tap(tester, 'session8-lesson-next');
      }
      expect(keyed('session8-explore-activity'), findsOneWidget);
      expect(text(tester, 'session8-progress'), '1 / 4');
      await tap(tester, 'session8-learn-button');
      expect(text(tester, 'session8-lesson-title'), contains('8 / 8'));
      await tap(tester, 'session8-lesson-previous');
      expect(text(tester, 'session8-lesson-title'), contains('Reactivity'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Explore identifies all six Chlorine properties with feedback and independent unknowns',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await tap(tester, 'session8-explore-button');
      expect(text(tester, 'session8-clues'), contains('Atomic number: 17'));
      expect(text(tester, 'session8-clues'), contains('2–8–7'));
      final firstWrong = find.byWidgetPredicate(
        (widget) =>
            widget is InkWell &&
            widget.key is ValueKey<String> &&
            (widget.key! as ValueKey<String>).value.startsWith(
              'session8-explore-choice-',
            ) &&
            widget.key != const ValueKey('session8-explore-choice-Chlorine'),
      );
      await tester.tap(firstWrong.first);
      await tester.pumpAndSettle();
      expect(text(tester, 'session8-explore-feedback'), contains('Try again.'));
      expect(
        tester.widget<InkWell>(keyed('session8-explore-next')).onTap,
        isNull,
      );
      final chlorine = session8Elements.first;
      for (var step = 0; step < session8ExploreFields.length; step++) {
        final field = session8ExploreFields[step];
        expect(
          text(tester, 'session8-explore-progress'),
          contains('Field ${step + 1} / 6'),
        );
        await tap(tester, 'session8-explore-choice-${chlorine.value(field)}');
        expect(
          text(tester, 'session8-explore-feedback'),
          contains(chlorine.explain(field)),
        );
        await tap(tester, 'session8-simulate-button');
        expect(text(tester, 'session8-draft-progress'), contains('0 / 6'));
        await tap(tester, 'session8-explore-button');
        expect(
          tester
              .widget<InkWell>(
                keyed('session8-explore-choice-${chlorine.value(field)}'),
              )
              .onTap,
          isNull,
        );
        await tap(tester, 'session8-explore-next');
      }
      expect(
        text(tester, 'session8-completed-identity'),
        'Chlorine (Cl)\nAtomic Number: 17',
      );
      expect(find.text('Period: 3 · Group: 17'), findsOneWidget);
      expect(find.text('Family: Halogens'), findsOneWidget);
      expect(find.text('Valence Electrons: 7'), findsOneWidget);
      expect(
        text(tester, 'session8-connections'),
        contains('17 protons → Chlorine (Cl)'),
      );
      expect(sounds, ['wrong.MP3', ...List.filled(6, 'success.MP3')]);
      await tap(tester, 'session8-explore-next');
      expect(text(tester, 'session8-clues'), contains('Atomic number: 11'));
      await tap(tester, 'session8-explore-choice-Sodium');
      await tap(tester, 'session8-explore-previous');
      expect(text(tester, 'session8-explore-progress'), contains('Unknown 2'));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Simulate checks complete cards, retains correct fields on retry, and advances locally',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await tap(tester, 'session8-simulate-button');
      expect(
        text(tester, 'session8-clues'),
        '17 protons\n7 valence electrons\nGroup 17 · Period 3',
      );
      expect(
        tester.widget<InkWell>(keyed('session8-check-card')).onTap,
        isNull,
      );
      await fill(
        tester,
        session8Elements.first,
        wrongField: Session8Field.period,
      );
      expect(sounds, isEmpty);
      await tap(tester, 'session8-check-card');
      expect(sounds, ['wrong.MP3']);
      expect(text(tester, 'session8-value-period'), 'Period 1 → Period 3');
      await tap(tester, 'session8-retry-card');
      expect(text(tester, 'session8-draft-progress'), contains('5 / 6'));
      expect(text(tester, 'session8-value-family'), 'Halogens');
      expect(text(tester, 'session8-value-period'), 'Tap to choose');
      await tap(tester, 'session8-draft-choice-Period 3');
      await tap(tester, 'session8-check-card');
      expect(sounds, ['wrong.MP3', 'success.MP3']);
      expect(text(tester, 'session8-card-result'), contains('Chlorine (Cl)'));
      expect(
        tester.widget<InkWell>(keyed('session8-check-card')).onTap,
        isNull,
      );
      await tap(tester, 'session8-next-element');
      expect(text(tester, 'session8-clues'), contains('11 protons'));
      expect(text(tester, 'session8-draft-progress'), contains('0 / 6'));
      await tap(tester, 'session8-draft-choice-Sodium');
      await tap(tester, 'session8-play-button');
      await tap(tester, 'session8-simulate-button');
      expect(text(tester, 'session8-value-element'), 'Sodium');
      await tap(tester, 'session8-reset-card');
      expect(text(tester, 'session8-value-element'), 'Tap to choose');
      expect(text(tester, 'session8-progress'), '1 / 4');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'Play builds five randomized identities, scores once, shows results, and replays independently',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await tap(tester, 'session8-simulate-button');
      await tap(tester, 'session8-draft-choice-Chlorine');
      await tap(tester, 'session8-play-button');
      final numbers = <int>[];
      final positions = <Offset>[];
      for (var question = 0; question < 5; question++) {
        final element = playingElement(tester);
        numbers.add(element.number);
        expect(
          text(tester, 'session8-question-progress'),
          contains('Element ${question + 1} / 5'),
        );
        expect(
          tester.widget<InkWell>(keyed('session8-check-card')).onTap,
          isNull,
        );
        positions.add(
          tester.getTopLeft(keyed('session8-draft-choice-${element.name}')),
        );
        await fill(
          tester,
          element,
          wrongField: question == 0 ? Session8Field.period : null,
        );
        await tap(tester, 'session8-check-card');
        expect(
          tester.widget<InkWell>(keyed('session8-check-card')).onTap,
          isNull,
        );
        expect(text(tester, 'session8-score'), 'Score: ${question * 10} / 50');
        if (question == 0) {
          final row = tester.widget<Container>(
            find
                .descendant(
                  of: keyed('session8-field-period'),
                  matching: find.byType(Container),
                )
                .first,
          );
          expect(
            (row.decoration! as BoxDecoration).border!.top.color,
            const Color(0xFFFF657C),
          );
          await tap(tester, 'session8-field-period');
          expect(
            text(tester, 'session8-draft-prompt'),
            'Correct period: Period ${element.period}',
          );
        }
        await tap(tester, 'session8-explore-button');
        await tap(tester, 'session8-play-button');
        expect(text(tester, 'session8-score'), 'Score: ${question * 10} / 50');
        await tap(tester, 'session8-next-question');
      }
      expect(numbers.toSet().length, 5);
      expect(
        numbers,
        isNot(session8Elements.map((element) => element.number).toList()),
      );
      expect(positions.toSet().length, greaterThan(1));
      expect(text(tester, 'session8-results'), contains('40 / 50'));
      expect(sounds, ['wrong.MP3', ...List.filled(4, 'success.MP3')]);
      await tap(tester, 'session8-play-again');
      expect(text(tester, 'session8-score'), 'Score: 0 / 50');
      expect(text(tester, 'session8-draft-progress'), contains('0 / 6'));
      await tap(tester, 'session8-simulate-button');
      expect(text(tester, 'session8-value-element'), 'Chlorine');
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
        final key = keyed('session8-$name-button');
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
      final bounds = tester.getRect(keyed('session8-artboard'));
      expect(bounds.width, closeTo(size.width, .01));
      expect(bounds.height, closeTo(size.height, .01));
      for (final mode in ['overview', 'learn', 'explore', 'simulate', 'play']) {
        await tap(tester, 'session8-$mode-button');
        expect(keyed('session8-$mode-activity'), findsOneWidget);
        final content = tester.getRect(keyed('session8-$mode-activity'));
        final buttons = [
          for (final name in [
            'overview',
            'learn',
            'explore',
            'simulate',
            'play',
          ])
            tester.getRect(keyed('session8-$name-button')),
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
      await tap(tester, 'session8-learn-button');
      await tap(tester, 'session8-map-7');
      expect(tester.takeException(), isNull);
      await tap(tester, 'session8-play-button');
      final element = playingElement(tester);
      await fill(tester, element, wrongField: Session8Field.period);
      await tap(tester, 'session8-check-card');
      await tap(tester, 'session8-field-family');
      expect(tester.takeException(), isNull);
    });
  }
}
