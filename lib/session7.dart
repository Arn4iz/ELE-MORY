import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'audio_balance.dart';
import 'package:flutter/material.dart';

import 'student_profile.dart';

import 'element_tile.dart';

const _assets = 'assets/session7/';
const _cyan = Color(0xFF0DE5FF);
const _green = Color(0xFF43FF96);
const _purple = Color(0xFFDA83FF);
const _gold = Color(0xFFFFC53D);
const _red = Color(0xFFFF657C);

class Session7Element {
  const Session7Element(
    this.symbol,
    this.name,
    this.number,
    this.period,
    this.group,
    this.category,
  );
  final String symbol;
  final String name;
  final int number;
  final int period;
  final int group;
  final String category;
}

const session7Elements = [
  Session7Element('Li', 'Lithium', 3, 2, 1, 'Alkali metal'),
  Session7Element('Na', 'Sodium', 11, 3, 1, 'Alkali metal'),
  Session7Element('K', 'Potassium', 19, 4, 1, 'Alkali metal'),
  Session7Element('Rb', 'Rubidium', 37, 5, 1, 'Alkali metal'),
  Session7Element('Cs', 'Cesium', 55, 6, 1, 'Alkali metal'),
  Session7Element('F', 'Fluorine', 9, 2, 17, 'Halogen'),
  Session7Element('Cl', 'Chlorine', 17, 3, 17, 'Halogen'),
  Session7Element('Br', 'Bromine', 35, 4, 17, 'Halogen'),
  Session7Element('I', 'Iodine', 53, 5, 17, 'Halogen'),
  Session7Element('Mg', 'Magnesium', 12, 3, 2, 'Alkaline earth metal'),
  Session7Element('Al', 'Aluminium', 13, 3, 13, 'Post-transition metal'),
  Session7Element('Si', 'Silicon', 14, 3, 14, 'Metalloid'),
  Session7Element('P', 'Phosphorus', 15, 3, 15, 'Nonmetal'),
  Session7Element('S', 'Sulfur', 16, 3, 16, 'Nonmetal'),
  Session7Element('Ar', 'Argon', 18, 3, 18, 'Noble gas'),
];
Session7Element _element(int number) =>
    session7Elements.firstWhere((element) => element.number == number);
const session7Alkali = [3, 11, 19, 37, 55];
const session7Halogens = [9, 17, 35, 53];
const session7Period3 = [11, 12, 13, 14, 15, 16, 17, 18];

const session7Lessons = [
  (
    term: 'Reactivity',
    definition: 'How easily an element reacts.',
    example: 'Potassium reacts readily with water, showing that it is highly reactive.',
    importance: 'Understanding reactivity helps predict how elements behave and how to handle reactive substances safely.',
  ),
  (
    term: 'Chemical Reaction',
    definition: 'A process that changes substances into new substances.',
    example: 'Iron reacts with oxygen and moisture to form rust.',
    importance: 'Chemical reactions explain how new substances form in everyday processes and industrial production.',
  ),
  (
    term: 'Reactive',
    definition: 'Able to react easily with other substances.',
    example: 'Sodium reacts readily with water and therefore requires careful storage.',
    importance: 'Knowing whether a substance is reactive helps people predict changes and handle materials safely.',
  ),
  (
    term: 'Periodic Trend',
    definition: 'A pattern in the properties of elements.',
    example:
        'Across Period 3, atomic size generally decreases from left to right.',
    importance: 'Periodic trends help scientists compare elements and predict properties from their positions in the table.',
  ),
  (
    term: 'Reactivity Trend',
    definition:
        'A pattern showing how reactivity changes in the periodic table.',
    example: 'For alkali metals, reactivity generally increases from lithium down to cesium.',
    importance: 'Recognizing reactivity trends helps predict and compare how elements in a group behave.',
  ),
];

// Trends are qualitative and depend on the reaction and conditions.
// https://edu.rsc.org/download?ac=13383
// https://openstax.org/books/chemistry-2e/pages/18-1-periodicity
const _trendTitles = [
  'Alkali Metals · Group 1',
  'Halogens · Group 17',
  'Across Period 3',
];
const _trendInfo = [
  'Li → Na → K → Rb → Cs. Reactivity generally increases down Group 1 as the outer electron is more easily lost.',
  'F → Cl → Br → I. Reactivity generally decreases down Group 17 as attraction for an incoming electron becomes weaker.',
  'Atomic size generally decreases from left to right across Period 3. Reactivity has no single universal direction across a whole period: compare the families and reaction conditions.',
];

const session7Comparisons = [
  (
    a: 3,
    b: 19,
    correct: 19,
    trend: 0,
    prompt: 'Which is more reactive: Lithium or Potassium?',
    explanation: 'Potassium is below lithium in Group 1. Alkali-metal reactivity generally increases down the group because the outer electron is more easily lost.',
  ),
  (
    a: 11,
    b: 19,
    correct: 19,
    trend: 0,
    prompt: 'Which is more reactive: Sodium or Potassium?',
    explanation: 'Potassium is in Period 4, below sodium in Period 3. In Group 1, reactivity generally increases down the group.',
  ),
  (
    a: 9,
    b: 53,
    correct: 9,
    trend: 1,
    prompt: 'Which is more reactive: Fluorine or Iodine?',
    explanation: 'Fluorine is above iodine in Group 17. Halogen reactivity generally decreases down the group; fluorine attracts an incoming electron more strongly.',
  ),
  (
    a: 17,
    b: 35,
    correct: 17,
    trend: 1,
    prompt: 'Which is more reactive: Chlorine or Bromine?',
    explanation: 'Chlorine is above bromine in Group 17. Halogens generally become less reactive as you move down this group.',
  ),
  (
    a: 11,
    b: 12,
    correct: 11,
    trend: 2,
    prompt: 'Which reacts more readily with cold water: Sodium or Magnesium?',
    explanation: 'Sodium reacts more readily with cold water than magnesium. Both are Period 3 metals, but sodium is in Group 1 and magnesium is in Group 2. Reaction conditions and surface films matter.',
  ),
  (
    a: 17,
    b: 18,
    correct: 17,
    trend: 2,
    prompt:
        'Which is more reactive under ordinary conditions: Chlorine or Argon?',
    explanation: 'Chlorine is a reactive halogen; argon is a usually unreactive noble gas. Both are in Period 3. There is no single reactivity increase or decrease across an entire period.',
  ),
];

