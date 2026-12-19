import 'dart:convert';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'audio_balance.dart';
import 'package:flutter/material.dart';

import 'student_profile.dart';
import 'package:flutter/services.dart';

import 'element_tile.dart';
import 'learn.dart' show ElementData;
import 'periodic_table_layout.dart';

const _cyan = Color(0xFF0DE5FF);
const _green = Color(0xFF43FF96);
const _purple = Color(0xFFDA83FF);
const _gold = Color(0xFFFFC53D);
const _assets = 'assets/session3/';
const _periodColors = [
  Color(0xFFFF6986),
  Color(0xFFFFAD55),
  Color(0xFFFFE45F),
  Color(0xFF65F899),
  Color(0xFF51DBFF),
  Color(0xFFB39BFF),
  Color(0xFFF299DF),
];

int session3Period(int number) {
  RangeError.checkValueInInterval(number, 1, 118, 'number');
  return [2, 10, 18, 36, 54, 86, 118].indexWhere((end) => number <= end) + 1;
}

/// Neutral ground-state shell populations. Fill subshells in energy order,
/// then account for ground-state exceptions (including Pd's empty fifth shell).
/// Reference: https://en.wikipedia.org/wiki/Electron_shell#List_of_elements_with_electrons_per_shell
/// Configurations above Z=108 are predictions.
List<int> session3Shells(int number) {
  RangeError.checkValueInInterval(number, 1, 118, 'number');
  const exceptions = <int, List<int>>{
    24: [2, 8, 13, 1],
    29: [2, 8, 18, 1],
    41: [2, 8, 18, 12, 1],
    42: [2, 8, 18, 13, 1],
    44: [2, 8, 18, 15, 1],
    45: [2, 8, 18, 16, 1],
    46: [2, 8, 18, 18],
    47: [2, 8, 18, 18, 1],
    57: [2, 8, 18, 18, 9, 2],
    58: [2, 8, 18, 19, 9, 2],
    64: [2, 8, 18, 25, 9, 2],
    78: [2, 8, 18, 32, 17, 1],
    79: [2, 8, 18, 32, 18, 1],
    89: [2, 8, 18, 32, 18, 9, 2],
    90: [2, 8, 18, 32, 18, 10, 2],
    91: [2, 8, 18, 32, 20, 9, 2],
    92: [2, 8, 18, 32, 21, 9, 2],
    93: [2, 8, 18, 32, 22, 9, 2],
    96: [2, 8, 18, 32, 25, 9, 2],
    103: [2, 8, 18, 32, 32, 8, 3],
  };
  if (exceptions[number] case final shells?) return List.of(shells);
  const orbitals = [
    (1, 2),
    (2, 2),
    (2, 6),
    (3, 2),
    (3, 6),
    (4, 2),
    (3, 10),
    (4, 6),
    (5, 2),
    (4, 10),
    (5, 6),
    (6, 2),
    (4, 14),
    (5, 10),
    (6, 6),
    (7, 2),
    (5, 14),
    (6, 10),
    (7, 6),
  ];
  final shells = List.filled(7, 0, growable: true);
  var remaining = number;
  for (final (level, capacity) in orbitals) {
    final count = math.min(remaining, capacity);
    shells[level - 1] += count;
    remaining -= count;
    if (remaining == 0) break;
  }
  while (shells.last == 0) {
    shells.removeLast();
  }
  return shells;
}

const _lessons = [
  (
    title: 'Period',
    definition: 'A period is a horizontal row in the periodic table. There are 7 periods; atomic numbers increase from left to right.',
    example: 'Sodium in table salt and magnesium in fireworks are both Period 3 elements.',
    importance: 'A row helps you locate an element and connect its position to its electron shells.',
  ),
  (
    title: 'Energy Level',
    definition: 'An energy level is an allowed energy state for an electron. In this shell model, levels are numbered outward from the nucleus: n = 1, 2, 3…',
    example: 'Sodium has electrons in n = 1, 2 and 3. Its highest occupied level is n = 3, so it is in Period 3.',
    importance: 'Energy changes help explain the yellow light from sodium street lamps.',
  ),
  (
    title: 'Electron Shell',
    definition: 'An electron shell is the region around the nucleus associated with a principal energy level. It contains electrons, not a solid surface.',
    example: 'A neutral lithium atom has 2 occupied shells. Lithium is used in rechargeable batteries. A neutral sodium atom has 3 shells.',
    importance: 'Counting occupied shells helps identify the period for the introductory elements.',
  ),
  (
    title: 'Electron Arrangement',
    definition: 'An electron arrangement records how many electrons occupy each shell, from the innermost shell outward.',
    example: 'Sodium: 2–8–1 means 2 electrons in shell 1, 8 in shell 2 and 1 in shell 3. Sodium compounds are found in table salt.',
    importance: 'The arrangement links atomic structure to an element’s position and chemical behavior.',
  ),
];

