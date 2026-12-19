import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myapp/homescreen.dart';
import 'package:myapp/learn.dart';
import 'package:myapp/play.dart';
import 'package:myapp/play_session.dart';

Finder keyed(String key) => find.byKey(ValueKey(key));

Future<List<ElementData>> readElements() async {
  rootBundle.clear();
  final source = await rootBundle.loadString('assets/Learn/elements.json');
  return (jsonDecode(source) as List<dynamic>)
      .map((record) => ElementData.fromJson(record as Map<String, dynamic>))
      .toList();
}

Future<void> openPlay(
  WidgetTester tester, {
  Size size = const Size(844, 390),
  Future<void> Function(String)? play,
}) async {
  rootBundle.clear();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(1.3)),
        child: child!,
      ),
      home: PlayScreen(random: Random(12), soundPlayer: play ?? (_) async {}),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('Home Play navigation, mode selection, and Home button work', (
    tester,
  ) async {
    rootBundle.clear();
    tester.view.physicalSize = const Size(844, 390);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(home: HomeScreen(studentName: 'Alex')),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Play'));
    await tester.pumpAndSettle();
    expect(find.byType(PlayScreen), findsOneWidget);
    await tester.tap(keyed('play-start-atomic'));
    await tester.pumpAndSettle();
    expect(find.text('Atomic Structure · Week 2'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    expect(keyed('play-start-find'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Home'));
    await tester.pumpAndSettle();
    expect(find.byType(PlayScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets(
    'Find the Element gives immediate feedback, scores once, summarizes, and replays',
    (tester) async {
      final elements = await readElements();
      final expected = PlaySession.findElements(elements, random: Random(12));
      final sounds = <String>[];
      await openPlay(tester, play: (file) async => sounds.add(file));
      await tester.tap(keyed('play-start-find'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<OutlinedButton>(keyed('play-next')).onPressed,
        isNull,
      );
      for (var index = 0; index < expected.questions.length; index++) {
        final question = expected.current;
        expect(
          tester.widget<Text>(keyed('play-question-text')).data,
          question.prompt,
        );
        late Finder selected;
        if (question.findElement case final number?) {
          final answer = index == 0 ? (number == 1 ? 2 : 1) : number;
          selected = keyed('play-element-$answer');
          expect(keyed('play-element-118'), findsOneWidget);
          await tester.tap(selected);
          expected.answerElement(answer);
        } else {
          final answer = question.correctIndex;
          selected = keyed('play-choice-$answer');
          for (var choice = 0; choice < 4; choice++) {
            expect(keyed('play-choice-$choice'), findsOneWidget);
          }
          await tester.tap(selected);
          expected.answerChoice(answer);
        }
        await tester.pumpAndSettle();
        expect(keyed('play-element-info'), findsOneWidget);
        expect(
          tester.widget<Text>(keyed('play-score')).data,
          'Score ${expected.score}/160',
        );
        expect(
          tester.widget<Text>(keyed('play-progress')).data,
          'Question ${index + 1}/16',
        );
        expect(
          tester.widget<Text>(keyed('play-feedback')).data,
          startsWith(index == 0 ? 'Not quite.' : 'Correct!'),
        );
        expect(sounds.last, index == 0 ? 'wrong.MP3' : 'success.MP3');
        await tester.tap(selected);
        await tester.pumpAndSettle();
        expect(sounds.length, index + 1);
        expect(
          tester.widget<Text>(keyed('play-score')).data,
          'Score ${expected.score}/160',
        );
        await tester.tap(keyed('play-next'));
        await tester.pumpAndSettle();
        expected.next();
      }
      expect(keyed('play-results'), findsOneWidget);
      expect(find.text('Final score: 150/160'), findsOneWidget);
      expect(find.text('15/16 correct · 94% accuracy'), findsOneWidget);
      expect(find.textContaining('Element names:'), findsOneWidget);
      await tester.tap(keyed('play-replay'));
      await tester.pumpAndSettle();
      expect(find.text('Score 0/160'), findsOneWidget);
      expect(find.text('Question 1/16'), findsOneWidget);
      expect(keyed('play-results'), findsNothing);
    },
  );

  testWidgets(
    'Week 2 includes checked particle-count activities and a final summary',
    (tester) async {
      final expected = PlaySession.atomicStructure(random: Random(12));
      final sounds = <String>[];
      await openPlay(tester, play: (file) async => sounds.add(file));
      await tester.tap(keyed('play-start-atomic'));
      await tester.pumpAndSettle();
      var activity = 0;
      while (!expected.isComplete) {
        final question = expected.current;
        if (question.atom == null) {
          await tester.tap(keyed('play-choice-${question.correctIndex}'));
          expected.answerChoice(question.correctIndex);
        } else {
          expect(
            tester.widget<IconButton>(keyed('play-minus-0')).onPressed,
            isNull,
          );
          if (activity > 0) {
            final particles = question.atom!.particles;
            for (var particle = 0; particle < 3; particle++) {
              for (var count = 0; count < particles[particle]; count++) {
                await tester.tap(keyed('play-plus-$particle'));
              }
            }
            await tester.pumpAndSettle();
            for (var particle = 0; particle < 3; particle++) {
              expect(
                tester.widget<Text>(keyed('play-particle-$particle')).data,
                '${particles[particle]}',
              );
            }
            expected.answerAtom(particles);
          } else {
            expected.answerAtom([0, 0, 0]);
          }
          await tester.tap(keyed('play-check'));
          activity++;
        }
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(keyed('play-score')).data,
          'Score ${expected.score}/120',
        );
        if (question.atom != null) {
          expect(
            tester.widget<OutlinedButton>(keyed('play-check')).onPressed,
            isNull,
          );
          expect(
            tester.widget<Text>(keyed('play-feedback')).data,
            contains('protons'),
          );
        }
        await tester.tap(keyed('play-next'));
        await tester.pumpAndSettle();
        expected.next();
      }
      expect(activity, 3);
      expect(sounds.where((file) => file == 'wrong.MP3'), hasLength(1));
      expect(find.text('Final score: 110/120'), findsOneWidget);
      expect(find.textContaining('Particle counts: 5/6'), findsOneWidget);
      await tester.tap(keyed('play-modes'));
      await tester.pumpAndSettle();
      expect(keyed('play-start-atomic'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('audio failures do not block answering or advancing', (
    tester,
  ) async {
    await openPlay(tester, play: (_) async => throw StateError('No audio'));
    await tester.tap(keyed('play-start-find'));
    await tester.pumpAndSettle();
    await tester.tap(keyed('play-element-8'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(keyed('play-feedback')).data,
      contains('Sound unavailable.'),
    );
    await tester.tap(keyed('play-next'));
    await tester.pumpAndSettle();
    expect(find.text('Question 2/16'), findsOneWidget);
  });

  for (final size in [
    const Size(480, 320),
    const Size(740, 320),
    const Size(844, 390),
    const Size(960, 540),
  ]) {
    testWidgets('all game stages fit $size without scrolling or overlap', (
      tester,
    ) async {
      final elements = await readElements();
      await openPlay(tester, size: size);
      void checkBounds() {
        final screen = tester.getRect(keyed('play-artboard'));
        expect(screen.size.width, closeTo(size.width, 0.01));
        expect(screen.size.height, closeTo(size.height, 0.01));
        expect(find.byType(Scrollable), findsNothing);
        expect(tester.takeException(), isNull);
      }

      checkBounds();
      for (final mode in PlayMode.values) {
        await tester.tap(
          keyed(
            mode == PlayMode.findElement
                ? 'play-start-find'
                : 'play-start-atomic',
          ),
        );
        await tester.pumpAndSettle();
        final expected = mode == PlayMode.findElement
            ? PlaySession.findElements(elements, random: Random(12))
            : PlaySession.atomicStructure();
        while (!expected.isComplete) {
          checkBounds();
          final question = tester.getRect(keyed('play-question-text'));
          final feedback = tester.getRect(keyed('play-feedback-panel'));
          expect(question.bottom, lessThan(feedback.top));
          if (expected.current.findElement != null) {
            final table = tester.getRect(keyed('play-periodic-table'));
            expect(table.overlaps(feedback), isFalse);
            for (var number = 1; number <= 118; number++) {
              final tile = keyed('play-element-$number');
              final rect = tester.getRect(tile);
              expect(rect.width, closeTo(rect.height, 0.01));
              expect(table.contains(rect.topLeft), isTrue);
              expect(table.contains(rect.bottomRight), isTrue);
              expect(tile.hitTestable(), findsOneWidget);
            }
            await tester.tap(keyed('play-element-1'));
            expected.answerElement(1);
          } else if (expected.current.atom == null) {
            for (var choice = 0; choice < 4; choice++) {
              final rect = tester.getRect(keyed('play-choice-$choice'));
              expect(rect.overlaps(question), isFalse);
              expect(rect.overlaps(feedback), isFalse);
              expect(
                keyed('play-choice-$choice').hitTestable(),
                findsOneWidget,
              );
            }
            await tester.tap(keyed('play-choice-0'));
            expected.answerChoice(0);
          } else {
            expect(keyed('play-check').hitTestable(), findsOneWidget);
            await tester.tap(keyed('play-check'));
            expected.answerAtom([0, 0, 0]);
          }
          await tester.pumpAndSettle();
          checkBounds();
          await tester.tap(keyed('play-next'));
          await tester.pumpAndSettle();
          expected.next();
        }
        checkBounds();
        final results = tester.getRect(keyed('play-results'));
        final screen = tester.getRect(keyed('play-artboard'));
        expect(screen.contains(results.topLeft), isTrue);
        expect(screen.contains(results.bottomRight), isTrue);
        await tester.tap(keyed('play-modes'));
        await tester.pumpAndSettle();
      }
    });
  }
}
