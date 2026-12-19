import 'dart:math';

enum Session2Activity { learn, explore, simulate, play }

enum AtomParticle {
  proton('Proton', 'Protons', 'proton.png', 'Positive charge'),
  neutron('Neutron', 'Neutrons', 'neutron.png', 'No charge'),
  electron('Electron', 'Electrons', 'electron.png', 'Negative charge');

  const AtomParticle(this.label, this.plural, this.asset, this.description);
  final String label;
  final String plural;
  final String asset;
  final String description;
}

class Session2Atom {
  const Session2Atom(this.name, this.symbol, this.number, this.mass);
  final String name;
  final String symbol;
  final int number;
  final int mass;
  String get isotope => '$name-$mass';
  List<int> get particles => [number, mass - number, number];
}

// Specified isotopes: neutron counts use mass numbers, never rounded averages.
const session2Atoms = [
  Session2Atom('Carbon', 'C', 6, 12),
  Session2Atom('Helium', 'He', 2, 4),
  Session2Atom('Lithium', 'Li', 3, 7),
  Session2Atom('Nitrogen', 'N', 7, 14),
  Session2Atom('Oxygen', 'O', 8, 16),
];

const session2Lessons = <({String title, String body})>[
  (
    title: 'Meet the proton',
    body: 'Protons have a positive charge and are in the nucleus. The proton count identifies the element. Carbon has 6 protons.',
  ),
  (
    title: 'Meet the neutron',
    body: 'Neutrons have no electric charge and are in the nucleus. Carbon-12 has 12 − 6 = 6 neutrons. Different neutron counts create isotopes.',
  ),
  (
    title: 'Meet the electron',
    body: 'Electrons have a negative charge and occupy the space around the nucleus. Their arrangement helps determine bonding and reactivity.',
  ),
  (
    title: 'Count the particles',
    body: 'Protons = atomic number Z. Neutrons = mass number A − Z. In a neutral atom, electrons = protons. Carbon-12 has 6 of each.',
  ),
  (
    title: 'Identity, isotopes, and ions',
    body: 'Changing protons changes the element. Changing neutrons changes the isotope. Gaining or losing electrons changes the charge, creating an ion.',
  ),
];

const session2Questions =
    <({String prompt, List<String> answers, int correct, String explanation})>[
      (
        prompt: 'Carbon has Z = 6. Which count must stay 6 for it to remain carbon?',
        answers: ['Protons', 'Neutrons', 'Electrons', 'All three'],
        correct: 0,
        explanation: 'The number of protons defines the element.',
      ),
      (
        prompt: 'Helium-4 has Z = 2. How many neutrons are in its nucleus?',
        answers: ['4', '6', '2', '0'],
        correct: 2,
        explanation: 'Neutrons = A − Z = 4 − 2 = 2.',
      ),
      (
        prompt:
            'A lithium atom has 3 protons and 2 electrons. Its net charge is…',
        answers: ['−1', '+1', '0', '+3'],
        correct: 1,
        explanation: 'Three positive charges and two negative charges give +1.',
      ),
      (
        prompt: 'Which change turns nitrogen-14 into nitrogen-15?',
        answers: [
          'Add a proton',
          'Remove an electron',
          'Add an electron',
          'Add a neutron',
        ],
        correct: 3,
        explanation:
            'Adding a neutron changes the mass number while keeping Z = 7.',
      ),
      (
        prompt: 'Which particles occupy the space outside an oxygen nucleus?',
        answers: ['Protons', 'Electrons', 'Neutrons', 'Protons and neutrons'],
        correct: 1,
        explanation: 'Electrons occupy the surrounding space. Protons and neutrons form the nucleus.',
      ),
    ];

/// State belongs to this Session 2 screen; it never reads Session 1 game state.
class Session2State {
  Session2State({this.activity = Session2Activity.simulate}) {
    if (activity != Session2Activity.simulate) {
      particles.setAll(0, atom.particles);
    }
    if (activity == Session2Activity.explore) completed.add(0);
  }
  final Session2Activity activity;
  final particles = [0, 0, 0];
  final completed = <int>{};
  int atomIndex = 0;
  int lesson = 0;
  int question = 0;
  final answers = <int>[];
  bool checked = false;
  bool finished = false;
  bool? correct;
  String? feedback;

