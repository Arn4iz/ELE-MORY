import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/periodic_table_layout.dart';
import 'package:myapp/simulation_session.dart';

void main() {
  final allNumbers = List<int>.generate(118, (index) => index + 1);

  test('the table has one slot for every atomic number', () {
    final numbers = <int>{};
    for (var row = 0; row < 9; row++) {
      for (var column = 0; column < 18; column++) {
        final number = PeriodicTableLayout.atomicNumberAt(row, column);
        if (number != null) numbers.add(number);
      }
    }
    expect(numbers, allNumbers.toSet());
    expect(PeriodicTableLayout.atomicNumberAt(2, 0), 11);
    expect(PeriodicTableLayout.atomicNumberAt(2, 16), 17);
    expect(PeriodicTableLayout.atomicNumberAt(3, 7), 26);
    expect(PeriodicTableLayout.atomicNumberAt(5, 10), 79);
  });

  test('an incorrect first round retries the same set', () {
    final session = SimulationSession(allNumbers);
    expect(session.currentNumbers, [11, 17, 26, 79]);
    expect(session.totalRounds, 30);

    expect(session.place(11, 17), PlacementResult.pending);
    expect(session.place(17, 11), PlacementResult.pending);
    expect(session.place(26, 26), PlacementResult.pending);
    expect(session.lockedCount, 0);
    expect(session.place(79, 79), PlacementResult.restarted);
    expect(session.roundIndex, 0);
    expect(session.currentNumbers, [11, 17, 26, 79]);
    expect(session.currentPlacements, isEmpty);
    expect(session.lockedPlacements, isEmpty);
  });

  test('a later mistake preserves previously completed rounds', () {
    final session = SimulationSession(allNumbers);
    for (final number in session.currentNumbers) {
      session.place(number, number);
    }
    expect(session.lockedCount, 4);

    expect(session.place(1, 2), PlacementResult.pending);
    expect(session.place(2, 1), PlacementResult.pending);
    expect(session.place(3, 3), PlacementResult.pending);
    expect(session.place(4, 4), PlacementResult.restarted);
    expect(session.lockedCount, 4);
    expect(session.lockedPlacements, {11: 11, 17: 17, 26: 26, 79: 79});
    expect(session.roundIndex, 1);
    expect(session.currentNumbers, [1, 2, 3, 4]);
    expect(session.currentPlacements, isEmpty);
  });

  test('every set can be retried without losing progress through all 118', () {
    final session = SimulationSession(allNumbers);
    while (!session.isComplete) {
      final round = session.currentNumbers;
      final roundIndex = session.roundIndex;
      final locked = Map<int, int>.of(session.lockedPlacements);
      for (var attempt = 0; attempt < 2; attempt++) {
        for (var index = 0; index < round.length; index++) {
          final target = index < 2 ? round[1 - index] : round[index];
          expect(
            session.place(round[index], target),
            index == round.length - 1
                ? PlacementResult.restarted
                : PlacementResult.pending,
          );
        }
        expect(session.roundIndex, roundIndex);
        expect(session.currentNumbers, round);
        expect(session.currentPlacements, isEmpty);
        expect(session.lockedPlacements, locked);
      }
      for (final number in round) {
        session.place(number, number);
      }
    }
    expect(session.lockedCount, 118);
    expect(session.lockedPlacements, {
      for (final number in allNumbers) number: number,
    });

    session.reset();
    expect(session.roundIndex, 0);
    expect(session.lockedPlacements, isEmpty);
    expect(session.currentPlacements, isEmpty);
    expect(session.currentNumbers, [11, 17, 26, 79]);
  });

  test('correct rounds stay placed until all 118 are complete', () {
    final session = SimulationSession(allNumbers);
    expect(session.place(11, 11), PlacementResult.pending);
    expect(session.place(17, 17), PlacementResult.pending);
    expect(session.place(26, 26), PlacementResult.pending);
    expect(session.place(79, 79), PlacementResult.advanced);
    expect(session.lockedCount, 4);
    expect(session.currentNumbers, [1, 2, 3, 4]);

    while (!session.isComplete) {
      final round = session.currentNumbers;
      if (session.roundIndex == 29) expect(round, hasLength(2));
      for (final number in round) {
        final result = session.place(number, number);
        expect(result, isNot(PlacementResult.restarted));
      }
    }

    expect(session.lockedCount, 118);
    expect(session.lockedPlacements.keys.toSet(), allNumbers.toSet());
    expect(session.currentNumbers, isEmpty);
    expect(session.place(1, 1), PlacementResult.rejected);
  });
}