const _questions = [
  (
    prompt: 'Which period is Sodium in?',
    answers: ['Period 1', 'Period 2', 'Period 3', 'Period 4'],
    correct: 2,
    why: 'Sodium has 3 occupied shells: 2–8–1.',
  ),
  (
    prompt: 'Which period is Oxygen in?',
    answers: ['Period 2', 'Period 3', 'Period 4', 'Period 5'],
    correct: 0,
    why: 'Oxygen has 2 occupied shells: 2–6.',
  ),
  (
    prompt: 'Which period is Potassium in?',
    answers: ['Period 1', 'Period 2', 'Period 3', 'Period 4'],
    correct: 3,
    why: 'Potassium has 4 occupied shells: 2–8–8–1.',
  ),
  (
    prompt: 'How many periods are in the periodic table?',
    answers: ['4', '7', '8', '18'],
    correct: 1,
    why: 'The table has 7 horizontal rows, called periods.',
  ),
  (
    prompt: 'What does a period represent?',
    answers: [
      'A vertical column',
      'An element’s mass',
      'The number of neutrons',
      'A horizontal row in the periodic table.',
    ],
    correct: 3,
    why: 'Periods run horizontally; groups run vertically.',
  ),
];
const _missions = [12, 3, 11, 19, 20];

/// Session 3 owns its progress. It is retained across route visits during the
/// current app run and never reads or changes another session's state.
class Session3Progress {
  final readLessons = <int>{};
  final exploredPeriods = <int>{};
  final placed = <int>{};
  final answers = <int>[];
  bool compared = false;
  int question = 0;
  bool results = false;
  int get score =>
      answers
          .asMap()
          .entries
          .where((entry) => entry.value == _questions[entry.key].correct)
          .length *
      10;
  int get completedActivities => [
    readLessons.length == 4,
    compared,
    placed.length == _missions.length,
    results,
  ].where((done) => done).length;
}

enum _Activity { overview, learn, explore, simulate, play }

class Session3Screen extends StatefulWidget {
  const Session3Screen({super.key, this.progress, this.soundPlayer});
  final Session3Progress? progress;
  @visibleForTesting
  final Future<void> Function(String file)? soundPlayer;

  @override
  State<Session3Screen> createState() => _Session3ScreenState();
}