  Map<String, dynamic> captureCheckpoint() => {
    'atomIndex': atomIndex,
    'lesson': lesson,
    'question': question,
    'checked': checked,
    'finished': finished,
    'correct': correct,
    'feedback': feedback,
    'completed': completed.toList(),
    'answers': answers,
    'particles': particles,
  };

  void restoreCheckpoint(Map<String, dynamic> data) {
    atomIndex = data['atomIndex'];
    lesson = data['lesson'];
    question = data['question'];
    checked = data['checked'];
    finished = data['finished'];
    correct = data['correct'];
    feedback = data['feedback'];
    completed
      ..clear()
      ..addAll(List<int>.from(data['completed']));
    answers
      ..clear()
      ..addAll(List<int>.from(data['answers']));
    particles.setAll(0, List<int>.from(data['particles']));
  }

  Session2Atom get atom => session2Atoms[atomIndex];
  int get score =>
      [
        for (var i = 0; i < answers.length; i++)
          answers[i] == session2Questions[i].correct,
      ].where((value) => value).length *
      10;
  int get charge => particles[0] - particles[2];
  int get massNumber => particles[0] + particles[1];
  ({String name, String symbol}) get identity => const [
    (name: 'No element', symbol: '—'),
    (name: 'Hydrogen', symbol: 'H'),
    (name: 'Helium', symbol: 'He'),
    (name: 'Lithium', symbol: 'Li'),
    (name: 'Beryllium', symbol: 'Be'),
    (name: 'Boron', symbol: 'B'),
    (name: 'Carbon', symbol: 'C'),
    (name: 'Nitrogen', symbol: 'N'),
    (name: 'Oxygen', symbol: 'O'),
    (name: 'Fluorine', symbol: 'F'),
    (name: 'Neon', symbol: 'Ne'),
  ][particles[0]];

  bool change(AtomParticle particle, int delta) {
    if (activity != Session2Activity.explore &&
        activity != Session2Activity.simulate) {
      return false;
    }
    if (checked || finished) return false;
    final index = particle.index;
    final next = particles[index] + delta;
    if (next < 0 || next > (particle == AtomParticle.neutron ? 12 : 10)) {
      return false;
    }
    particles[index] = next;
    feedback = null;
    correct = null;
    return true;
  }

  bool check() {
    if (activity != Session2Activity.simulate || checked || finished) {
      return false;
    }
    correct = List.generate(
      3,
      (i) => particles[i] == atom.particles[i],
    ).every((value) => value);
    if (correct!) {
      checked = true;
      completed.add(atomIndex);
      feedback = 'Correct! You built neutral ${atom.isotope}.';
    } else {
      feedback = 'Not quite. Match all three counts. Your particles stay in place so you can adjust them.';
    }
    return correct!;
  }

  void nextAtom({Random? random}) {
    final remaining = [
      for (var i = 0; i < session2Atoms.length; i++)
        if (!completed.contains(i)) i,
    ];
    if (remaining.isEmpty) {
      finished = true;
      return;
    }
    final alternatives = remaining.where((i) => i != atomIndex).toList();
    atomIndex = random != null && alternatives.isNotEmpty
        ? alternatives[random.nextInt(alternatives.length)]
        : remaining.first;
    particles.fillRange(0, 3, 0);
    checked = false;
    correct = null;
    feedback = null;
  }

  void exploreAtom(int delta) {
    atomIndex = (atomIndex + delta) % session2Atoms.length;
    completed.add(atomIndex);
    particles.setAll(0, atom.particles);
    feedback = null;
  }

  bool? answer(int choice) {
    if (activity != Session2Activity.play ||
        finished ||
        answers.length > question ||
        choice < 0 ||
        choice > 3) {
      return null;
    }
    answers.add(choice);
    correct = choice == session2Questions[question].correct;
    feedback =
        '${correct! ? 'Correct! +10 points.' : 'Not quite.'} ${session2Questions[question].explanation}';
    return correct;
  }

  void nextQuestion() {
    if (answers.length <= question || finished) return;
    question++;
    if (question == session2Questions.length) {
      finished = true;
    } else {
      atomIndex = question;
      particles.setAll(0, atom.particles);
      feedback = null;
      correct = null;
    }
  }
}
