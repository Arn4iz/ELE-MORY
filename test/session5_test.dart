import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/session3.dart';
import 'package:myapp/session5.dart';

Finder keyed(String value) => find.byKey(ValueKey(value));
String text(WidgetTester tester, String key) =>
    tester.widget<Text>(keyed(key)).data!;
String buttonLabel(WidgetTester tester, String key) => tester
    .widget<Text>(find.descendant(of: keyed(key), matching: find.byType(Text)))
    .data!;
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
      home: Session5Screen(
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
  test(
    'neutral atoms have the specified arrangements, valences and groups',
    () {
      expect(
        session5Atoms.map(
          (atom) => (atom.symbol, atom.arrangement, atom.valence, atom.group),
        ),
        [
          ('Li', '2–1', 1, 1),
          ('Na', '2–8–1', 1, 1),
          ('Mg', '2–8–2', 2, 2),
          ('Cl', '2–8–7', 7, 17),
          ('Ne', '2–8', 8, 18),
        ],
      );
      for (final atom in session5Atoms) {
        expect(atom.shells.reduce((a, b) => a + b), atom.number);
        final build = Session5Build(atom);
        expect(build.check(), isNull);
        var id = 0;
        for (var shell = 0; shell < atom.shells.length; shell++) {
          for (var count = 0; count < atom.shells[shell]; count++) {
            build.place(id++, shell);
          }
        }
        expect(build.check(), isTrue);
        expect(build.correct, isTrue);
        expect(
          build.check(),
          isNull,
          reason: 'Checking twice must not award feedback twice.',
        );
      }
    },
  );

  test('retry preserves valid electrons, removal restores a source, and reset is local', () {
    final sodium = Session5Build(session5Atoms[1]);
    final lithium = Session5Build(session5Atoms[0]);
    lithium.place(0, 0);
    for (var id = 0; id < 11; id++) {
      sodium.place(id, 0);
    }
    expect(sodium.check(), isFalse);
    sodium.retry();
    expect(sodium.counts, [2, 0, 0]);
    expect(sodium.placements.take(2), [0, 0]);
    expect(sodium.placements.skip(2), everyElement(isNull));
    for (var id = 2; id < 10; id++) {
      sodium.place(id, 1);
    }
    sodium.place(10, 2);
    expect(sodium.check(), isTrue);
    sodium.remove(10);
    expect(sodium.correct, isFalse);
    expect(sodium.allPlaced, isFalse);
    sodium.reset();
    expect(sodium.placedCount, 0);
    expect(lithium.placedCount, 1);
    expect(() => sodium.place(11, 0), throwsRangeError);
    expect(() => sodium.place(0, 3), throwsRangeError);
  });

  testWidgets(
    'overview objectives, four lessons, sodium interaction, and comparison data work',
    (tester) async {
      await openSession(tester);
      expect(find.textContaining('Explain the relationship'), findsOneWidget);
      expect(find.textContaining('Identify the number'), findsOneWidget);
      expect(
        find.textContaining('Appreciate how atomic structure'),
        findsOneWidget,
      );
      await tap(tester, 'session5-learn-button');
      await tester.tap(keyed('session5-learn-model'));
      await tester.pumpAndSettle();
      expect(
        text(tester, 'session5-model-feedback'),
        contains('inner electrons'),
      );
      for (final term in [
        'Valence Electron',
        'Electron Configuration',
        'Outer Shell',
        'Chemical Reactivity',
      ]) {
        expect(text(tester, 'session5-lesson-title'), contains(term));
        if (term == 'Electron Configuration') {
          expect(find.textContaining('1s² 2s² 2p⁶ 3s¹'), findsOneWidget);
        }
        await tap(tester, 'session5-lesson-next');
      }
      expect(keyed('session5-explore-activity'), findsOneWidget);
      for (final atom in session5Atoms) {
        await tap(tester, 'session5-comparison-slot-0');
        await tap(tester, 'session5-select-${atom.symbol}');
        expect(
          text(tester, 'session5-comparison-name-0'),
          '${atom.name} (${atom.symbol})',
        );
        expect(text(tester, 'session5-arrangement-0'), atom.arrangement);
        expect(
          text(tester, 'session5-valence-0'),
          startsWith('${atom.valence} valence'),
        );
        expect(
          text(tester, 'session5-comparison-group-0'),
          'Group ${atom.group}',
        );
      }
      await tap(tester, 'session5-comparison-slot-0');
      await tap(tester, 'session5-select-Li');
      await tap(tester, 'session5-comparison-slot-1');
      await tap(tester, 'session5-select-Na');
      expect(
        text(tester, 'session5-comparison-feedback'),
        contains('both have 1 valence electron'),
      );
      await tap(tester, 'session5-learn-button');
      expect(
        text(tester, 'session5-lesson-title'),
        contains('Chemical Reactivity'),
      );
      expect(text(tester, 'session5-progress'), '2 / 4');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'ring drops snap, moving and returning electrons update sources and shell counts',
    (tester) async {
      await openSession(tester);
      await tap(tester, 'session5-simulate-button');
      final board = tester.getRect(keyed('session5-board-Na'));
      const scale = 540 / 660;
      final radius = board.shortestSide / 2 - 28 * scale;
      Future<void> dragTo(Finder source, Offset destination) async {
        final start = tester.getCenter(source);
        await tester.dragFrom(start, destination - start);
        await tester.pumpAndSettle();
      }

      await dragTo(
        keyed('session5-source-electron-0'),
        board.center + Offset(0, -radius / 3),
      );
      expect(keyed('session5-source-electron-0'), findsNothing);
      expect(keyed('session5-placed-electron-0'), findsOneWidget);
      expect(buttonLabel(tester, 'session5-shell-1'), 'Shell 1: 1 / 2');
      await dragTo(
        keyed('session5-placed-electron-0'),
        board.center + Offset(0, -radius * 2 / 3),
      );
      expect(buttonLabel(tester, 'session5-shell-1'), 'Shell 1: 0 / 2');
      expect(buttonLabel(tester, 'session5-shell-2'), 'Shell 2: 1 / 8');
      await dragTo(
        keyed('session5-placed-electron-0'),
        tester.getCenter(keyed('session5-source-tray')),
      );
      expect(keyed('session5-source-electron-0'), findsOneWidget);
      expect(text(tester, 'session5-placed-count'), '0 / 11 electrons placed');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'checking waits for all electrons, retry preserves work, and success marks valence',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await tap(tester, 'session5-simulate-button');
      expect(tester.widget<InkWell>(keyed('session5-check')).onTap, isNull);
      for (var id = 0; id < 11; id++) {
        await tap(tester, 'session5-source-electron-$id');
        await tap(tester, 'session5-shell-1');
        if (id < 10) {
          expect(tester.widget<InkWell>(keyed('session5-check')).onTap, isNull);
        }
      }
      expect(sounds, isEmpty);
      await tap(tester, 'session5-check');
      expect(sounds, ['wrong.MP3']);
      await tap(tester, 'session5-retry');
      expect(buttonLabel(tester, 'session5-shell-1'), 'Shell 1: 2 / 2');
      expect(keyed('session5-placed-electron-0'), findsOneWidget);
      expect(keyed('session5-placed-electron-1'), findsOneWidget);
      for (var id = 2; id < 11; id++) {
        await tap(tester, 'session5-source-electron-$id');
        await tap(tester, 'session5-shell-${id == 10 ? 3 : 2}');
      }
      await tap(tester, 'session5-check');
      expect(
        text(tester, 'session5-build-feedback'),
        contains('1 valence electron → Group 1'),
      );
      final dot = tester.widget<AnimatedContainer>(
        find.descendant(
          of: keyed('session5-placed-electron-10'),
          matching: find.byType(AnimatedContainer),
        ),
      );
      expect((dot.decoration as BoxDecoration).color, const Color(0xFFFFC53D));
      expect(sounds, ['wrong.MP3', 'success.MP3']);
      await tap(tester, 'session5-check');
      expect(sounds.length, 2);
      await tap(tester, 'session5-next-element');
      expect(text(tester, 'session5-placed-count'), '0 / 12 electrons placed');
      await tap(tester, 'session5-challenge-Na');
      expect(text(tester, 'session5-placed-count'), '11 / 11 electrons placed');
      await tap(tester, 'session5-learn-button');
      await tap(tester, 'session5-simulate-button');
      expect(text(tester, 'session5-build-feedback'), startsWith('Correct!'));
      await tap(tester, 'session5-reset');
      expect(text(tester, 'session5-placed-count'), '0 / 11 electrons placed');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'every challenge accepts its own complete arrangement without resetting other atoms',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await tap(tester, 'session5-simulate-button');
      for (final atom in session5Atoms) {
        await tap(tester, 'session5-challenge-${atom.symbol}');
        var id = 0;
        for (var shell = 0; shell < atom.shells.length; shell++) {
          for (var count = 0; count < atom.shells[shell]; count++) {
            await tester.tap(keyed('session5-source-electron-${id++}'));
            await tester.pump();
            await tester.tap(keyed('session5-shell-${shell + 1}'));
            await tester.pump(const Duration(milliseconds: 250));
          }
        }
        await tap(tester, 'session5-check');
        expect(text(tester, 'session5-build-feedback'), startsWith('Correct!'));
      }
      expect(sounds, List.filled(5, 'success.MP3'));
      expect(text(tester, 'session5-progress'), '1 / 4');
      await tap(tester, 'session5-challenge-Li');
      expect(text(tester, 'session5-placed-count'), '3 / 3 electrons placed');
    },
  );

  testWidgets(
    'matching requires both selections, randomizes, scores once and replays independently',
    (tester) async {
      final sounds = <String>[];
      await openSession(tester, sounds: sounds);
      await tap(tester, 'session5-simulate-button');
      await tap(tester, 'session5-source-electron-0');
      await tap(tester, 'session5-shell-1');
      await tap(tester, 'session5-play-button');
      final order = <String>[];
      final answerPositions = <Offset>[];
      for (var question = 0; question < 5; question++) {
        final label = text(tester, 'session5-game-element');
        order.add(label);
        final atom = session5Atoms.singleWhere(
          (atom) => label == '${atom.name} (${atom.symbol})',
        );
        expect(
          text(tester, 'session5-game-progress'),
          contains('${question + 1} / 5'),
        );
        final before = sounds.length;
        answerPositions.add(
          tester.getCenter(keyed('session5-valence-answer-1')),
        );
        final valence = question == 0
            ? [1, 2, 7, 8].firstWhere((value) => value != atom.valence)
            : atom.valence;
        await tap(tester, 'session5-valence-answer-$valence');
        expect(sounds.length, before);
        await tap(tester, 'session5-group-answer-${atom.group}');
        expect(sounds.length, before + 1);
        expect(
          text(tester, 'session5-game-score'),
          'Score: ${question * 10} / 50',
        );
        if (question == 0) {
          final wrong = tester.widget<Container>(
            find
                .descendant(
                  of: keyed('session5-valence-answer-$valence'),
                  matching: find.byType(Container),
                )
                .first,
          );
          expect(
            ((wrong.decoration as BoxDecoration).border as Border).top.color,
            const Color(0xFFFF657C).withValues(alpha: .5),
          );
        }
        await tap(tester, 'session5-group-answer-${atom.group}');
        expect(sounds.length, before + 1);
        if (question == 0) {
          await tap(tester, 'session5-learn-button');
          await tap(tester, 'session5-play-button');
          expect(text(tester, 'session5-game-element'), label);
        }
        await tap(tester, 'session5-game-next');
      }
      expect(order.toSet().length, 5);
      expect(
        order,
        isNot(
          session5Atoms.map((atom) => '${atom.name} (${atom.symbol})').toList(),
        ),
      );
      expect(answerPositions.toSet().length, greaterThan(1));
      expect(text(tester, 'session5-game-results'), contains('40 / 50'));
      expect(sounds, ['wrong.MP3', ...List.filled(4, 'success.MP3')]);
      await tap(tester, 'session5-game-next');
      expect(text(tester, 'session5-game-score'), 'Score: 0 / 50');
      await tap(tester, 'session5-simulate-button');
      expect(text(tester, 'session5-placed-count'), '1 / 11 electrons placed');
    },
  );

  testWidgets(
    'bottom navigation and header keep Session 3 dimensions and styles',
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
        final key = keyed('session5-$name-button');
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
    testWidgets('all sections fit $size without scrolling or overflow', (
      tester,
    ) async {
      await openSession(tester, size: size);
      final bounds = tester.getRect(keyed('session5-artboard'));
      expect(bounds.width, closeTo(size.width, .01));
      expect(bounds.height, closeTo(size.height, .01));
      for (final mode in ['overview', 'learn', 'explore', 'simulate', 'play']) {
        await tap(tester, 'session5-$mode-button');
        expect(keyed('session5-$mode-activity'), findsOneWidget);
        final content = tester.getRect(keyed('session5-$mode-activity'));
        final buttons = [
          for (final name in [
            'overview',
            'learn',
            'explore',
            'simulate',
            'play',
          ])
            tester.getRect(keyed('session5-$name-button')),
        ];
        for (var index = 0; index < buttons.length; index++) {
          expect(buttons[index].width, closeTo(buttons.first.width, .01));
          expect(buttons[index].height, closeTo(buttons.first.height, .01));
          expect(content.bottom, lessThan(buttons[index].top));
          expect(bounds.contains(buttons[index].bottomRight), isTrue);
        }
        expect(find.byType(Scrollable), findsNothing);
        expect(tester.takeException(), isNull);
      }
      await tap(tester, 'session5-simulate-button');
      for (final atom in session5Atoms) {
        await tap(tester, 'session5-challenge-${atom.symbol}');
        expect(tester.takeException(), isNull);
      }
    });
  }
}
