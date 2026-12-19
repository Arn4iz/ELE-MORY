import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/learn.dart';
import 'package:myapp/play_session.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<ElementData> elements;
  setUpAll(() async {
    final source = await rootBundle.loadString('assets/Learn/elements.json');
    elements = (jsonDecode(source) as List<dynamic>)
        .map((record) => ElementData.fromJson(record as Map<String, dynamic>))
        .toList();
  });

  test(
    'Find the Element covers names, symbols, and numbers with unique choices',
    () {
      final session = PlaySession.findElements(elements, random: Random(5));
      expect(session.questions, hasLength(16));
      expect(
        session.questions.map((question) => question.prompt),
        everyElement(isNot(matches(RegExp(r'\([A-Z][a-z]{0,2}\)')))),
      );
      final counts = <String, int>{};
      final finds = session.questions
          .where((q) => q.findElement != null)
          .toList();
      expect(finds, hasLength(4));
      expect(finds.first.findElement, 8);
      expect(finds.map((q) => q.findElement).toSet(), hasLength(4));
      for (final question in session.questions.where(
        (q) => q.findElement == null,
      )) {
        expect(question.choices, hasLength(4));
        expect(question.choices.toSet(), hasLength(4));
        expect(question.correctIndex, inInclusiveRange(0, 3));
        expect(question.atom, isNull);
        counts.update(question.topic, (value) => value + 1, ifAbsent: () => 1);
        final answer = question.choices[question.correctIndex];
        final matching = elements
            .where(
              (element) => switch (question.topic) {
                'Element names' => element.name == answer,
                'Chemical symbols' => element.symbol == answer,
                _ => '${element.number}' == answer,
              },
            )
            .single;
        expect(question.explanation, contains(matching.name));
        expect(question.explanation, contains(matching.symbol));
        expect(question.explanation, contains('${matching.number}'));
      }
      expect(counts.values, everyElement(4));
    },
  );

  test('answers cannot be skipped or scored twice and summary totals stay accurate', () {
    final session = PlaySession.findElements(elements, random: Random(3));
    expect(session.next(), isFalse);
    expect(session.answerChoice(-1), isNull);
    expect(session.answerChoice(4), isNull);
    expect(session.answerAtom([1, 1, 1]), isNull);
    for (var index = 0; index < session.questions.length; index++) {
      final correct = index.isEven;
      final target = session.current.findElement;
      if (target != null) {
        expect(session.answerElement(0), isNull);
        expect(session.answerElement(119), isNull);
        expect(session.answerChoice(0), isNull);
        expect(
          session.answerElement(
            correct
                ? target
                : target == 1
                ? 2
                : 1,
          ),
          correct,
        );
      } else {
        final answer = correct
            ? session.current.correctIndex
            : (session.current.correctIndex + 1) % 4;
        expect(session.answerElement(8), isNull);
        expect(session.answerChoice(answer), correct);
      }
      final score = session.score;
      expect(session.answerChoice(session.current.correctIndex), isNull);
      expect(session.answerElement(8), isNull);
      expect(session.score, score);
      expect(session.next(), isTrue);
    }
    expect(session.isComplete, isTrue);
    expect(session.score, 80);
    expect(session.correctCount, 8);
    expect(session.maxScore, 160);
    expect(session.answerChoice(0), isNull);
    expect(session.next(), isFalse);
    expect(
      session.topicResults.values.fold(0, (sum, result) => sum + result.$1),
      8,
    );
    expect(
      session.topicResults.values.fold(0, (sum, result) => sum + result.$2),
      16,
    );
  });

  test('Week 2 teaches atom parts, neutral counts, and element properties', () {
    final session = PlaySession.atomicStructure(random: Random(4));
    expect(session.questions, hasLength(12));
    final expectedAnswers = [
      'Protons and neutrons',
      'Electron',
      'No electric charge',
      '8',
      '12',
      '13',
      'Element identity',
      'Electrons',
      'Neutrons',
    ];
    final choices = session.questions
        .where((question) => question.atom == null)
        .toList();
    expect(
      choices.map((question) => question.choices[question.correctIndex]),
      expectedAnswers,
    );
    expect(
      choices.every((question) => question.choices.toSet().length == 4),
      isTrue,
    );
    final activities = session.questions
        .where((question) => question.atom != null)
        .toList();
    expect(activities.map((question) => question.atom!.particles), [
      [6, 6, 6],
      [8, 10, 8],
      [11, 12, 11],
    ]);
    expect(
      activities.every((question) => question.prompt.contains('Mass number:')),
      isTrue,
    );
  });

  test(
    'atomic activities validate all three counts and reset with a new session',
    () {
      final session = PlaySession.atomicStructure();
      while (!session.isComplete) {
        final question = session.current;
        if (question.atom == null) {
          expect(session.answerChoice(question.correctIndex), isTrue);
        } else {
          expect(session.answerChoice(0), isNull);
          expect(session.answerAtom([-1, 0, 0]), isNull);
          expect(session.answerAtom([6, 6]), isNull);
          expect(session.answerAtom(question.atom!.particles), isTrue);
          expect(session.answerAtom(question.atom!.particles), isNull);
        }
        session.next();
      }
      expect(session.score, 120);
      expect(session.topicResults, {
        'Atom basics': (3, 3),
        'Particle counts': (6, 6),
        'Element properties': (3, 3),
      });
      final replay = PlaySession.atomicStructure();
      expect(replay.score, 0);
      expect(replay.index, 0);
      expect(replay.isAnswered, isFalse);
    },
  );
}