const session7Questions = [
  (
    prompt: 'Which is more reactive, Li or K?',
    answers: [
      'Li (Lithium)',
      'K (Potassium)',
      'Equally reactive',
      'Neither reacts',
    ],
    correct: 1,
    explanation: 'Potassium is below lithium in Group 1, where reactivity generally increases down the group.',
  ),
  (
    prompt: 'Which is more reactive, F or I?',
    answers: [
      'I (Iodine)',
      'Equally reactive',
      'F (Fluorine)',
      'Neither reacts',
    ],
    correct: 2,
    explanation: 'Fluorine is above iodine in Group 17, where reactivity generally decreases down the group.',
  ),
  (
    prompt: 'Which family contains highly reactive metals?',
    answers: ['Noble Gases', 'Alkali Metals', 'Halogens', 'Carbon Family'],
    correct: 1,
    explanation: 'Alkali metals are highly reactive Group 1 metals. Hydrogen is excluded from this family.',
  ),
  (
    prompt: 'Which family contains very unreactive gases?',
    answers: [
      'Halogens',
      'Alkali Metals',
      'Noble Gases',
      'Alkaline Earth Metals',
    ],
    correct: 2,
    explanation:
        'The familiar noble gases in Group 18 usually do not react easily.',
  ),
  (
    prompt: 'What does reactivity mean?',
    answers: [
      'How heavy an atom is.',
      'How easily an element reacts with other substances.',
      'The number of neutrons.',
      'The number of periods in the table.',
    ],
    correct: 1,
    explanation: 'Reactivity describes how easily an element reacts with other substances.',
  ),
];

/// Dragging an already placed card swaps occupied slots. A source card replaces
/// its destination and returns the displaced card to the tray, without loss.
class Session7Order {
  Session7Order(List<int> expected)
    : expected = List.unmodifiable(expected),
      _slots = List<int?>.filled(expected.length, null);
  final List<int> expected;
  final List<int?> _slots;
  bool checked = false;
  Map<String, dynamic> captureCheckpoint() => {
    'slots': _slots,
    'checked': checked,
  };

  void restoreCheckpoint(Map<String, dynamic> data) {
    _slots.setAll(0, List<int?>.from(data['slots']));
    checked = data['checked'];
  }

  List<int?> get slots => List.unmodifiable(_slots);
  bool get complete => _slots.every((value) => value != null);
  bool get correct =>
      checked &&
      complete &&
      List.generate(
        expected.length,
        (index) => _slots[index] == expected[index],
      ).every((match) => match);
  void place(int number, int slot) {
    if (!expected.contains(number)) throw ArgumentError.value(number, 'number');
    RangeError.checkValidIndex(slot, _slots, 'slot');
    final old = _slots.indexOf(number);
    final displaced = _slots[slot];
    if (old >= 0) _slots[old] = displaced;
    _slots[slot] = number;
    checked = false;
  }

  void remove(int number) {
    final old = _slots.indexOf(number);
    if (old >= 0) {
      _slots[old] = null;
      checked = false;
    }
  }

  bool? check() {
    if (!complete || checked) return null;
    checked = true;
    return correct;
  }

  void retry() {
    for (var index = 0; index < _slots.length; index++) {
      if (_slots[index] != expected[index]) _slots[index] = null;
    }
    checked = false;
  }

  void reset() {
    _slots.fillRange(0, _slots.length, null);
    checked = false;
  }
}

enum _Activity { overview, learn, explore, simulate, play }

typedef _OrderCard = ({int family, int number});

class Session7Screen extends StatefulWidget {
  const Session7Screen({super.key, this.soundPlayer, this.random});
  @visibleForTesting
  final Future<void> Function(String file)? soundPlayer;
  @visibleForTesting
  final math.Random? random;
  @override
  State<Session7Screen> createState() => _Session7ScreenState();
}

