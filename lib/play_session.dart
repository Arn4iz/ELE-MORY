import 'dart:math';

import 'learn.dart' show ElementData;

enum PlayMode { findElement, atomicStructure }

class AtomTarget {
  const AtomTarget(this.name, this.atomicNumber, this.massNumber);

  final String name;
  final int atomicNumber;
  final int massNumber;

  List<int> get particles => [
    atomicNumber,
    massNumber - atomicNumber,
    atomicNumber,
  ];
}

class PlayQuestion {
  const PlayQuestion({
    required this.prompt,
    required this.topic,
    required this.explanation,
    this.choices = const [],
    this.correctIndex = 0,
    this.atom,
    this.elementNumber,
    this.findElement,
  });

  final String prompt;
  final String topic;
  final String explanation;
  final List<String> choices;
  final int correctIndex;
  final AtomTarget? atom;
  final int? elementNumber;
  final int? findElement;
}

class PlaySession {
  PlaySession._(this.mode, List<PlayQuestion> questions)
    : questions = List.unmodifiable(questions);

  factory PlaySession.findElements(
    List<ElementData> elements, {
    Random? random,
  }) {
    if (elements.length < 4) {
      throw ArgumentError('At least four elements are needed.');
    }
    final rng = random ?? Random();
    final selected = elements.toList()..shuffle(rng);
    final questions = <PlayQuestion>[];
    for (var index = 0; index < min(12, selected.length); index++) {
      final element = selected[index];
      final kind = index % 3;
      String value(ElementData e) => switch (kind) {
        0 => e.name,
        1 => e.symbol,
        _ => '${e.number}',
      };
      final distractors =
          elements.where((e) => e.number != element.number).toList()
            ..shuffle(rng);
      final answer = value(element);
      final choices = [answer, ...distractors.take(3).map(value)]..shuffle(rng);
      questions.add(
        PlayQuestion(
          prompt: switch (kind) {
            0 => 'Which element has the chemical symbol ${element.symbol}?',
            1 => 'What is the chemical symbol for ${element.name}?',
            _ => 'What is the atomic number of ${element.name}?',
          },
          topic: const [
            'Element names',
            'Chemical symbols',
            'Atomic numbers',
          ][kind],
          explanation:
              '${element.name} has the symbol ${element.symbol} and atomic number ${element.number}.',
          choices: List.unmodifiable(choices),
          correctIndex: choices.indexOf(answer),
          elementNumber: element.number,
        ),
      );
    }
    final firstTarget = elements.firstWhere(
      (e) => e.number == 8,
      orElse: () => elements.first,
    );
    final otherTargets =
        elements.where((e) => e.number != firstTarget.number).toList()
          ..shuffle(rng);
    final targets = [firstTarget, ...otherTargets];
    final rounds = <PlayQuestion>[];
    for (var index = 0; index < questions.length; index++) {
      if (index % 3 == 0) {
        final target = targets[index ~/ 3];
        rounds.add(
          PlayQuestion(
            prompt: 'Find ${target.name}.',
            topic: 'Find on the table',
            explanation:
                '${target.name} (${target.symbol}) has atomic number ${target.number}.',
            elementNumber: target.number,
            findElement: target.number,
          ),
        );
      }
      rounds.add(questions[index]);
    }
    return PlaySession._(PlayMode.findElement, rounds);
  }

  factory PlaySession.atomicStructure({Random? random}) {
    final rng = random ?? Random();
    PlayQuestion choice(
      String topic,
      String prompt,
      String answer,
      List<String> wrong,
      String explanation,
    ) {
      final choices = [answer, ...wrong]..shuffle(rng);
      return PlayQuestion(
        prompt: prompt,
        topic: topic,
        explanation: explanation,
        choices: List.unmodifiable(choices),
        correctIndex: choices.indexOf(answer),
      );
    }

    PlayQuestion activity(AtomTarget atom) => PlayQuestion(
      prompt:
          'Build neutral ${atom.name}.\nAtomic number: ${atom.atomicNumber} | Mass number: ${atom.massNumber}',
      topic: 'Particle counts',
      atom: atom,
      explanation:
          '${atom.atomicNumber} protons, ${atom.massNumber} − ${atom.atomicNumber} = ${atom.massNumber - atom.atomicNumber} neutrons, and ${atom.atomicNumber} electrons. A neutral atom has equal protons and electrons.',
    );
    return PlaySession._(PlayMode.atomicStructure, [
      choice(
        'Atom basics',
        'Which particles are found in the nucleus?',
        'Protons and neutrons',
        ['Electrons only', 'Protons and electrons', 'Neutrons and electrons'],
        'Protons and neutrons form the nucleus. Electrons occupy the space around it.',
      ),
      choice(
        'Atom basics',
        'Which particle has a negative electric charge?',
        'Electron',
        ['Proton', 'Neutron', 'Nucleus'],
        'Electrons are negative, protons are positive, and neutrons have no electric charge.',
      ),
      choice(
        'Atom basics',
        'What is the electric charge of a neutron?',
        'No electric charge',
        ['Positive', 'Negative', 'Both positive and negative'],
        'A neutron is electrically neutral and is found in the nucleus.',
      ),
      activity(const AtomTarget('carbon-12', 6, 12)),
      choice(
        'Particle counts',
        'Oxygen-16 has atomic number 8. How many protons does it have?',
        '8',
        ['16', '24', '4'],
        'The atomic number equals the number of protons. Oxygen always has 8 protons.',
      ),
      choice(
        'Particle counts',
        'Sodium-23 has atomic number 11. How many neutrons does it have?',
        '12',
        ['11', '23', '34'],
        'Neutrons = mass number − atomic number = 23 − 11 = 12.',
      ),
      choice(
        'Particle counts',
        'A neutral aluminum atom has 13 protons. How many electrons does it have?',
        '13',
        ['14', '27', '0'],
        'In a neutral atom, positive protons and negative electrons occur in equal numbers.',
      ),
      activity(const AtomTarget('oxygen-18', 8, 18)),
      choice(
        'Element properties',
        'Changing the number of protons changes the atom’s…',
        'Element identity',
        ['Electric charge only', 'Neutron count only', 'Position only'],
        'An element is defined by its number of protons. Changing that number makes a different element.',
      ),
      choice(
        'Element properties',
        'Which particles are most directly involved in chemical bonding?',
        'Electrons',
        ['Neutrons', 'Protons inside the nucleus', 'All particles equally'],
        'The arrangement of electrons, especially outer electrons, influences bonding and chemical reactivity.',
      ),
      choice(
        'Element properties',
        'Isotopes of the same element have different numbers of…',
        'Neutrons',
        ['Protons', 'Chemical symbols', 'Atomic numbers'],
        'Isotopes have the same proton count but different neutron counts, so their mass numbers differ.',
      ),
      activity(const AtomTarget('sodium-23', 11, 23)),
    ]);
  }

