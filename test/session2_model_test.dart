import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/session2_model.dart';

void main() {
  test('specified isotope models have accurate neutral particle counts', () {
    expect(session2Atoms.map((atom) => atom.particles), [
      [6, 6, 6],
      [2, 2, 2],
      [3, 4, 3],
      [7, 7, 7],
      [8, 8, 8],
    ]);
    expect(session2Questions, hasLength(5));
    for (final question in session2Questions) {
      expect(question.answers.toSet(), hasLength(4));
      expect(question.correct, inInclusiveRange(0, 3));
    }
  });

  test(
    'mode states are independent and count edits stay within model bounds',
    () {
      final simulate = Session2State();
      final explore = Session2State(activity: Session2Activity.explore);
      final learn = Session2State(activity: Session2Activity.learn);
      expect(simulate.particles, [0, 0, 0]);
      expect(explore.particles, [6, 6, 6]);
      expect(learn.change(AtomParticle.proton, 1), isFalse);
      expect(simulate.change(AtomParticle.electron, -1), isFalse);
      explore.change(AtomParticle.proton, 1);
      expect(explore.identity.name, 'Nitrogen');
      expect(explore.massNumber, 13);
      expect(explore.charge, 1);
      expect(simulate.particles, [0, 0, 0]);
      expect(learn.particles, [6, 6, 6]);
      for (var i = 0; i < 20; i++) {
        explore.change(AtomParticle.proton, 1);
      }
      expect(explore.particles[0], 10);
      expect(explore.identity.name, 'Neon');
      explore.exploreAtom(-1);
      expect(explore.atom, session2Atoms.last);
      expect(explore.particles, [8, 8, 8]);
    },
  );

  test('wrong builds preserve particles and correct builds retain completed missions', () {
    final state = Session2State();
    state.change(AtomParticle.proton, 1);
    expect(state.check(), isFalse);
    expect(state.particles, [1, 0, 0]);
    expect(state.completed, isEmpty);
    state.particles.setAll(0, state.atom.particles);
    expect(state.check(), isTrue);
    expect(state.completed, {0});
    expect(state.change(AtomParticle.neutron, 1), isFalse);
    state.nextAtom(random: Random(8));
    expect(state.completed, {0});
    expect(state.atomIndex, isNot(0));
    expect(state.check(), isFalse);
    expect(state.completed, {0});
    while (!state.finished) {
      state.particles.setAll(0, state.atom.particles);
      expect(state.check(), isTrue);
      state.nextAtom();
    }
    expect(state.completed, {0, 1, 2, 3, 4});
  });

  test(
    'quiz answers score once and finish only after five checked questions',
    () {
      final state = Session2State(activity: Session2Activity.play);
      state.nextQuestion();
      expect(state.question, 0);
      expect(state.answer(10), isNull);
      for (var i = 0; i < 5; i++) {
        final answer = i == 0 ? 1 : session2Questions[i].correct;
        expect(state.answer(answer), i != 0);
        expect(state.answer(session2Questions[i].correct), isNull);
        state.nextQuestion();
      }
      expect(state.finished, isTrue);
      expect(state.score, 40);
      expect(state.answer(0), isNull);
    },
  );
}
