import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/session3.dart';

Finder keyed(String value) => find.byKey(ValueKey(value));
String text(WidgetTester tester, String key) =>
    tester.widget<Text>(keyed(key)).data!;

Future<void> openSession(
  WidgetTester tester, {
  Size size = const Size(960, 540),
  Session3Progress? progress,
  List<String>? sounds,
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
      home: Session3Screen(
        progress: progress ?? Session3Progress(),
        soundPlayer: (file) async {
          sounds?.add(file);
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> mode(WidgetTester tester, String name) async {
  await tester.tap(keyed('session3-$name-button'));
  await tester.pumpAndSettle();
}

void main() {
  test('periods and neutral shell counts cover all 118 elements', () {
    for (var number = 1; number <= 118; number++) {
      final shells = session3Shells(number);
      expect(shells.reduce((a, b) => a + b), number);
      expect(shells.length, number == 46 ? 4 : session3Period(number));
    }
    expect(session3Shells(11), [2, 8, 1]);
    expect(session3Shells(8), [2, 6]);
    expect(session3Shells(12), [2, 8, 2]);
    expect(session3Shells(19), [2, 8, 8, 1]);
    expect(session3Shells(20), [2, 8, 8, 2]);
    expect(session3Shells(46), [2, 8, 18, 18]);
    expect(() => session3Period(0), throwsRangeError);
    expect(() => session3Shells(119), throwsRangeError);
  });

  testWidgets('learning concepts and comparisons track their own completion', (
    tester,
  ) async {
    final progress = Session3Progress();
    await openSession(tester, progress: progress);
    await mode(tester, 'learn');
    for (final title in [
      'Period',
      'Energy Level',
      'Electron Shell',
      'Electron Arrangement',
    ]) {
      expect(text(tester, 'session3-lesson-title'), contains(title));
      await tester.tap(keyed('session3-lesson-next'));
      await tester.pumpAndSettle();
    }
    expect(progress.readLessons.length, 4);
    expect(progress.compared, isFalse);
    await tester.tap(keyed('session3-comparison-0'));
    await tester.tap(keyed('session3-element-19'));
    await tester.pumpAndSettle();
    expect(text(tester, 'session3-comparison-period-0'), 'Period 4');
    expect(text(tester, 'session3-arrangement-0'), '2–8–8–1');
    expect(progress.compared, isTrue);
    expect(progress.placed, isEmpty);
    expect(progress.answers, isEmpty);
    await tester.tap(keyed('session3-comparison-1'));
    await tester.tap(keyed('session3-element-46'));
    await tester.pumpAndSettle();
    expect(text(tester, 'session3-comparison-period-1'), 'Period 5');
    expect(find.textContaining('Palladium is an exception'), findsOneWidget);
    await tester.tap(keyed('session3-element-118'));
    await tester.pumpAndSettle();
    expect(find.text('Predicted arrangement'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('drag and tap placements preserve correct work after mistakes', (
    tester,
  ) async {
    final progress = Session3Progress();
    final sounds = <String>[];
    await openSession(tester, progress: progress, sounds: sounds);
    await mode(tester, 'simulate');
    final start = tester.getCenter(keyed('session3-card-12'));
    await tester.dragFrom(
      start,
      tester.getCenter(keyed('session3-zone-3')) - start,
    );
    await tester.pumpAndSettle();
    expect(progress.placed, {12});
    await tester.tap(keyed('session3-card-3'));
    await tester.tap(keyed('session3-zone-7'));
    await tester.pumpAndSettle();
    expect(progress.placed, {12});
    expect(
      text(tester, 'session3-placement-feedback'),
      startsWith('Try again.'),
    );
    await tester.tap(keyed('session3-zone-2'));
    await tester.pumpAndSettle();
    for (final entry in [(11, 3), (19, 4), (20, 4)]) {
      await tester.tap(keyed('session3-card-${entry.$1}'));
      await tester.tap(keyed('session3-zone-${entry.$2}'));
      await tester.pumpAndSettle();
    }
    expect(progress.placed, {12, 3, 11, 19, 20});
    expect(sounds, [
      'correct.MP3',
      'wrong.MP3',
      ...List.filled(4, 'correct.MP3'),
    ]);
    await mode(tester, 'learn');
    await mode(tester, 'simulate');
    expect(progress.placed.length, 5);
    expect(text(tester, 'session3-placement-feedback'), contains('All 5'));
    await tester.tap(keyed('session3-reset-placements'));
    await tester.pumpAndSettle();
    expect(progress.placed, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('quiz scores once per question, preserves answers and replays', (
    tester,
  ) async {
    final progress = Session3Progress();
    final sounds = <String>[];
    await openSession(tester, progress: progress, sounds: sounds);
    await mode(tester, 'play');
    final answers = [2, 0, 3, 1, 3];
    for (var index = 0; index < 5; index++) {
      expect(
        text(tester, 'session3-question-progress'),
        contains('Question ${index + 1} / 5'),
      );
      await tester.tap(keyed('session3-answer-${answers[index]}'));
      await tester.pumpAndSettle();
      await tester.tap(keyed('session3-answer-${answers[index]}'));
      await tester.pumpAndSettle();
      expect(progress.score, (index + 1) * 10);
      if (index == 0) {
        await mode(tester, 'explore');
        await mode(tester, 'play');
        expect(progress.score, 10);
      }
      await tester.tap(keyed('session3-next-question'));
      await tester.pumpAndSettle();
    }
    expect(text(tester, 'session3-results'), contains('5 / 5 correct'));
    expect(sounds, List.filled(5, 'correct.MP3'));
    expect(progress.results, isTrue);
    await tester.tap(keyed('session3-replay'));
    await tester.pumpAndSettle();
    expect(progress.score, 0);
    expect(progress.question, 0);
    await tester.tap(keyed('session3-answer-0'));
    await tester.pumpAndSettle();
    expect(progress.score, 0);
    expect(text(tester, 'session3-quiz-feedback'), contains('Not quite.'));
    expect(sounds.last, 'wrong.MP3');
  });

  for (final size in [
    const Size(480, 320),
    const Size(740, 320),
    const Size(844, 390),
    const Size(960, 540),
    const Size(1024, 600),
    const Size(1280, 720),
  ]) {
    testWidgets('all activities fit $size without scrolling or overflow', (
      tester,
    ) async {
      await openSession(tester, size: size);
      for (final activity in [
        'overview',
        'learn',
        'explore',
        'simulate',
        'play',
      ]) {
        await mode(tester, activity);
        final rect = tester.getRect(keyed('session3-artboard'));
        expect(rect.width, closeTo(size.width, .01));
        expect(rect.height, closeTo(size.height, .01));
        expect(find.byType(Scrollable), findsNothing);
        expect(tester.takeException(), isNull);
        for (final button in [
          'overview',
          'learn',
          'explore',
          'simulate',
          'play',
        ]) {
          final bounds = tester.getRect(keyed('session3-$button-button'));
          expect(rect.contains(bounds.topLeft), isTrue);
          expect(rect.contains(bounds.bottomRight), isTrue);
        }
      }
    });
  }
}