  Map<String, dynamic> captureCheckpoint() => {
    'mode': mode.name,
    'questions': [
      for (final q in questions)
        {
          'prompt': q.prompt,
          'topic': q.topic,
          'explanation': q.explanation,
          'choices': q.choices,
          'correctIndex': q.correctIndex,
          'elementNumber': q.elementNumber,
          'findElement': q.findElement,
          if (q.atom case final atom?)
            'atom': [atom.name, atom.atomicNumber, atom.massNumber],
        },
    ],
    'index': _index,
    'answers': _answers,
    'choice': _selectedChoice,
    'element': _selectedElement,
  };

  factory PlaySession.fromCheckpoint(Map<String, dynamic> data) {
    final questions = <PlayQuestion>[];
    for (final q in data['questions']) {
      final atom = q['atom'];
      questions.add(
        PlayQuestion(
          prompt: q['prompt'],
          topic: q['topic'],
          explanation: q['explanation'],
          choices: List<String>.from(q['choices']),
          correctIndex: q['correctIndex'],
          elementNumber: q['elementNumber'],
          findElement: q['findElement'],
          atom: atom == null ? null : AtomTarget(atom[0], atom[1], atom[2]),
        ),
      );
    }
    return PlaySession._(PlayMode.values.byName(data['mode']), questions)
      .._index = data['index']
      .._answers.addAll(List<bool>.from(data['answers']))
      .._selectedChoice = data['choice']
      .._selectedElement = data['element'];
  }

  final PlayMode mode;
  final List<PlayQuestion> questions;
  final List<bool> _answers = [];
  int _index = 0;
  int? _selectedChoice;
  int? get selectedChoice => _selectedChoice;
  int? _selectedElement;
  int? get selectedElement => _selectedElement;

  int get index => _index;
  bool get isComplete => _index == questions.length;
  PlayQuestion get current => questions[_index];
  bool get isAnswered => !isComplete && _answers.length > _index;
  bool? get lastCorrect => isAnswered ? _answers[_index] : null;
  int get correctCount => _answers.where((answer) => answer).length;
  int get score => correctCount * 10;
  int get maxScore => questions.length * 10;

  bool? answerChoice(int index) {
    if (isComplete ||
        isAnswered ||
        current.atom != null ||
        index < 0 ||
        index >= current.choices.length) {
      return null;
    }
    _selectedChoice = index;
    return _record(index == current.correctIndex);
  }

  bool? answerElement(int number) {
    if (isComplete ||
        isAnswered ||
        current.findElement == null ||
        number < 1 ||
        number > 118) {
      return null;
    }
    _selectedElement = number;
    return _record(number == current.findElement);
  }

  bool? answerAtom(List<int> particles) {
    if (isComplete ||
        isAnswered ||
        current.atom == null ||
        particles.length != 3 ||
        particles.any((n) => n < 0 || n > 40)) {
      return null;
    }
    final expected = current.atom!.particles;
    return _record(
      List.generate(
        3,
        (i) => particles[i] == expected[i],
      ).every((value) => value),
    );
  }

  bool _record(bool correct) {
    _answers.add(correct);
    return correct;
  }

  bool next() {
    if (!isAnswered) return false;
    _index++;
    _selectedChoice = null;
    _selectedElement = null;
    return true;
  }

  Map<String, (int correct, int total)> get topicResults {
    final result = <String, (int, int)>{};
    for (var i = 0; i < _answers.length; i++) {
      final topic = questions[i].topic;
      final previous = result[topic] ?? (0, 0);
      result[topic] = (previous.$1 + (_answers[i] ? 1 : 0), previous.$2 + 1);
    }
    return Map.unmodifiable(result);
  }
}
