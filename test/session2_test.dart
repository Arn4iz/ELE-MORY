import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/session2.dart';
import 'package:myapp/session2_model.dart';

Finder keyed(String key) => find.byKey(ValueKey(key));
String text(WidgetTester tester, String key) =>
    tester.widget<Text>(keyed(key)).data!;

Future<void> openSession(
  WidgetTester tester, {
  Size size = const Size(844, 390),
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
      home: Session2Screen(
        random: Random(5),
        soundPlayer: (file) async {
          sounds?.add(file);
        },
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> mode(WidgetTester tester, String name) async {
  await tester.tap(keyed('session2-$name-button'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('four activities remain in Session 2 and retain their own work', (
    tester,
  ) async {
    await openSession(tester);
    expect(keyed('session2-simulate-activity'), findsOneWidget);
    await tester.tap(keyed('session2-source-proton'));
    await tester.pumpAndSettle();
    expect(text(tester, 'session2-count-proton'), '1 / 6');
    await mode(tester, 'learn');
    expect(text(tester, 'session2-lesson-title'), 'Meet the proton');
    await tester.tap(keyed('session2-lesson-next'));
    await tester.pumpAndSettle();
    expect(text(tester, 'session2-lesson-title'), 'Meet the neutron');
    await mode(tester, 'explore');
    await tester.tap(find.byTooltip('Increase proton'));
    await tester.pumpAndSettle();
    expect(text(tester, 'session2-element-name'), 'Nitrogen');
    expect(
      text(tester, 'session2-explore-result'),
      'Z = 7  ·  A = 13  ·  charge +1',
    );
    await tester.tap(keyed('session2-next-atom'));
    await tester.pumpAndSettle();
    expect(text(tester, 'session2-element-name'), 'Helium');
    await mode(tester, 'play');
    expect(text(tester, 'session2-question'), session2Questions.first.prompt);
    await mode(tester, 'simulate');
    expect(text(tester, 'session2-count-proton'), '1 / 6');
    await mode(tester, 'learn');
    expect(text(tester, 'session2-lesson-title'), 'Meet the neutron');
    expect(tester.takeException(), isNull);
  });

  testWidgets('dragging puts nucleons in the nucleus and electrons on shells', (
    tester,
  ) async {
    await openSession(tester);
    Future<void> drag(String particle, Offset target) async {
      final start = tester.getCenter(keyed('session2-source-$particle'));
      await tester.dragFrom(start, target - start);
      await tester.pumpAndSettle();
    }

    final nucleus = tester.getCenter(keyed('session2-nucleus-zone'));
    await drag('proton', nucleus);
    expect(text(tester, 'session2-count-proton'), '1 / 6');
    await drag('neutron', nucleus);
    expect(text(tester, 'session2-count-neutron'), '1 / 6');
    await drag('electron', nucleus);
    expect(text(tester, 'session2-count-electron'), '0 / 6');
    expect(text(tester, 'session2-feedback'), contains('outside the nucleus'));
    final zone = tester.getRect(keyed('session2-electron-zone'));
    await drag('electron', zone.center + Offset(zone.shortestSide * .35, 0));
    expect(text(tester, 'session2-count-electron'), '1 / 6');
  });

  testWidgets(
    'build missions validate immediately and complete all five atoms',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await tester.tap(keyed('session2-check'));
      await tester.pumpAndSettle();
      expect(text(tester, 'session2-feedback'), startsWith('Not quite.'));
      for (final atom in session2Atoms) {
        for (final particle in AtomParticle.values) {
          for (var count = 0; count < atom.particles[particle.index]; count++) {
            await tester.tap(keyed('session2-source-${particle.name}'));
            await tester.pump();
          }
        }
        await tester.tap(keyed('session2-check'));
        await tester.pumpAndSettle();
        expect(text(tester, 'session2-feedback'), startsWith('Correct!'));
        await tester.tap(keyed('session2-check'));
        await tester.pumpAndSettle();
      }
      expect(text(tester, 'session2-results'), '5 / 5 completed');
      expect(sounds, ['wrong.MP3', ...List.filled(5, 'success.MP3')]);
      await tester.tap(keyed('session2-replay'));
      await tester.pumpAndSettle();
      expect(text(tester, 'session2-count-proton'), '0 / 6');
    },
  );

  testWidgets(
    'Learn covers five concepts and Play scores, summarizes, and replays',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await mode(tester, 'learn');
      for (final lesson in session2Lessons) {
        expect(text(tester, 'session2-lesson-title'), lesson.title);
        await tester.tap(keyed('session2-lesson-next'));
        await tester.pumpAndSettle();
      }
      expect(text(tester, 'session2-results'), '5 / 5 completed');
      await mode(tester, 'play');
      for (final question in session2Questions) {
        await tester.tap(keyed('session2-answer-${question.correct}'));
        await tester.pumpAndSettle();
        expect(text(tester, 'session2-feedback'), startsWith('Correct!'));
        await tester.tap(keyed('session2-answer-${question.correct}'));
        await tester.pumpAndSettle();
        await tester.tap(keyed('session2-next-question'));
        await tester.pumpAndSettle();
      }
      expect(text(tester, 'session2-results'), 'Score: 50 / 50');
      expect(sounds, List.filled(5, 'success.MP3'));
      await tester.tap(keyed('session2-replay'));
      await tester.pumpAndSettle();
      expect(text(tester, 'session2-question'), session2Questions.first.prompt);
      await mode(tester, 'learn');
      expect(text(tester, 'session2-results'), '5 / 5 completed');
    },
  );

  for (final size in [
    const Size(480, 320),
    const Size(740, 320),
    const Size(844, 390),
    const Size(960, 540),
    const Size(1024, 600),
  ]) {
    testWidgets(
      'all activities fit $size with equal buttons and no scrolling',
      (tester) async {
        await openSession(tester, size: size);
        for (final activity in Session2Activity.values) {
          await mode(tester, activity.name);
          final artboard = tester.getRect(keyed('session2-artboard'));
          expect(artboard.width, closeTo(size.width, .01));
          expect(artboard.height, closeTo(size.height, .01));
          expect(find.byType(Scrollable), findsNothing);
          final buttons = [
            for (final kind in Session2Activity.values)
              tester.getRect(keyed('session2-${kind.name}-button')),
          ];
          for (var i = 0; i < buttons.length; i++) {
            expect(buttons[i].width, closeTo(buttons.first.width, .01));
            expect(buttons[i].height, closeTo(buttons.first.height, .01));
            expect(artboard.contains(buttons[i].topLeft), isTrue);
            expect(artboard.contains(buttons[i].bottomRight), isTrue);
            if (i > 0) {
              expect(buttons[i].left, greaterThan(buttons[i - 1].right));
            }
          }
          final left = tester.getRect(keyed('session2-element-explorer'));
          final board = tester.getRect(keyed('session2-atom-board'));
          final right = tester.getRect(
            keyed('session2-${activity.name}-activity'),
          );
          expect(left.overlaps(board), isFalse);
          expect(board.overlaps(right), isFalse);
          expect(tester.takeException(), isNull);
        }
      },
    );
  }
}