class _Session7ScreenState extends State<Session7Screen>
    with SessionTracking<Session7Screen> {
  @override
  Iterable<int> get startedActivities => [
    if (_activity != _Activity.overview) _activity.index - 1,
  ];

  @override
  Map<String, dynamic> captureCheckpoint() => {
    'activity': _activity.name,
    'lesson': _lesson,
    'trend': _trend,
    'comparison': _comparison,
    'sortFamily': _sortFamily,
    'selectedCard': _selectedCard,
    'question': _question,
    'results': _results,
    'read': _read.toList(),
    'comparisonAnswers': [
      for (final entry in _comparisonAnswers.entries) [entry.key, entry.value],
    ],
    'sortFeedback': _sortFeedback,
    'answers': _answers,
    'answerOrders': _answerOrders,
    'orders': [for (final item in _orders) item.captureCheckpoint()],
    'trays': _trays,
  };

  @override
  void restoreCheckpoint(Map<String, dynamic> data) {
    _activity = _Activity.values.byName(data['activity']);
    _lesson = data['lesson'];
    _trend = data['trend'];
    _comparison = data['comparison'];
    _sortFamily = data['sortFamily'];
    _selectedCard = data['selectedCard'];
    _question = data['question'];
    _results = data['results'];
    _read
      ..clear()
      ..addAll(List<int>.from(data['read']));
    _comparisonAnswers
      ..clear()
      ..addEntries([
        for (final pair in data['comparisonAnswers'])
          MapEntry(pair[0] as int, pair[1] as int),
      ]);
    _sortFeedback.setAll(0, List<String?>.from(data['sortFeedback']));
    _answers
      ..clear()
      ..addAll(List<int>.from(data['answers']));
    _answerOrders = [
      for (final row in data['answerOrders']) List<int>.from(row),
    ];
    for (var i = 0; i < _orders.length; i++) {
      _orders[i].restoreCheckpoint(data['orders'][i]);
    }
    for (var i = 0; i < _trays.length; i++) {
      _trays[i] = List<int>.from(data['trays'][i]);
    }
  }

  @override
  int get sessionNumber => 7;

  @override
  List<double> get activityProgress => [
    _read.length / 5,
    _comparisonAnswers.length / session7Comparisons.length,
    _orders[0].correct ? 1 : 0,
    _results ? 1 : _question / 5,
  ];

  _Activity _activity = _Activity.overview;
  int _lesson = 0;
  final _read = <int>{};
  int _trend = 0;
  int _animationVersion = 0;
  int _comparison = 0;
  final _comparisonAnswers = <int, int>{};
  late final math.Random _random = widget.random ?? math.Random();
  final _orders = [
    Session7Order(session7Alkali),
    Session7Order(session7Halogens.reversed.toList()),
  ];
  late final _trays = [
    List<int>.of(session7Alkali)..shuffle(_random),
    List<int>.of(session7Halogens)..shuffle(_random),
  ];
  final _sortFeedback = <String?>[null, null];
  int _sortFamily = 0;
  int? _selectedCard;
  Session7Order get _order => _orders[_sortFamily];
  int _question = 0;
  late List<List<int>> _answerOrders = _shuffleAnswers();
  final _answers = <int>[];
  bool _results = false;
  ForegroundAudioPlayer? _audio;
  double _scale = 1;
  bool get _answered => _answers.length > _question;
  int get _score =>
      _answers
          .asMap()
          .entries
          .where((entry) => entry.value == session7Questions[entry.key].correct)
          .length *
      10;
  int get _completed => [
    _read.length == 5,
    _comparisonAnswers.length == session7Comparisons.length,
    _orders[0].correct,
    _results,
  ].where((done) => done).length;
  List<List<int>> _shuffleAnswers() => [
    for (var index = 0; index < 5; index++) [0, 1, 2, 3]..shuffle(_random),
  ];

  @override
  void dispose() {
    _audio?.dispose();
    super.dispose();
  }

  Future<void> _sound(bool correct) async {
    final file = correct ? 'success.MP3' : 'wrong.MP3';
    try {
      if (widget.soundPlayer case final player?) {
        await player(file);
      } else {
        await (_audio ??= ForegroundAudioPlayer()).play(AssetSource('audio/$file'));
      }
    } catch (_) {
      /* Feedback and controls remain available without audio. */
    }
  }

  void _mode(_Activity activity) => setState(() {
    _activity = activity;
    if (activity == _Activity.explore) {
      _trend = session7Comparisons[_comparison].trend;
    } else if (activity == _Activity.simulate) {
      _trend = _sortFamily;
    }
  });
  void _setLesson(int lesson) => setState(() {
    _lesson = lesson;
    _trend = lesson == 3 ? 2 : 0;
  });
  void _chooseComparison(int index) => setState(() {
    _comparison = index;
    _trend = session7Comparisons[index].trend;
  });
  void _compare(int number) {
    if (_comparisonAnswers.containsKey(_comparison)) return;
    setState(() => _comparisonAnswers[_comparison] = number);
    _sound(number == session7Comparisons[_comparison].correct);
  }

  void _chooseSortFamily(int family) => setState(() {
    _sortFamily = family;
    _trend = family;
    _selectedCard = null;
  });
  void _place(_OrderCard card, int slot) {
    if (card.family != _sortFamily) return;
    setState(() {
      _order.place(card.number, slot);
      _selectedCard = null;
      _sortFeedback[_sortFamily] = null;
    });
  }

  void _return(_OrderCard card) {
    if (card.family != _sortFamily) return;
    setState(() {
      _order.remove(card.number);
      _selectedCard = null;
      _sortFeedback[_sortFamily] = null;
    });
  }

  String _pattern(int family) => family == 0
      ? 'Reactivity generally increases down Group 1: Li → Na → K → Rb → Cs.'
      : 'Halogen reactivity generally decreases down Group 17. From less to more reactive: I → Br → Cl → F.';
  void _checkOrder() {
    final correct = _order.check();
    if (correct == null) return;
    setState(
      () => _sortFeedback[_sortFamily] =
          '${correct ? '✓ Correct order!' : '✗ Not quite. Rearrange the cards.'} ${_pattern(_sortFamily)}',
    );
    _sound(correct);
  }

  void _retryOrder() => setState(() {
    _order.retry();
    _selectedCard = null;
    _sortFeedback[_sortFamily] =
        'Correct positions kept. Arrange the remaining cards.';
  });
  void _resetOrder() => setState(() {
    _order.reset();
    _trays[_sortFamily].shuffle(_random);
    _selectedCard = null;
    _sortFeedback[_sortFamily] = null;
  });
  void _answer(int index) {
    if (_answered || _results) return;
    setState(() => _answers.add(index));
    _sound(index == session7Questions[_question].correct);
  }

  void _nextQuestion() => setState(() {
    if (!_answered) return;
    if (_question == 4) {
      _results = true;
    } else {
      _question++;
    }
  });
  void _replay() => setState(() {
    _question = 0;
    _answers.clear();
    _results = false;
    _answerOrders = _shuffleAnswers();
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: false,
    backgroundColor: const Color(0xFF020929),
    body: SafeArea(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            '${_assets}Picture10.png',
            fit: BoxFit.cover,
            excludeFromSemantics: true,
          ),
          const ColoredBox(color: Color(0xBB010B32)),
          LayoutBuilder(
            builder: (context, constraints) {
              _scale = math.min(
                constraints.maxWidth / 1120,
                constraints.maxHeight / 660,
              );
              return FittedBox(
                child: SizedBox(
                  key: const ValueKey('session7-artboard'),
                  width: constraints.maxWidth / _scale,
                  height: constraints.maxHeight / _scale,
                  child: Column(
                    children: [
                      SizedBox(height: 86, child: _header()),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: _content(),
                        ),
                      ),
                      SizedBox(height: 54, child: _navigation()),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );

  Widget _header() => Padding(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
    child: Row(
      children: [
        _imageNavigation(
          'Back',
          'back_button.png',
          () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(width: 12),
        const Icon(Icons.science_outlined, color: _cyan, size: 49),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _line('SESSION 7  /  THE PERIODIC TABLE', color: _cyan, size: 15),
              Expanded(
                child: _line(
                  'Reactivity and Periodic Trends',
                  size: 32,
                  italic: true,
                ),
              ),
              _line(
                'Compare positions, reactivity, and periodic patterns.',
                size: 14,
                color: const Color(0xFFDAECFF),
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 244,
          height: 46,
          child: _Panel(
            color: _cyan,
            child: Row(
              children: [
                const Icon(Icons.insights, color: _cyan, size: 22),
                const SizedBox(width: 8),
                Expanded(child: _line('Session 7 progress', size: 14)),
                _line(
                  '$_completed / 4',
                  key: const ValueKey('session7-progress'),
                  color: _cyan,
                  size: 19,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        _imageNavigation(
          'Home',
          'home_button.png',
          () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ],
    ),
  );

  Widget _imageNavigation(String label, String file, VoidCallback onTap) =>
      Semantics(
        label: label,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(40),
          child: SizedBox.square(
            dimension: 62,
            child: Image.asset(
              'assets/session3/$file',
              excludeFromSemantics: true,
            ),
          ),
        ),
      );

  Widget _navigation() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    child: Row(
      children: [
        for (final activity in _Activity.values) ...[
          if (activity.index > 0) const SizedBox(width: 10),
          Expanded(
            child: _button(
              [
                'LAB OVERVIEW',
                'LEARN',
                'EXPLORE',
                'SIMULATE',
                'PLAY',
              ][activity.index],
              () => _mode(activity),
              key: ValueKey('session7-${activity.name}-button'),
              color: [_cyan, _cyan, _green, _purple, _gold][activity.index],
              selected: _activity == activity,
            ),
          ),
        ],
      ],
    ),
  );

  Widget _title(String text, IconData icon, Color color) => Container(
    height: 37,
    padding: const EdgeInsets.symmetric(horizontal: 8),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      gradient: LinearGradient(
        colors: [color.withValues(alpha: .36), color.withValues(alpha: .03)],
      ),
    ),
    child: Row(
      children: [
        Icon(icon, color: Colors.white, size: 25),
        const SizedBox(width: 8),
        Expanded(child: _line(text, size: 23, italic: true)),
      ],
    ),
  );

  Widget _content() {
    final content = switch (_activity) {
      _Activity.overview => _overview(),
      _Activity.play => _play(),
      _ => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 48, child: _trendPanel()),
          const SizedBox(width: 14),
          Expanded(
            flex: 52,
            child: switch (_activity) {
              _Activity.learn => _learn(),
              _Activity.explore => _explore(),
              _ => _simulate(),
            },
          ),
        ],
      ),
    };
    return KeyedSubtree(
      key: ValueKey('session7-${_activity.name}-activity'),
      child: content,
    );
  }

  Widget _overview() => Column(
    children: [
      Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 38,
              child: _Panel(
                color: _cyan,
                child: Column(
                  children: [
                    _title('Learning Objectives', Icons.menu_book, _cyan),
                    for (final objective in [
                      'Explain the relationship between an element’s position and its chemical reactivity.',
                      'Compare the reactivity of selected elements and identify patterns across groups and periods.',
                      'Demonstrate awareness of the importance of chemical reactivity in everyday materials and substances.',
                    ])
                      Expanded(child: _paragraph('• $objective', size: 18)),
                    SizedBox(
                      height: 33,
                      child: _button(
                        'Learn 5 scientific terms',
                        () => _mode(_Activity.learn),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 30,
              child: _Panel(
                color: _green,
                child: Column(
                  children: [
                    _title('Compare Elements', Icons.search, _green),
                    Expanded(
                      child: Row(
                        children: [
                          for (final number in [3, 19])
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(7),
                                child: _picture(number),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 68,
                      child: _paragraph(
                        'Which is more reactive: Lithium or Potassium?\nUse the group and period positions as clues.',
                        size: 18,
                      ),
                    ),
                    SizedBox(
                      height: 33,
                      child: _button(
                        'Compare and explain',
                        () => _mode(_Activity.explore),
                        color: _green,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 32,
              child: _Panel(
                color: _purple,
                child: Column(
                  children: [
                    _title(
                      'Arrange Reactivity',
                      Icons.science_outlined,
                      _purple,
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          for (final number in session7Alkali)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: _picture(number, small: true),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _paragraph(
                        'Arrange Li, Na, K, Rb, and Cs from less reactive to more reactive. Check the order and explain the pattern.',
                        size: 18,
                      ),
                    ),
                    _line(
                      _orders[0].correct
                          ? 'Alkali-metal order completed ✓'
                          : '5 cards · drag, swap, and retry',
                      size: 15,
                      color: _purple,
                    ),
                    const SizedBox(height: 9),
                    SizedBox(
                      height: 33,
                      child: _button(
                        'Start arranging',
                        () => _mode(_Activity.simulate),
                        color: _purple,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        height: 160,
        child: _Panel(
          color: _gold,
          child: Row(
            children: [
              SizedBox(
                width: 120,
                child: Image.asset(
                  '${_assets}atom_mascot.png',
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _title(
                      'React or Not?',
                      Icons.sports_esports_outlined,
                      _gold,
                    ),
                    Expanded(
                      child: _paragraph(
                        'Use reactivity and family clues to answer five questions.\nEarn points as you discover periodic patterns.',
                        size: 20,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              SizedBox(
                width: 210,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _line('Score: $_score / 50', color: _gold, size: 24),
                    const SizedBox(height: 9),
                    _line('${_answers.length} / 5 answered', size: 16),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 37,
                      child: _button(
                        _results ? 'View results' : 'Play React or Not?',
                        () => _mode(_Activity.play),
                        color: _gold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _trendPanel() => _Panel(
    color: _cyan,
    child: Column(
      children: [
        _title('Reactivity and Trends', Icons.trending_up, _cyan),
        const SizedBox(height: 8),
        SizedBox(
          height: 34,
          child: Row(
            children: [
              for (var index = 0; index < 3; index++) ...[
                if (index > 0) const SizedBox(width: 7),
                Expanded(
                  child: _button(
                    ['Alkali Metals', 'Halogens', 'Period 3'][index],
                    () => setState(() => _trend = index),
                    key: ValueKey('session7-trend-tab-$index'),
                    color: index == 1 ? _green : _cyan,
                    selected: _trend == index,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 7),
        _line(
          _trendTitles[_trend],
          key: const ValueKey('session7-trend-title'),
          size: 22,
          color: _cyan,
        ),
        Expanded(
          child: _TrendAnimation(
            key: ValueKey('trend-$_trend-$_animationVersion'),
            trend: _trend,
          ),
        ),
        SizedBox(
          height: 86,
          child: _paragraph(
            _trendInfo[_trend],
            key: const ValueKey('session7-trend-explanation'),
            size: 18,
            color: const Color(0xFFB7EFFF),
          ),
        ),
        _line(
          'General patterns · actual reactions depend on conditions.',
          size: 12,
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 33,
          child: _button(
            'Replay trend animation',
            () => setState(() => _animationVersion++),
            key: const ValueKey('session7-replay-trend'),
          ),
        ),
      ],
    ),
  );

  Widget _learn() {
    final lesson = session7Lessons[_lesson];
    return _Panel(
      color: _cyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title('Scientific Words', Icons.menu_book, _cyan),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: _line(
                  '${_lesson + 1} / 5 · ${lesson.term}',
                  key: const ValueKey('session7-lesson-title'),
                  size: 24,
                  color: _cyan,
                ),
              ),
              _line('${_read.length} read', size: 14),
            ],
          ),
          Expanded(
            flex: 3,
            child: _paragraph(
              'Definition: ${lesson.definition}',
              key: const ValueKey('session7-definition'),
              size: 23,
            ),
          ),
          Expanded(
            flex: 4,
            child: _paragraph('Real-life example: ${lesson.example}', size: 23),
          ),
          Expanded(
            flex: 3,
            child: _paragraph(
              'Why it matters: ${lesson.importance}',
              size: 22,
              color: const Color(0xFFB7EFFF),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 37,
            child: Row(
              children: [
                Expanded(
                  child: _button(
                    'Previous',
                    _lesson == 0 ? null : () => _setLesson(_lesson - 1),
                    key: const ValueKey('session7-lesson-previous'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _button(
                    _lesson == 4 ? 'Finish learning' : 'Read & continue',
                    () {
                      final last = _lesson == 4;
                      setState(() => _read.add(_lesson));
                      if (last) {
                        _mode(_Activity.explore);
                        _chooseComparison(_comparison);
                      } else {
                        _setLesson(_lesson + 1);
                      }
                    },
                    key: const ValueKey('session7-lesson-next'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _explore() {
    final comparison = session7Comparisons[_comparison];
    final selected = _comparisonAnswers[_comparison];
    return _Panel(
      color: _green,
      child: Column(
        children: [
          _title('Which Is More Reactive?', Icons.search, _green),
          const SizedBox(height: 7),
          _line(
            'Comparison ${_comparison + 1} / ${session7Comparisons.length}',
            key: const ValueKey('session7-comparison-progress'),
            size: 19,
            color: _green,
          ),
          SizedBox(
            height: 62,
            child: _paragraph(
              comparison.prompt,
              key: const ValueKey('session7-comparison-question'),
              size: 23,
            ),
          ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final number in [comparison.a, comparison.b]) ...[
                  if (number == comparison.b) const SizedBox(width: 10),
                  Expanded(
                    child: _compareCard(number, selected, comparison.correct),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            height: 109,
            child: Semantics(
              liveRegion: true,
              child: _paragraph(
                selected == null
                    ? 'Tap an element to choose your answer. Compare its group and period, then use the selected trend.'
                    : '${selected == comparison.correct ? '✓ Correct!' : '✗ Not quite.'} ${_element(comparison.correct).name} is more reactive in this comparison. ${comparison.explanation}',
                key: const ValueKey('session7-comparison-feedback'),
                size: 18,
                color: selected == null
                    ? Colors.white
                    : selected == comparison.correct
                    ? _green
                    : _red,
              ),
            ),
          ),
          SizedBox(
            height: 35,
            child: Row(
              children: [
                Expanded(
                  child: _button(
                    'Previous',
                    _comparison == 0
                        ? null
                        : () => _chooseComparison(_comparison - 1),
                    key: const ValueKey('session7-comparison-previous'),
                    color: _green,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: _button(
                    'Try Again',
                    selected == null
                        ? null
                        : () => setState(
                            () => _comparisonAnswers.remove(_comparison),
                          ),
                    key: const ValueKey('session7-comparison-retry'),
                    color: _green,
                  ),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: _button(
                    _comparison == session7Comparisons.length - 1
                        ? 'First pair'
                        : 'Next pair',
                    () => _chooseComparison(
                      (_comparison + 1) % session7Comparisons.length,
                    ),
                    key: const ValueKey('session7-comparison-next'),
                    color: _green,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _compareCard(int number, int? selected, int correct) {
    final element = _element(number);
    final color = selected == null
        ? _cyan
        : number == correct
        ? _green
        : number == selected
        ? _red
        : _cyan;
    return Semantics(
      button: true,
      enabled: selected == null,
      label: 'Choose ${element.name}',
      child: InkWell(
        key: ValueKey('session7-compare-$number'),
        onTap: selected == null ? () => _compare(number) : null,
        child: _Panel(
          color: color,
          padding: const EdgeInsets.all(7),
          child: Column(
            children: [
              Expanded(child: _picture(number)),
              _line('${element.name} (${element.symbol})', size: 22),
              _line('Atomic number: ${element.number}', size: 15),
              _line(
                'Period ${element.period} · Group ${element.group}',
                key: ValueKey('session7-compare-position-$number'),
                size: 17,
                color: color,
              ),
              _line(
                selected == null
                    ? 'Tap to choose'
                    : number == correct
                    ? '✓ More reactive'
                    : 'Compare the explanation',
                size: 13,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _simulate() {
    final order = _order;
    final slots = order.slots;
    final remaining = _trays[_sortFamily]
        .where((number) => !slots.contains(number))
        .toList();
    return _Panel(
      color: _purple,
      child: Column(
        children: [
          _title('Arrange the Elements', Icons.science_outlined, _purple),
          const SizedBox(height: 7),
          SizedBox(
            height: 31,
            child: Row(
              children: [
                for (var family = 0; family < 2; family++) ...[
                  if (family > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _button(
                      family == 0 ? 'Alkali Metals' : 'Halogens',
                      () => _chooseSortFamily(family),
                      key: ValueKey('session7-sort-family-$family'),
                      color: _purple,
                      selected: _sortFamily == family,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 61,
            child: DragTarget<_OrderCard>(
              key: const ValueKey('session7-order-tray'),
              onWillAcceptWithDetails: (details) =>
                  details.data.family == _sortFamily,
              onAcceptWithDetails: (details) => _return(details.data),
              builder: (context, candidates, rejected) => Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: _cyan.withValues(
                    alpha: candidates.isEmpty ? .04 : .18,
                  ),
                ),
                child: remaining.isEmpty
                    ? Center(
                        child: _line(
                          'All cards placed · drag a card here to return it',
                          size: 14,
                          color: _cyan,
                        ),
                      )
                    : Row(
                        children: [
                          for (
                            var index = 0;
                            index < remaining.length;
                            index++
                          ) ...[
                            if (index > 0) const SizedBox(width: 6),
                            Expanded(child: _orderCard(remaining[index])),
                          ],
                        ],
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 29,
            child: _line(
              'Less reactive at 1 → more reactive at ${slots.length}',
              size: 17,
              color: _gold,
            ),
          ),
          Expanded(
            child: Column(
              children: [
                for (var slot = 0; slot < slots.length; slot++) ...[
                  if (slot > 0) const SizedBox(height: 5),
                  Expanded(
                    child: DragTarget<_OrderCard>(
                      onWillAcceptWithDetails: (details) =>
                          details.data.family == _sortFamily,
                      onAcceptWithDetails: (details) =>
                          _place(details.data, slot),
                      builder: (context, candidates, rejected) => InkWell(
                        key: ValueKey('session7-order-slot-$slot'),
                        onTap: () {
                          if (_selectedCard != null) {
                            _place((
                              family: _sortFamily,
                              number: _selectedCard!,
                            ), slot);
                          }
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(11),
                            color: _purple.withValues(
                              alpha: candidates.isEmpty ? .09 : .3,
                            ),
                            border: Border.all(
                              color: order.checked
                                  ? order.correct ||
                                            slots[slot] == order.expected[slot]
                                        ? _green
                                        : _red
                                  : candidates.isEmpty
                                  ? _purple
                                  : Colors.white,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 30,
                                child: _line(
                                  '${slot + 1}',
                                  size: 22,
                                  color: _gold,
                                ),
                              ),
                              Expanded(
                                child: slots[slot] == null
                                    ? Center(
                                        child: _line(
                                          'Drop an element here',
                                          size: 16,
                                        ),
                                      )
                                    : _orderCard(slots[slot]!, placed: true),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            height: 66,
            child: Semantics(
              liveRegion: true,
              child: _paragraph(
                _sortFeedback[_sortFamily] ?? 'Fill every position, then check the order. Drag placed cards to swap them, or tap a card and a position.',
                key: const ValueKey('session7-order-feedback'),
                size: 17,
                color: order.checked
                    ? order.correct
                          ? _green
                          : _red
                    : Colors.white,
              ),
            ),
          ),
          SizedBox(
            height: 35,
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: _button(
                    'Check Order',
                    order.complete && !order.checked ? _checkOrder : null,
                    key: const ValueKey('session7-check-order'),
                    color: _green,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _button(
                    'Retry',
                    order.checked && !order.correct ? _retryOrder : null,
                    key: const ValueKey('session7-retry-order'),
                    color: _purple,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _button(
                    'Reset',
                    _resetOrder,
                    key: const ValueKey('session7-reset-order'),
                    color: _purple,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderCard(int number, {bool placed = false}) {
    final element = _element(number);
    Widget card() => Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: _cyan.withValues(alpha: .08),
        border: Border.all(
          color: _selectedCard == number ? _gold : _cyan.withValues(alpha: .55),
        ),
      ),
      child: placed
          ? Row(
              children: [
                SizedBox(width: 35, child: _picture(number, small: true)),
                const SizedBox(width: 8),
                Expanded(
                  child: _line('${element.symbol} · ${element.name}', size: 18),
                ),
                Flexible(
                  child: _line(
                    'P${element.period} · G${element.group}',
                    size: 13,
                  ),
                ),
              ],
            )
          : _picture(number, small: true),
    );
    return Semantics(
      label:
          '${element.name}, Period ${element.period}, Group ${element.group}',
      button: true,
      child: Draggable<_OrderCard>(
        key: ValueKey('session7-${placed ? 'placed' : 'source'}-$number'),
        data: (family: _sortFamily, number: number),
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: 90 * _scale,
            height: 55 * _scale,
            child: FittedBox(
              child: SizedBox(
                width: 90,
                height: 55,
                child: _picture(number, small: true),
              ),
            ),
          ),
        ),
        childWhenDragging: Opacity(opacity: .25, child: card()),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            if (placed && _selectedCard != null && _selectedCard != number) {
              _place((
                family: _sortFamily,
                number: _selectedCard!,
              ), _order.slots.indexOf(number));
            } else {
              setState(() => _selectedCard = number);
            }
          },
          child: card(),
        ),
      ),
    );
  }

  Widget _picture(int number, {bool small = false}) {
    final file = switch (number) {
      3 => small ? 'lithium_trend_card.png' : 'lithium_compare_card.png',
      11 => 'sodium_trend_card.png',
      19 => small ? 'potassium_trend_card.png' : 'potassium_compare_card.png',
      37 => 'rubidium_trend_card.png',
      55 => 'cesium_trend_card.png',
      _ => null,
    };
    final element = _element(number);
    if (file != null) {
      return Image.asset(
        '$_assets$file',
        fit: BoxFit.contain,
        semanticLabel: '${element.symbol}, ${element.name}',
      );
    }
    return AspectRatio(
      aspectRatio: 1,
      child: ElementTile(
        number: number,
        symbol: element.symbol,
        category: element.category,
      ),
    );
  }

  Widget _play() {
    final question = session7Questions[_question];
    final correct = _answered && _answers[_question] == question.correct;
    return _Panel(
      color: _gold,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _line(
                        _results
                            ? 'React or Not? · Complete!'
                            : 'React or Not? · Question ${_question + 1} / 5',
                        key: const ValueKey('session7-question-progress'),
                        size: 26,
                        color: _gold,
                        italic: true,
                      ),
                    ),
                    _line(
                      'Score: $_score / 50',
                      key: const ValueKey('session7-score'),
                      size: 24,
                      color: _gold,
                    ),
                  ],
                ),
                if (_results)
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.emoji_events, color: _gold, size: 75),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _paragraph(
                            'Final score: $_score / 50\n${_score ~/ 10} of 5 correct\n${_score == 50 ? 'Excellent trend spotting!' : 'Review the patterns, then try again!'}',
                            key: const ValueKey('session7-results'),
                            size: 27,
                          ),
                        ),
                      ],
                    ),
                  )
                else ...[
                  Expanded(
                    flex: 2,
                    child: _paragraph(
                      question.prompt,
                      key: const ValueKey('session7-question'),
                      size: 31,
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Column(
                      children: [
                        for (var row = 0; row < 2; row++) ...[
                          if (row > 0) const SizedBox(height: 8),
                          Expanded(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var col = 0; col < 2; col++) ...[
                                  if (col > 0) const SizedBox(width: 8),
                                  Expanded(
                                    child: _button(
                                      question
                                          .answers[_answerOrders[_question][row *
                                              2 +
                                          col]],
                                      _answered
                                          ? null
                                          : () => _answer(
                                              _answerOrders[_question][row * 2 +
                                                  col],
                                            ),
                                      key: ValueKey(
                                        'session7-answer-${_answerOrders[_question][row * 2 + col]}',
                                      ),
                                      wrap: true,
                                      color: !_answered
                                          ? _gold
                                          : _answerOrders[_question][row * 2 +
                                                    col] ==
                                                question.correct
                                          ? _green
                                          : _answerOrders[_question][row * 2 +
                                                    col] ==
                                                _answers[_question]
                                          ? _red
                                          : _gold,
                                      selected:
                                          _answered &&
                                          _answerOrders[_question][row * 2 +
                                                  col] ==
                                              question.correct,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  height: 65,
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: _paragraph(
                            _results
                                ? 'Replay to try a new answer order.'
                                : !_answered
                                ? 'Choose an answer. Correct answers earn 10 points.'
                                : '${correct ? '✓ Correct! +10 points.' : '✗ Not quite.'} ${question.explanation}',
                            key: const ValueKey('session7-play-feedback'),
                            size: 18,
                            color: !_answered || _results
                                ? Colors.white
                                : correct
                                ? _green
                                : _red,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 190,
                        child: _button(
                          _results
                              ? 'Play Again'
                              : _question == 4
                              ? 'See Results'
                              : 'Next Question',
                          _results
                              ? _replay
                              : _answered
                              ? _nextQuestion
                              : null,
                          key: const ValueKey('session7-next-question'),
                          color: _gold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          SizedBox(
            width: 210,
            child: Column(
              children: [
                _line('REACT OR NOT?', size: 20, color: _gold),
                Expanded(
                  flex: 3,
                  child: Image.asset(
                    '${_assets}atom_mascot.png',
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                ),
                Expanded(
                  child: _paragraph(
                    'Position → Pattern → Prediction\nCompare families and reaction conditions.',
                    size: 19,
                  ),
                ),
                _line(
                  '${_answers.length} / 5 answered',
                  size: 17,
                  color: _gold,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendAnimation extends StatefulWidget {
  const _TrendAnimation({super.key, required this.trend});
  final int trend;
  @override
  State<_TrendAnimation> createState() => _TrendAnimationState();
}

class _TrendAnimationState extends State<_TrendAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );
  @override
  void initState() {
    super.initState();
    _animation.forward();
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => _animation.forward(from: 0),
    child: AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final time = MediaQuery.disableAnimationsOf(context)
            ? 1.0
            : _animation.value;
        if (widget.trend == 2) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _line('Same horizontal row: Period 3', size: 18, color: _cyan),
              const SizedBox(height: 12),
              SizedBox(
                height: 66,
                child: Row(
                  children: [
                    for (final number in session7Period3)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Column(
                            children: [
                              Expanded(
                                child: ElementTile(
                                  number: number,
                                  symbol: _element(number).symbol,
                                  category: _element(number).category,
                                ),
                              ),
                              _line(
                                'G${_element(number).group}',
                                size: 10,
                                color: _cyan,
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 17,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      '${_assets}reactivity_scale.png',
                      fit: BoxFit.fill,
                      excludeFromSemantics: true,
                    ),
                    Align(
                      alignment: Alignment(-1 + 2 * time, 0),
                      child: const Icon(Icons.circle, color: _gold, size: 13),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _line(
                'Atomic size generally decreases →',
                size: 18,
                color: _gold,
              ),
              const SizedBox(height: 7),
              _line(
                'This arrow shows atomic size, not a universal reactivity scale.',
                size: 12,
              ),
            ],
          );
        }
        final numbers = widget.trend == 0 ? session7Alkali : session7Halogens;
        final active = (time * numbers.length).floor().clamp(
          0,
          numbers.length - 1,
        );
        return Row(
          children: [
            Expanded(
              child: Column(
                children: [
                  for (var index = 0; index < numbers.length; index++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: AnimatedContainer(
                          key: ValueKey(
                            'session7-trend-element-${numbers[index]}',
                          ),
                          duration: const Duration(milliseconds: 140),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: active == index
                                ? _gold.withValues(alpha: .2)
                                : _cyan.withValues(alpha: .05),
                            border: Border.all(
                              color: active == index
                                  ? _gold
                                  : _cyan.withValues(alpha: .45),
                              width: active == index ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 43,
                                child: ElementTile(
                                  number: numbers[index],
                                  symbol: _element(numbers[index]).symbol,
                                  category: _element(numbers[index]).category,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 3,
                                child: _line(
                                  _element(numbers[index]).name,
                                  size: 20,
                                ),
                              ),
                              Expanded(
                                flex: 2,
                                child: _line(
                                  'P${_element(numbers[index]).period} · G${_element(numbers[index]).group}',
                                  size: 14,
                                  color: _cyan,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 9),
            SizedBox(
              width: 83,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _line('Down', size: 18, color: _gold),
                  Transform.translate(
                    offset: Offset(0, math.sin(time * 4 * math.pi) * 4),
                    child: SizedBox(
                      width: 25,
                      height: 56,
                      child: Image.asset(
                        '${_assets}reactivity_trend_arrow.png',
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 55,
                    child: _paragraph(
                      widget.trend == 0 ? 'More\nreactive' : 'Less\nreactive',
                      size: 20,
                      color: _gold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

// Existing Session 3 visual helpers; earlier sessions remain unchanged.
Widget _line(
  String value, {
  Key? key,
  double size = 18,
  Color color = Colors.white,
  bool italic = false,
}) => FittedBox(
  fit: BoxFit.scaleDown,
  alignment: Alignment.centerLeft,
  child: Text(
    value,
    key: key,
    maxLines: 1,
    style: TextStyle(
      color: color,
      fontSize: size,
      height: 1.12,
      fontWeight: FontWeight.w800,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
    ),
  ),
);

Widget _paragraph(
  String value, {
  Key? key,
  double size = 18,
  Color color = Colors.white,
}) => LayoutBuilder(
  builder: (context, constraints) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: SizedBox(
      width: constraints.maxWidth.isFinite ? constraints.maxWidth : 350,
      child: Text(
        value,
        key: key,
        style: TextStyle(
          fontSize: size,
          color: color,
          height: 1.25,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  ),
);

Widget _button(
  String label,
  VoidCallback? onTap, {
  Key? key,
  Color color = _cyan,
  bool selected = false,
  bool wrap = false,
}) => Semantics(
  button: true,
  enabled: onTap != null,
  selected: selected,
  child: Material(
    color: Colors.transparent,
    child: InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withValues(alpha: onTap != null || selected ? 1 : .5),
            width: selected ? 2.5 : 1.5,
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: selected ? .48 : .20),
              const Color(0xFF07153E),
            ],
          ),
          boxShadow: selected
              ? [BoxShadow(color: color.withValues(alpha: .3), blurRadius: 8)]
              : null,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) => FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: wrap ? constraints.maxWidth : null,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: wrap ? 3 : 1,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: wrap ? 22 : 18,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

class _Panel extends StatelessWidget {
  const _Panel({
    required this.child,
    required this.color,
    this.padding = const EdgeInsets.all(11),
  });
  final Widget child;
  final Color color;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: color, width: 2),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(const Color(0xFF041144), color, .10)!,
          const Color(0xF5020826),
        ],
      ),
      boxShadow: [
        BoxShadow(
          color: color.withValues(alpha: .26),
          blurRadius: 9,
          spreadRadius: 1,
        ),
      ],
    ),
    child: child,
  );
}
