import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/homescreen.dart';
import 'package:myapp/student_profile.dart';
import 'package:myapp/play.dart';
import 'package:myapp/simulation_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:myapp/session2.dart';
import 'package:myapp/session3.dart';
import 'package:myapp/session4.dart';
import 'package:myapp/session5.dart';
import 'package:myapp/session6.dart';
import 'package:myapp/session7.dart';
import 'package:myapp/session8.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'saved progress survives retries and belongs to the signed-in name',
    () async {
      final history = StudentHistory('Alex Reyes');
      await history.record(8, [0.5, 1]);
      await history.record(8, [0.25, 0]);
      final returning = StudentHistory('Alex Reyes');
      final other = StudentHistory('Sam Reyes');
      await Future.wait([returning.ready, other.ready]);
      expect(returning.percent(8, 0), 50);
      expect(returning.percent(8, 1), 100);
      expect(other.percent(8, 1), 0);
    },
  );

  test(
    'unfinished simulation retains locked rounds and partial placements',
    () {
      final numbers = List.generate(118, (i) => i + 1);
      final simulation = SimulationSession(numbers);
      for (final n in [...simulation.currentNumbers]) {
        simulation.place(n, n);
      }
      final n = simulation.currentNumbers.first;
      simulation.place(n, n);
      final restored = SimulationSession(numbers)
        ..restoreCheckpoint(simulation.captureCheckpoint());
      expect(restored.roundIndex, 1);
      expect(restored.lockedPlacements, simulation.lockedPlacements);
      expect(restored.currentPlacements, {n: n});
    },
  );

  testWidgets('Play restores the same shuffled question and submitted answer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(960, 540);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<void> open(StudentHistory history) async {
      await tester.pumpWidget(
        MaterialApp(
          home: ProgressScope(
            history: history,
            child: PlayScreen(soundPlayer: (_) async {}),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Finder key(String id) => find.byKey(ValueKey(id));
    final student = StudentHistory('Mia Cruz');
    await open(student);
    await tester.tap(key('play-start-find'));
    await tester.pumpAndSettle();
    expect(student.started(1, PeriodicTableActivity.find.index), isTrue);
    await tester.tap(key('play-element-8'));
    await tester.pumpAndSettle();
    await tester.tap(key('play-next'));
    await tester.pumpAndSettle();
    final question = tester.widget<Text>(key('play-question-text')).data;
    final checkpoint = student.checkpoint('play');
    await tester.pumpWidget(const SizedBox());
    final returning = StudentHistory('Mia Cruz');
    await open(returning);
    expect(tester.widget<Text>(key('play-question-text')).data, question);
    expect(returning.checkpoint('play'), checkpoint);
  });

  test(
    'older completion records survive creating a new activity checkpoint',
    () async {
      SharedPreferences.setMockInitialValues({
        'studentProgress.v1.mia cruz': '{"1.0":100,"3.1":50}',
      });
      final student = StudentHistory('Mia Cruz');
      await student.ready;
      student.saveCheckpoint('session3', {'lesson': 0}, 3, [0], [0, 0]);
      await student.pendingWrites;
      final returning = StudentHistory('Mia Cruz');
      await returning.ready;
      expect(returning.percent(1, 0), 100);
      expect(returning.percent(3, 1), 50);
      expect(returning.started(3, 0), isTrue);
      expect(returning.percent(3, 0), 0);
      expect(returning.started(3, 2), isFalse);
    },
  );

  final sessions = <Widget Function()>[
    () => const Session2Screen(),
    () => Session3Screen(progress: Session3Progress()),
    () => const Session4Screen(),
    () => const Session5Screen(),
    () => const Session6Screen(),
    () => const Session7Screen(),
    () => const Session8Screen(),
  ];
  for (var i = 0; i < sessions.length; i++) {
    final n = i + 2;
    testWidgets('session $n restores the active lesson after a fresh login', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(960, 540);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      Future<void> open(StudentHistory history) async {
        await tester.pumpWidget(
          MaterialApp(
            home: ProgressScope(history: history, child: sessions[i]()),
          ),
        );
        await tester.pumpAndSettle();
      }

      Finder key(String part) => find.byKey(ValueKey('session$n-$part'));
      final student = StudentHistory('Mia Cruz');
      await open(student);
      await tester.tap(key('learn-button'));
      await tester.pumpAndSettle();
      expect(student.started(n, n == 4 ? 1 : 0), isTrue);
      await tester.tap(key('lesson-next'));
      await tester.pumpAndSettle();
      final lesson = tester.widget<Text>(key('lesson-title')).data;
      final saved = student.checkpoint('session$n');
      await tester.pumpWidget(const SizedBox());
      final returning = StudentHistory('Mia Cruz');
      await open(returning);
      expect(tester.widget<Text>(key('lesson-title')).data, lesson);
      expect(returning.checkpoint('session$n'), saved);
    });
  }

  testWidgets(
    'student sees a completed Learn activity from the home profile icon',
    (tester) async {
      SharedPreferences.setMockInitialValues({'backgroundMusicEnabled': false});
      tester.view.physicalSize = const Size(844, 390);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(
          home: HomeScreen(studentName: 'Alex Reyes', studentAge: '14'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Learn'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('element-1')));
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Back'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Alex Reyes'), findsOneWidget);
      expect(find.text('Age: 14'), findsOneWidget);
      await tester.tap(find.textContaining('Session 1'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(ListTile, 'Completed'), findsOneWidget);
    },
  );
}