class _Session3ScreenState extends State<Session3Screen>
    with SessionTracking<Session3Screen> {
  @override
  Iterable<int> get startedActivities => [
    if (_activity != _Activity.overview) _activity.index - 1,
  ];

  @override
  Map<String, dynamic> captureCheckpoint() => {
    'activity': _activity.name,
    'lesson': _lesson,
    'selected': _selected,
    'slot': _slot,
    'card': _card,
    'placementFeedback': _placementFeedback,
    'placementCorrect': _placementCorrect,
    'compared': _progress.compared,
    'question': _progress.question,
    'results': _progress.results,
    'readLessons': _progress.readLessons.toList(),
    'exploredPeriods': _progress.exploredPeriods.toList(),
    'placed': _progress.placed.toList(),
    'answers': _progress.answers,
    'comparison': _comparison,
  };

  @override
  void restoreCheckpoint(Map<String, dynamic> data) {
    _activity = _Activity.values.byName(data['activity']);
    _lesson = data['lesson'];
    _selected = data['selected'];
    _slot = data['slot'];
    _card = data['card'];
    _placementFeedback = data['placementFeedback'];
    _placementCorrect = data['placementCorrect'];
    _progress.compared = data['compared'];
    _progress.question = data['question'];
    _progress.results = data['results'];
    _progress.readLessons
      ..clear()
      ..addAll(List<int>.from(data['readLessons']));
    _progress.exploredPeriods
      ..clear()
      ..addAll(List<int>.from(data['exploredPeriods']));
    _progress.placed
      ..clear()
      ..addAll(List<int>.from(data['placed']));
    _progress.answers
      ..clear()
      ..addAll(List<int>.from(data['answers']));
    _comparison.setAll(0, List<int>.from(data['comparison']));
  }

  @override
  int get sessionNumber => 3;

  @override
  List<double> get activityProgress => [
    _progress.readLessons.length / 4,
    _progress.compared ? 1 : 0,
    _progress.placed.length / _missions.length,
    _progress.results ? 1 : _progress.question / 5,
  ];

  static final _savedProgress = Session3Progress();
  late final Session3Progress _progress = widget.progress ?? _savedProgress;
  late final Future<List<ElementData>> _elements = _loadElements();
  _Activity _activity = _Activity.overview;
  int _lesson = 0;
  int _selected = 11;
  final _comparison = [11, 10];
  int _slot = 1;
  int? _card;
  String _placementFeedback = 'Drag a card, or tap a card then its period.';
  bool? _placementCorrect;
  double _scale = 1;
  ForegroundAudioPlayer? _audio;

  Future<List<ElementData>> _loadElements() async {
    final data = jsonDecode(
      await rootBundle.loadString('assets/Learn/elements.json'),
    ) as List<dynamic>;
    return data
        .map((value) => ElementData.fromJson(value as Map<String, dynamic>))
        .toList();
  }

  @override
  void dispose() {
    _audio?.dispose();
    super.dispose();
  }

  Future<void> _sound(bool correct) async {
    final file = correct ? 'correct.MP3' : 'wrong.MP3';
    try {
      if (widget.soundPlayer case final player?) {
        await player(file);
      } else {
        await (_audio ??= ForegroundAudioPlayer()).play(AssetSource('audio/$file'));
      }
    } catch (_) {
      // Feedback remains visible when audio is unavailable.
    }
  }

  void _choose(int number) => setState(() {
    _selected = number;
    if (_activity == _Activity.explore || _activity == _Activity.overview) {
      _comparison[_slot] = number;
      _progress.exploredPeriods.add(session3Period(number));
      if (session3Period(_comparison[0]) != session3Period(_comparison[1])) {
        _progress.compared = true;
      }
      _slot = 1 - _slot;
    }
  });

  void _place(int number, int period) {
    if (!_missions.contains(number) || _progress.placed.contains(number)) {
      return;
    }
    final correct = session3Period(number) == period;
    setState(() {
      _placementCorrect = correct;
      if (correct) {
        _progress.placed.add(number);
        _card = null;
        _placementFeedback = _progress.placed.length == 5
            ? 'All 5 placed correctly! You found their periods.'
            : 'Correct! ${_elementName(number)} belongs in Period $period.';
      } else {
        _card = number;
        _placementFeedback =
            'Try again. Count the ${session3Shells(number).length} occupied shells of ${_elementName(number)}.';
      }
    });
    _sound(correct);
  }

  String _elementName(int number) => switch (number) {
    12 => 'Magnesium',
    3 => 'Lithium',
    11 => 'Sodium',
    19 => 'Potassium',
    20 => 'Calcium',
    _ => '',
  };

  void _answer(int choice) {
    if (_progress.results || _progress.answers.length > _progress.question) {
      return;
    }
    setState(() => _progress.answers.add(choice));
    _sound(choice == _questions[_progress.question].correct);
  }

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
                  key: const ValueKey('session3-artboard'),
                  width: constraints.maxWidth / _scale,
                  height: constraints.maxHeight / _scale,
                  child: Column(
                    children: [
                      SizedBox(height: 86, child: _header()),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: FutureBuilder<List<ElementData>>(
                            future: _elements,
                            builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                return const Center(
                                  child: Text(
                                    'Unable to load elements. Reopen Session 3 to retry.',
                                    style: TextStyle(color: Colors.white),
                                  ),
                                );
                              }
                              if (!snapshot.hasData) {
                                return const Center(
                                  child: CircularProgressIndicator(
                                    color: _cyan,
                                  ),
                                );
                              }
                              return _content(snapshot.data!);
                            },
                          ),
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
              _line('SESSION 3  /  THE PERIODIC TABLE', color: _cyan, size: 15),
              Expanded(
                child: _line('Periods — The 7 Rows', size: 32, italic: true),
              ),
              _line(
                'Discover the 7 periods and their electron shells.',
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
                Expanded(child: _line('Session 3 progress', size: 14)),
                _line(
                  '${_progress.completedActivities} / 4',
                  key: const ValueKey('session3-progress'),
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

  Widget _imageNavigation(String label, String asset, VoidCallback onTap) =>
      Semantics(
        label: label,
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(40),
          child: SizedBox.square(
            dimension: 62,
            child: Image.asset('$_assets$asset', excludeFromSemantics: true),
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
              () => setState(() => _activity = activity),
              key: ValueKey('session3-${activity.name}-button'),
              color: [_cyan, _cyan, _green, _purple, _gold][activity.index],
              selected: _activity == activity,
            ),
          ),
        ],
      ],
    ),
  );

  Widget _content(List<ElementData> elements) {
    if (_activity == _Activity.overview) {
      return Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 38, child: _learnPanel(elements, compact: true)),
                const SizedBox(width: 10),
                Expanded(
                  flex: 30,
                  child: _explorePanel(elements, compact: true),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 32,
                  child: _simulatePanel(elements, compact: true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(height: 160, child: _playPanel(compact: true)),
        ],
      );
    }
    if (_activity == _Activity.play) return _playPanel();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 48,
          child: _Panel(
            color: _cyan,
            child: Column(
              children: [
                _panelTitle('The 7 Periods', Icons.menu_book, _cyan),
                const SizedBox(height: 8),
                _line(
                  _activity == _Activity.explore
                      ? 'Tap an element to fill comparison slot ${_slot + 1}.'
                      : 'Tap a row or element to inspect its period.',
                  size: 16,
                ),
                const SizedBox(height: 12),
                Expanded(child: _table(elements)),
                const SizedBox(height: 10),
                _line(
                  'Atomic number increases from left to right →',
                  size: 15,
                  color: _cyan,
                ),
                const SizedBox(height: 6),
                _line(
                  'The two detached rows belong to Periods 6 and 7.',
                  size: 14,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          flex: 52,
          child: switch (_activity) {
            _Activity.learn => _learnPanel(elements),
            _Activity.explore => _explorePanel(elements),
            _ => _simulatePanel(elements),
          },
        ),
      ],
    );
  }

  Widget _panelTitle(
    String title,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) => InkWell(
    onTap: onTap,
    child: Container(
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
          Expanded(child: _line(title, size: 23, italic: true)),
          if (onTap != null) Icon(Icons.open_in_full, color: color, size: 18),
        ],
      ),
    ),
  );

  Widget _table(List<ElementData> elements) {
    final byNumber = {for (final element in elements) element.number: element};
    final period = session3Period(_selected);
    return Column(
      key: const ValueKey('session3-table'),
      children: [
        for (var row = 0; row < 9; row++) ...[
          if (row == 7) const SizedBox(height: 7),
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(vertical: 1),
              decoration: BoxDecoration(
                color: _periodColors[(row < 7 ? row : row - 2)].withValues(
                  alpha: (row < 7 ? row + 1 : row - 1) == period ? .30 : .08,
                ),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 61,
                    child: InkWell(
                      key: ValueKey('session3-period-${row + 1}'),
                      onTap: () =>
                          _choose([1, 3, 11, 19, 37, 55, 87, 57, 89][row]),
                      child: _line(
                        row < 7
                            ? 'Period ${row + 1}'
                            : row == 7
                            ? '6 (f)'
                            : '7 (f)',
                        size: 12,
                        color: _periodColors[row < 7 ? row : row - 2],
                      ),
                    ),
                  ),
                  for (var column = 0; column < 18; column++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.all(.7),
                        child: _tableCell(
                          byNumber[PeriodicTableLayout.atomicNumberAt(
                            row,
                            column,
                          )],
                          row,
                          column,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _tableCell(ElementData? element, int row, int column) {
    if (element == null) {
      if ((row == 5 || row == 6) && column == 2) {
        return _line(row == 5 ? '57–71' : '89–103', size: 7, color: _purple);
      }
      return const SizedBox.shrink();
    }
    return Semantics(
      label: '${element.name}, Period ${session3Period(element.number)}',
      button: true,
      selected: element.number == _selected,
      child: Tooltip(
        message: '${element.name} · Period ${session3Period(element.number)}',
        child: InkWell(
          key: ValueKey('session3-element-${element.number}'),
          onTap: () => _choose(element.number),
          child: ElementTile(
            number: element.number,
            symbol: element.symbol,
            category: element.category,
            selected: element.number == _selected,
          ),
        ),
      ),
    );
  }

  Widget _learnPanel(List<ElementData> elements, {bool compact = false}) {
    final lesson = _lessons[_lesson];
    return _Panel(
      color: _cyan,
      child: Column(
        children: [
          _panelTitle(
            'The 7 Periods',
            Icons.menu_book,
            _cyan,
            onTap: compact
                ? () => setState(() => _activity = _Activity.learn)
                : null,
          ),
          const SizedBox(height: 7),
          if (compact) ...[
            _line('7 horizontal rows. Tap a row or element.', size: 15),
            const SizedBox(height: 7),
            Expanded(flex: 3, child: _table(elements)),
            const SizedBox(height: 6),
            _line(
              '${elements.firstWhere((e) => e.number == _selected).name}: Period ${session3Period(_selected)} · ${session3Shells(_selected).join('–')}',
              size: 16,
              color: _cyan,
            ),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _paragraph(
                      'Sodium: 2–8–1\n3 occupied shells → Period 3',
                      size: 15,
                    ),
                  ),
                  SizedBox(
                    width: 84,
                    child: _ShellModel(number: 11, demonstrate: true),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 30,
              child: _button(
                'Open the 4 learning concepts',
                () => setState(() => _activity = _Activity.learn),
                color: _cyan,
              ),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: _line(
                    '${_lesson + 1} / 4  ·  ${lesson.title}',
                    key: const ValueKey('session3-lesson-title'),
                    color: _cyan,
                    size: 24,
                  ),
                ),
                _line('${_progress.readLessons.length} read', size: 14),
              ],
            ),
            const SizedBox(height: 9),
            Expanded(flex: 3, child: _paragraph(lesson.definition, size: 20)),
            Expanded(
              flex: 4,
              child: Row(
                children: [
                  Expanded(child: _ShellModel(number: 11, demonstrate: true)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: _line('SODIUM · Na', color: _gold, size: 23),
                        ),
                        Expanded(child: _line('2–8–1', size: 31)),
                        Expanded(
                          flex: 3,
                          child: _paragraph(
                            '3 occupied shells\nHighest level: n = 3\nPeriod 3',
                            size: 19,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 3,
              child: _paragraph(
                'In everyday life: ${lesson.example}',
                size: 19,
              ),
            ),
            Expanded(
              flex: 2,
              child: _paragraph(
                'Why it matters: ${lesson.importance}',
                size: 18,
                color: const Color(0xFFB7EFFF),
              ),
            ),
            _line(
              'Shell models are simplified; electrons do not follow fixed paths.',
              size: 12,
              color: const Color(0xFFB8C8E8),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 37,
              child: Row(
                children: [
                  Expanded(
                    child: _button(
                      'Previous',
                      _lesson == 0 ? null : () => setState(() => _lesson--),
                      color: _cyan,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: _button(
                      _lesson == 3 ? 'Finish learning' : 'Read & continue',
                      () => setState(() {
                        _progress.readLessons.add(_lesson);
                        if (_lesson < 3) {
                          _lesson++;
                        } else {
                          _activity = _Activity.explore;
                        }
                      }),
                      key: const ValueKey('session3-lesson-next'),
                      color: _cyan,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _explorePanel(List<ElementData> elements, {bool compact = false}) {
    final a = session3Period(_comparison[0]);
    final b = session3Period(_comparison[1]);
    final shellsA = session3Shells(_comparison[0]).length;
    final shellsB = session3Shells(_comparison[1]).length;
    return _Panel(
      color: _green,
      child: Column(
        children: [
          _panelTitle(
            'Compare Elements',
            Icons.search,
            _green,
            onTap: compact
                ? () => setState(() => _activity = _Activity.explore)
                : null,
          ),
          const SizedBox(height: 7),
          _line(
            'Choose a slot, then tap an element on the table.',
            size: compact ? 13 : 17,
          ),
          const SizedBox(height: 8),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var slot = 0; slot < 2; slot++) ...[
                  if (slot > 0) const SizedBox(width: 10),
                  Expanded(
                    child: _comparisonCard(
                      elements.firstWhere((e) => e.number == _comparison[slot]),
                      slot,
                      compact,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          _line(
            'Period $a  vs  Period $b',
            size: compact ? 20 : 25,
            color: _green,
          ),
          SizedBox(
            height: compact ? 41 : 62,
            child: _paragraph(
              a == b
                  ? 'Same period. Select an element from another row to compare.'
                  : '$shellsA vs $shellsB occupied energy levels. ${a > b ? 'The left' : 'The right'} element is in a later period.',
              size: compact ? 14 : 18,
            ),
          ),
          if (_comparison.contains(46))
            _paragraph(
              'Palladium is an exception: Period 5, but its ground-state fifth shell is empty.',
              size: 13,
              color: _gold,
            ),
          if (!compact) ...[
            _line(
              'Explored ${_progress.exploredPeriods.length} / 7 periods${_progress.compared ? ' · Comparison complete ✓' : ''}',
              size: 15,
              color: _green,
            ),
            const SizedBox(height: 6),
            _line('Neutral atoms · simplified shell models', size: 13),
          ],
        ],
      ),
    );
  }

  Widget _comparisonCard(ElementData element, int slot, bool compact) {
    final color = slot == 0 ? _purple : _cyan;
    final shells = session3Shells(element.number);
    return InkWell(
      key: ValueKey('session3-comparison-$slot'),
      onTap: () => setState(() => _slot = slot),
      child: _Panel(
        color: color,
        padding: const EdgeInsets.all(7),
        child: Column(
          children: [
            _line(
              'SLOT ${slot + 1}${_slot == slot ? ' · SELECTING' : ' · TAP TO EDIT'}',
              color: color,
              size: 10,
            ),
            Expanded(flex: 2, child: _elementBadge(element, color)),
            Expanded(
              flex: 3,
              child: _ShellModel(
                number: element.number,
                onTap: () => setState(() => _slot = slot),
              ),
            ),
            _line(
              'Period ${session3Period(element.number)}',
              key: ValueKey('session3-comparison-period-$slot'),
              size: compact ? 17 : 23,
              color: color,
            ),
            _line(
              shells.join('–'),
              key: ValueKey('session3-arrangement-$slot'),
              size: compact ? 15 : 22,
            ),
            _line('${shells.length} occupied levels', size: compact ? 11 : 16),
            if (element.number > 108)
              _line('Predicted arrangement', size: 10, color: _gold),
          ],
        ),
      ),
    );
  }

  Widget _elementBadge(ElementData element, Color color) {
    final artwork = switch (element.number) {
      11 => 'sodium_card.png',
      10 => 'neon_card.png',
      12 => 'magnesium_card.png',
      _ => null,
    };
    if (artwork != null) {
      return Image.asset(
        '$_assets$artwork',
        fit: BoxFit.contain,
        semanticLabel:
            '${element.name}, ${element.symbol}, atomic number ${element.number}',
      );
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        children: [
          _line(element.symbol, size: 42, color: color),
          _line(element.name, size: 19),
          _line('${element.number}', size: 17),
        ],
      ),
    );
  }

  Widget _simulatePanel(
    List<ElementData> elements, {
    bool compact = false,
  }) => _Panel(
    color: _purple,
    child: Column(
      children: [
        _panelTitle(
          'Classify the Element',
          Icons.science_outlined,
          _purple,
          onTap: compact
              ? () => setState(() => _activity = _Activity.simulate)
              : null,
        ),
        const SizedBox(height: 6),
        _line(
          '${_progress.placed.length} / 5 correct · Choose a card, then a row.',
          size: compact ? 13 : 18,
        ),
        const SizedBox(height: 8),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              for (var row = 0; row < 2; row++)
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var col = 0; col < (row == 0 ? 3 : 2); col++) ...[
                        if (col > 0) const SizedBox(width: 6),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: _sourceCard(
                              elements,
                              _missions[row == 0 ? col : col + 3],
                              compact,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          flex: 3,
          child: Column(
            children: [
              for (var row = 0; row < 4; row++)
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var col = 0; col < 2; col++) ...[
                        if (col == 1) const SizedBox(width: 7),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: row * 2 + col < 7
                                ? _dropZone(
                                    row * 2 + col + 1,
                                    elements,
                                    compact,
                                  )
                                : Center(
                                    child: _line(
                                      '7 ROWS',
                                      color: _purple,
                                      size: 17,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: compact ? 42 : 60,
          child: _paragraph(
            _placementFeedback,
            key: const ValueKey('session3-placement-feedback'),
            size: compact ? 13 : 19,
            color: _placementCorrect == null
                ? Colors.white
                : _placementCorrect!
                ? _green
                : _gold,
          ),
        ),
        if (_progress.placed.length == 5)
          SizedBox(
            height: 30,
            child: _button(
              'Practice again',
              () => setState(() {
                _progress.placed.clear();
                _card = null;
                _placementCorrect = null;
                _placementFeedback =
                    'Drag a card, or tap a card then its period.';
              }),
              key: const ValueKey('session3-reset-placements'),
              color: _purple,
            ),
          ),
      ],
    ),
  );

  Widget _sourceCard(List<ElementData> elements, int number, bool compact) {
    final element = elements.firstWhere((e) => e.number == number);
    final placed = _progress.placed.contains(number);
    Widget card() => _Panel(
      color: placed ? _green : _purple,
      padding: const EdgeInsets.all(3),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            flex: 2,
            child: _line(
              '${placed
                  ? '✓ '
                  : _card == number
                  ? '● '
                  : ''}${element.symbol}',
              size: compact ? 19 : 28,
              color: placed ? _green : Colors.white,
            ),
          ),
          Expanded(child: _line(element.name, size: compact ? 11 : 15)),
          Expanded(
            child: _line(
              session3Shells(number).join('–'),
              size: compact ? 11 : 16,
              color: _cyan,
            ),
          ),
        ],
      ),
    );
    return Semantics(
      label:
          '${element.name}${placed ? ', correctly placed' : ', select to place'}',
      button: !placed,
      child: GestureDetector(
        key: ValueKey('session3-card-$number'),
        onTap: placed
            ? null
            : () => setState(() {
                _card = number;
                _placementFeedback = '${element.name} selected. Tap a period.';
                _placementCorrect = null;
              }),
        child: placed
            ? card()
            : Draggable<int>(
                data: number,
                feedback: Material(
                  color: Colors.transparent,
                  child: Transform.scale(
                    scale: _scale,
                    alignment: Alignment.topLeft,
                    child: SizedBox(width: 112, height: 68, child: card()),
                  ),
                ),
                childWhenDragging: Opacity(opacity: .35, child: card()),
                child: card(),
              ),
      ),
    );
  }

  Widget _dropZone(
    int period,
    List<ElementData> elements,
    bool compact,
  ) => DragTarget<int>(
    onWillAcceptWithDetails: (details) =>
        !_progress.placed.contains(details.data),
    onAcceptWithDetails: (details) => _place(details.data, period),
    builder: (context, candidates, rejected) {
      final completed = _progress.placed.where(
        (number) => session3Period(number) == period,
      );
      return _button(
        'Period $period${completed.isEmpty ? '' : '  ✓ ${completed.map((n) => elements.firstWhere((e) => e.number == n).symbol).join(', ')}'}',
        () {
          if (_card != null) _place(_card!, period);
        },
        key: ValueKey('session3-zone-$period'),
        color: completed.isNotEmpty ? _green : _purple,
        selected: candidates.isNotEmpty,
      );
    },
  );

  Widget _playPanel({bool compact = false}) {
    final question = _questions[_progress.question];
    final answered = _progress.answers.length > _progress.question;
    final correct =
        answered && _progress.answers[_progress.question] == question.correct;
    final quiz = Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _line(
                _progress.results
                    ? 'Period Finder · Complete!'
                    : 'Period Finder · Question ${_progress.question + 1} / 5',
                key: const ValueKey('session3-question-progress'),
                size: compact ? 18 : 26,
                color: _gold,
                italic: true,
              ),
            ),
            _line(
              'Score: ${_progress.score} / 50',
              key: const ValueKey('session3-score'),
              size: compact ? 18 : 24,
              color: _gold,
            ),
          ],
        ),
        const SizedBox(height: 5),
        if (_progress.results)
          Expanded(
            child: Row(
              children: [
                const Icon(Icons.emoji_events, color: _gold, size: 56),
                const SizedBox(width: 15),
                Expanded(
                  child: _paragraph(
                    '${_progress.score ~/ 10} / 5 correct · ${_progress.score} points\n${_progress.score == 50 ? 'Excellent! You know your periods.' : 'Explore the shells and try for 50 points!'}',
                    key: const ValueKey('session3-results'),
                    size: compact ? 18 : 27,
                  ),
                ),
                SizedBox(
                  width: compact ? 165 : 220,
                  height: 43,
                  child: _button(
                    'Replay game',
                    () => setState(() {
                      _progress.answers.clear();
                      _progress.question = 0;
                      _progress.results = false;
                    }),
                    key: const ValueKey('session3-replay'),
                    color: _gold,
                  ),
                ),
              ],
            ),
          )
        else ...[
          Expanded(
            flex: compact ? 1 : 2,
            child: Align(
              alignment: Alignment.centerLeft,
              child: _paragraph(
                question.prompt,
                key: const ValueKey('session3-question'),
                size: compact ? 21 : 33,
              ),
            ),
          ),
          Expanded(
            flex: compact ? 2 : 4,
            child: Column(
              children: [
                for (var row = 0; row < 2; row++) ...[
                  if (row > 0) const SizedBox(height: 5),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var col = 0; col < 2; col++) ...[
                          if (col > 0) const SizedBox(width: 9),
                          Expanded(
                            child: _button(
                              question.answers[row * 2 + col],
                              answered ? null : () => _answer(row * 2 + col),
                              key: ValueKey('session3-answer-${row * 2 + col}'),
                              wrap: !compact,
                              color:
                                  answered && question.correct == row * 2 + col
                                  ? _green
                                  : answered &&
                                        _progress.answers[_progress.question] ==
                                            row * 2 + col
                                  ? const Color(0xFFFF7E87)
                                  : _gold,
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
          const SizedBox(height: 5),
          SizedBox(
            height: compact ? 25 : 48,
            child: Row(
              children: [
                Expanded(
                  child: _paragraph(
                    answered
                        ? '${correct ? 'Correct! +10' : 'Not quite.'} ${question.why}'
                        : 'Choose an answer. Each correct answer earns 10 points.',
                    key: const ValueKey('session3-quiz-feedback'),
                    size: compact ? 12 : 18,
                    color: answered
                        ? correct
                              ? _green
                              : _gold
                        : Colors.white,
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: compact ? 130 : 200,
                  child: _button(
                    _progress.question == 4 ? 'See results' : 'Next question',
                    answered
                        ? () => setState(() {
                            if (_progress.question == 4) {
                              _progress.results = true;
                            } else {
                              _progress.question++;
                            }
                          })
                        : null,
                    key: const ValueKey('session3-next-question'),
                    color: _gold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
    return _Panel(
      color: _gold,
      child: Row(
        children: [
          if (compact) ...[
            SizedBox(
              width: 170,
              child: Column(
                children: [
                  _line('PLAY', color: _gold, size: 22, italic: true),
                  Expanded(
                    child: Image.asset(
                      '${_assets}flask_mascot.png',
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(child: quiz),
          if (!compact) ...[
            const SizedBox(width: 24),
            SizedBox(
              width: 210,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _line('PERIOD CHALLENGE', color: _gold, size: 20),
                  Expanded(
                    flex: 3,
                    child: Image.asset(
                      '${_assets}flask_mascot.png',
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
                  ),
                  Expanded(
                    child: _paragraph(
                      'Look at the row.\nCount the occupied shells.\nFind the period!',
                      size: 19,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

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

class _ShellModel extends StatefulWidget {
  const _ShellModel({
    required this.number,
    this.demonstrate = false,
    this.onTap,
  });
  final int number;
  final bool demonstrate;
  final VoidCallback? onTap;

  @override
  State<_ShellModel> createState() => _ShellModelState();
}

class _ShellModelState extends State<_ShellModel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animation = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );

  @override
  void initState() {
    super.initState();
    _animation.forward();
  }

  @override
  void didUpdateWidget(_ShellModel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.number != widget.number) _animation.forward(from: 0);
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label:
        '${session3Shells(widget.number).length} occupied electron shells; ${session3Shells(widget.number).join(', ')} electrons',
    child: GestureDetector(
      onTap: () {
        widget.onTap?.call();
        _animation.forward(from: 0);
      },
      child: Tooltip(
        message: 'Tap to replay the shell animation',
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, child) => CustomPaint(
            size: Size.infinite,
            painter: _ShellPainter(
              shells: session3Shells(widget.number),
              time: _animation.value,
              demonstrate: widget.demonstrate,
              reducedMotion: MediaQuery.disableAnimationsOf(context),
              fontFamily: DefaultTextStyle.of(context).style.fontFamily,
            ),
          ),
        ),
      ),
    ),
  );
}

class _ShellPainter extends CustomPainter {
  const _ShellPainter({
    required this.shells,
    required this.time,
    required this.demonstrate,
    required this.reducedMotion,
    required this.fontFamily,
  });
  final List<int> shells;
  final double time;
  final bool demonstrate;
  final bool reducedMotion;
  final String? fontFamily;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.max(0.0, size.shortestSide / 2 - 12);
    final phase = reducedMotion ? 1.0 : time;
    final visible = demonstrate
        ? math.min(shells.length, (phase * (shells.length + 1)).floor() + 1)
        : shells.length;
    canvas.drawCircle(
      center,
      math.min(10, radius / 4),
      Paint()..color = _purple,
    );
    for (var shell = 0; shell < visible; shell++) {
      final r = radius * (shell + 1) / shells.length;
      final color = shell == shells.length - 1 ? _gold : _cyan;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = color.withValues(alpha: .7)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
      for (var electron = 0; electron < shells[shell]; electron++) {
        final angle =
            electron * 2 * math.pi / shells[shell] +
            phase * math.pi * 2 * (shell.isEven ? 1 : -1);
        canvas.drawCircle(
          center + Offset(math.cos(angle), math.sin(angle)) * r,
          (radius / 30).clamp(1.5, 3.5),
          Paint()..color = color,
        );
      }
      if (radius / shells.length >= 12) {
        final label = TextPainter(
          text: TextSpan(
            text: 'n=${shell + 1}',
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              fontFamily: fontFamily,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        label.paint(canvas, center + Offset(3, -r - 11));
      }
    }
  }

  @override
  bool shouldRepaint(_ShellPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.shells != shells ||
      oldDelegate.fontFamily != fontFamily ||
      oldDelegate.reducedMotion != reducedMotion;
}
