import 'dart:async';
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

const _assets = 'assets/session4/';
const _cyan = Color(0xFF0DE5FF);
const _green = Color(0xFF43FF96);
const _purple = Color(0xFFDA83FF);
const _gold = Color(0xFFFFC53D);
const _red = Color(0xFFFF657C);
const _families = [1, 2, 17, 18];
const _cards = [3, 17, 11, 10, 19, 9];
const _members = {
  1: [3, 11, 19, 37, 55],
  2: [4, 12, 20, 38, 56],
  17: [9, 17, 35, 53, 85],
  18: [2, 10, 18, 36, 54],
};
const _names = [
  'Alkali Metals',
  'Alkaline Earth Metals',
  'Scandium Group',
  'Titanium Group',
  'Vanadium Group',
  'Chromium Group',
  'Manganese Group',
  'Iron Group',
  'Cobalt Group',
  'Nickel Group',
  'Copper Group',
  'Zinc Group',
  'Boron Group',
  'Carbon Group',
  'Nitrogen Group',
  'Oxygen Group',
  'Halogens',
  'Noble Gases',
];

/// Detached f-block rows are not additional groups and are not assigned a
/// single group number here. The main table uses the shared project layout.
({int period, int? group}) session4Location(int number) {
  RangeError.checkValueInInterval(number, 1, 118, 'number');
  for (var row = 0; row < 9; row++) {
    for (var col = 0; col < 18; col++) {
      if (PeriodicTableLayout.atomicNumberAt(row, col) == number) {
        return (
          period: row < 7 ? row + 1 : row - 1,
          group: row < 7 ? col + 1 : null,
        );
      }
    }
  }
  throw StateError('Missing element $number');
}

// Scientific background: https://openstax.org/books/chemistry-2e/pages/2-5-the-periodic-table
String _groupInfo(int group) => switch (group) {
  1 => 'Alkali metals are soft, reactive metals with 1 valence electron. Hydrogen belongs to Group 1 but is a nonmetal, not an alkali metal.',
  2 => 'Alkaline earth metals have 2 valence electrons and commonly form +2 ions. They are reactive metals, with differences in how readily they react.',
  17 => 'Halogens have 7 valence electrons. They are reactive elements that often form −1 ions and salts with metals.',
  18 => 'The familiar noble gases have full outer shells and are usually very unreactive. Helium has 2 outer electrons; the others shown have 8.',
  13 => 'The boron group includes boron and aluminum. Its main-group atoms generally have 3 valence electrons; properties vary down the column.',
  14 => 'The carbon group includes carbon, silicon and tin. Its main-group atoms generally have 4 valence electrons and show varied bonding.',
  15 => 'The nitrogen group includes nitrogen and phosphorus. Its main-group atoms generally have 5 valence electrons.',
  16 => 'The oxygen group, also called the chalcogens, includes oxygen and sulfur. Its main-group atoms generally have 6 valence electrons.',
  12 => 'The zinc group includes zinc, cadmium and mercury. These metals commonly form +2 ions; their properties are not identical.',
  _ =>
    'Group $group is a vertical column in the central metal block. Its members often form positive ions, but their charges and reactivity can differ.',
};

const _properties = {
  3: 'Soft metal; reacts with water less vigorously than sodium.',
  11: 'Soft metal; reacts vigorously with water.',
  19: 'Reacts with water more vigorously than sodium.',
  37: 'Very reactive metal; reacts rapidly with water.',
  55: 'Very reactive metal; reacts extremely readily with water.',
  4: 'Protected by an oxide film; does not react with cold water.',
  12: 'Burns in air with a bright white light.',
  20: 'Reacts with cold water and releases hydrogen.',
  38: 'Reacts readily with water and oxygen.',
  56: 'Reacts readily with water; commonly forms +2 ions.',
  9: 'Extremely reactive gas; readily forms fluoride compounds.',
  17: 'Reactive gas; forms chloride salts with metals.',
  35: 'Reactive liquid at room temperature; forms bromides.',
  53: 'Solid halogen; less reactive than chlorine.',
  85: 'Radioactive halogen; its chemistry is less well studied.',
  2: 'Very unreactive; its outer shell is full with 2 electrons.',
  10: 'Very unreactive; its outer shell has 8 electrons.',
  18: 'Usually unreactive; used to provide an inert atmosphere.',
  36: 'Usually unreactive; compounds form in special conditions.',
  54: 'Less inert than helium; can form some compounds.',
};
const _differences = {
  1: 'Similar: commonly form +1 ions. Different: reactivity generally increases down the group.',
  2: 'Similar: commonly form +2 ions. Different: beryllium resists cold water; calcium reacts.',
  17: 'Similar: often form −1 ions. Different: reactivity generally decreases down the group.',
  18: 'Similar: usually very unreactive. Different: helium has 2 outer electrons; xenon can form some compounds.',
};
const _words = [
  (
    term: 'Group',
    definition: 'A vertical column in the periodic table.',
    example:
        'Sodium and other Group 1 elements appear in the same vertical column.',
    importance: 'Groups organize elements with similar properties and often similar valence-electron patterns.',
  ),
  (
    term: 'Element Family',
    definition: 'Elements with similar chemical properties.',
    example: 'Chlorine belongs to the halogen family in Group 17.',
    importance: 'Helps classify elements and predict their chemical behavior.',
  ),
  (
    term: 'Chemical Property',
    definition: 'How a substance behaves during a chemical reaction.',
    example: 'Iron reacts with oxygen and moisture, producing rust.',
    importance: 'Helps students understand chemical reactions and the safe use of substances.',
  ),
  (
    term: 'Similar Properties',
    definition: 'Characteristics shared by two or more substances.',
    example: 'Sodium and potassium are both soft, reactive metals.',
    importance: 'Helps classify elements and predict their behavior.',
  ),
];

const session4Questions = [
  (
    prompt: 'Which group contains the halogens?',
    choices: [1, 2, 17, 18],
    correct: 17,
  ),
  (
    prompt: 'Which group contains the noble gases?',
    choices: [1, 2, 17, 18],
    correct: 18,
  ),
  (prompt: 'Which group contains Sodium?', choices: [1, 2, 17, 18], correct: 1),
  (
    prompt: 'Which group contains Chlorine?',
    choices: [1, 2, 17, 18],
    correct: 17,
  ),
  (
    prompt: 'How many groups are in the periodic table?',
    choices: [7, 8, 18, 118],
    correct: 18,
  ),
];

enum _Activity { overview, learn, explore, simulate, play }

class Session4Screen extends StatefulWidget {
  const Session4Screen({super.key, this.soundPlayer, this.random});
  @visibleForTesting
  final Future<void> Function(String file)? soundPlayer;
  @visibleForTesting
  final math.Random? random;

  @override
  State<Session4Screen> createState() => _Session4ScreenState();
}

class _Session4ScreenState extends State<Session4Screen>
    with WidgetsBindingObserver, SessionTracking<Session4Screen> {
  @override
  Iterable<int> get startedActivities => [
    if (_visitedGroups.isNotEmpty) 0,
    if (_activity == _Activity.learn) 1,
    if (_activity == _Activity.explore) 2,
    if (_activity == _Activity.simulate) 3,
    if (_activity == _Activity.play || _started) 4,
  ];

  @override
  Map<String, dynamic> captureCheckpoint() => {
    'activity': _activity.name,
    'group': _group,
    'compareGroup': _compareGroup,
    'slot': _slot,
    'compared': _compared,
    'selectedCard': _selectedCard,
    'dropFeedback': _dropFeedback,
    'dropCorrect': _dropCorrect,
    'question': _question,
    'started': _started,
    'results': _results,
    'seconds': _seconds,
    'word': _word,
    'pair': _pair,
    'visitedGroups': _visitedGroups.toList(),
    'readWords': _readWords.toList(),
    'placed': _placed.toList(),
    'answers': _answers,
    'orders': _orders,
  };

  @override
  void restoreCheckpoint(Map<String, dynamic> data) {
    _activity = _Activity.values.byName(data['activity']);
    _group = data['group'];
    _compareGroup = data['compareGroup'];
    _slot = data['slot'];
    _compared = data['compared'];
    _selectedCard = data['selectedCard'];
    _dropFeedback = data['dropFeedback'];
    _dropCorrect = data['dropCorrect'];
    _question = data['question'];
    _started = data['started'];
    _results = data['results'];
    _seconds = data['seconds'];
    _word = data['word'];
    _pair
      ..clear()
      ..addAll(List<int>.from(data['pair']));
    _visitedGroups
      ..clear()
      ..addAll(List<int>.from(data['visitedGroups']));
    _readWords
      ..clear()
      ..addAll(List<int>.from(data['readWords']));
    _placed
      ..clear()
      ..addAll(List<int>.from(data['placed']));
    _answers
      ..clear()
      ..addAll(List<int?>.from(data['answers']));
    _orders = [for (final row in data['orders']) List<int>.from(row)];
    _clock();
  }

  @override
  int get sessionNumber => 4;

  @override
  List<double> get activityProgress => [
    _visitedGroups.length / 18,
    _readWords.length / 4,
    _compared ? 1 : 0,
    _placed.length / 6,
    _results ? 1 : _question / 5,
  ];

  _Activity _activity = _Activity.overview;
  late final Future<List<ElementData>> _data = _load();
  late final math.Random _random = widget.random ?? math.Random();
  late List<List<int>> _orders = _shuffle();
  ForegroundAudioPlayer? _audio;
  Timer? _timer;
  int _group = 1;
  int _compareGroup = 1;
  List<int> _pair = [3, 11];
  int _slot = 0;
  final _visitedGroups = <int>{};
  final _readWords = <int>{};
  bool _compared = false;
  final _placed = <int>{};
  int? _selectedCard;
  String _dropFeedback = 'Drag a card, or tap a card then a group.';
  bool? _dropCorrect;
  int _question = 0;
  final _answers = <int?>[];
  bool _started = false;
  bool _results = false;
  bool _modal = false;
  bool _foreground = true;
  int _seconds = 20;
  int _word = 0;
  double _scale = 1;
  bool get _answered => _answers.length > _question;
  int get _score =>
      _answers
          .asMap()
          .entries
          .where((entry) => entry.value == session4Questions[entry.key].correct)
          .length *
      10;
  int get _progress => [
    _visitedGroups.length == 18,
    _readWords.length == 4,
    _compared,
    _placed.length == 6,
    _results,
  ].where((done) => done).length;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<List<ElementData>> _load() async {
    final records = jsonDecode(
      await rootBundle.loadString('assets/Learn/elements.json'),
    ) as List<dynamic>;
    return records
        .map((record) => ElementData.fromJson(record as Map<String, dynamic>))
        .toList();
  }

  List<List<int>> _shuffle() => [
    for (final question in session4Questions)
      List<int>.of(question.choices)..shuffle(_random),
  ];

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _audio?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    _clock();
  }

  Future<void> _sound(bool correct) async {
    // Match the case of the bundled filenames for Android/offline playback.
    final file = correct ? 'success.MP3' : 'wrong.MP3';
    try {
      if (widget.soundPlayer case final player?) {
        await player(file);
      } else {
        await (_audio ??= ForegroundAudioPlayer()).play(AssetSource('audio/$file'));
      }
    } catch (_) {
      // Visual feedback remains available without an audio device.
    }
  }

  void _clock() {
    _timer?.cancel();
    if (!_started ||
        _answered ||
        _results ||
        _modal ||
        !_foreground ||
        (_activity != _Activity.overview && _activity != _Activity.play)) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _seconds--);
      if (_seconds == 0) _answer(null);
    });
  }

  void _answer(int? answer) {
    if (!_started || _answered || _results) return;
    _timer?.cancel();
    setState(() => _answers.add(answer));
    _sound(answer == session4Questions[_question].correct);
  }

  void _quizAction() {
    setState(() {
      if (_results) {
        _orders = _shuffle();
        _answers.clear();
        _question = 0;
        _results = false;
        _started = true;
        _seconds = 20;
      } else if (!_started) {
        _started = true;
      } else if (_answered) {
        if (_question == 4) {
          _results = true;
        } else {
          _question++;
          _seconds = 20;
        }
      }
    });
    _clock();
  }

  void _chooseGroup(int group) => setState(() {
    _group = group;
    _visitedGroups.add(group);
    if (_families.contains(group) && _compareGroup != group) {
      _compareGroup = group;
      _pair = _members[group]!.take(2).toList();
      _slot = 0;
    }
  });

  void _changeActivity(_Activity activity) {
    setState(() => _activity = activity);
    _clock();
  }

  void _compare(int number) => setState(() {
    if (_pair[1 - _slot] == number) {
      _slot = 1 - _slot;
      return;
    }
    _pair[_slot] = number;
    _slot = 1 - _slot;
    _compared = true;
  });

  void _place(int number, int group) {
    if (!_cards.contains(number) || _placed.contains(number)) return;
    final correct = session4Location(number).group == group;
    setState(() {
      _dropCorrect = correct;
      _dropFeedback = correct
          ? '✓ Correct Group!'
          : '✗ Check the periodic table again.';
      if (correct) {
        _placed.add(number);
        _selectedCard = null;
      } else {
        _selectedCard = number;
      }
    });
    _sound(correct);
  }

  Future<void> _popup(Widget Function(BuildContext) builder) async {
    setState(() => _modal = true);
    _clock();
    try {
      await showDialog<void>(context: context, builder: builder);
    } finally {
      if (mounted) {
        setState(() => _modal = false);
        _clock();
      }
    }
  }

  void _scientificWords() {
    setState(() => _readWords.add(_word));
    _popup(
      (context) => StatefulBuilder(
        builder: (context, update) => _dialog(
          title: 'Scientific Words',
          child: Column(
            children: [
              SizedBox(
                height: 43,
                child: Row(
                  children: [
                    for (var index = 0; index < _words.length; index++) ...[
                      if (index > 0) const SizedBox(width: 9),
                      Expanded(
                        child: _button(
                          _words[index].term,
                          () {
                            setState(() {
                              _word = index;
                              _readWords.add(index);
                            });
                            update(() {});
                          },
                          key: ValueKey('session4-word-$index'),
                          color: _cyan,
                          active: _word == index,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Column(
                    key: ValueKey(_word),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _line(_words[_word].term, size: 28, color: _cyan),
                      Expanded(
                        child: _paragraph(
                          'Definition: ${_words[_word].definition}',
                          key: const ValueKey('session4-word-definition'),
                          size: 23,
                        ),
                      ),
                      Expanded(
                        child: _paragraph(
                          'Example: ${_words[_word].example}',
                          size: 22,
                        ),
                      ),
                      Expanded(
                        child: _paragraph(
                          'Importance: ${_words[_word].importance}',
                          size: 22,
                          color: const Color(0xFFB7EFFF),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dialog({required String title, required Widget child}) => Dialog(
    backgroundColor: Colors.transparent,
    insetPadding: const EdgeInsets.all(12),
    child: AspectRatio(
      aspectRatio: 1000 / 480,
      child: FittedBox(
        child: SizedBox(
          width: 1000,
          height: 480,
          child: _Panel(
            color: _cyan,
            child: Column(
              children: [
                SizedBox(
                  height: 42,
                  child: Row(
                    children: [
                      Expanded(child: _line(title, size: 28, color: _cyan)),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  void _zoomTable(List<ElementData> elements) => _popup(
    (context) => StatefulBuilder(
      builder: (context, update) => _dialog(
        title: 'Discover the 18 Groups · tap a column',
        child: Column(
          children: [
            Expanded(
              child: _table(
                elements,
                onChoose: (group) {
                  _chooseGroup(group);
                  update(() {});
                },
              ),
            ),
            const SizedBox(height: 9),
            SizedBox(
              height: 60,
              child: _paragraph(
                'Group $_group · ${_names[_group - 1]}\n${_groupInfo(_group)}',
                size: 20,
              ),
            ),
          ],
        ),
      ),
    ),
  );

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
                  key: const ValueKey('session4-artboard'),
                  width: constraints.maxWidth / _scale,
                  height: constraints.maxHeight / _scale,
                  child: Column(
                    children: [
                      SizedBox(height: 86, child: _header()),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: FutureBuilder<List<ElementData>>(
                            future: _data,
                            builder: (context, snapshot) {
                              if (snapshot.hasError) {
                                return Center(
                                  child: _line(
                                    'Unable to load the table. Reopen Session 4 to retry.',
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
                      SizedBox(height: 54, child: _activityButtons()),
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
        _navigation(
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
              _line('SESSION 4  /  THE PERIODIC TABLE', color: _cyan, size: 15),
              Expanded(
                child: _line('Discover the 18 Groups', size: 32, italic: true),
              ),
              _line(
                'Understand the 18 vertical columns of the periodic table.',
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
          child: Tooltip(
            message: 'Explore 18 groups, read 4 words, compare elements, place 6 cards, finish the quiz.',
            child: _Panel(
              color: _cyan,
              child: Row(
                children: [
                  const Icon(Icons.insights, color: _cyan, size: 22),
                  const SizedBox(width: 8),
                  Expanded(child: _line('Session 4 progress', size: 14)),
                  _line(
                    '$_progress / 5',
                    key: const ValueKey('session4-progress'),
                    size: 19,
                    color: _cyan,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        _navigation(
          'Home',
          'home_button.png',
          () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ],
    ),
  );

  Widget _navigation(String label, String file, VoidCallback onTap) =>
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

  // Match Session 3's private layout helpers without changing that session.
  Widget _activityButtons() => Padding(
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
              () => _changeActivity(activity),
              key: ValueKey('session4-${activity.name}-button'),
              color: [_cyan, _cyan, _green, _purple, _gold][activity.index],
              active: _activity == activity,
            ),
          ),
        ],
      ],
    ),
  );

  Widget _content(List<ElementData> elements) {
    final content = switch (_activity) {
      _Activity.overview => Column(
        children: [
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 38, child: _discover(elements, compact: true)),
                const SizedBox(width: 10),
                Expanded(flex: 30, child: _explorer(elements)),
                const SizedBox(width: 10),
                Expanded(
                  flex: 32,
                  child: _classification(elements, compact: true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(height: 160, child: _quiz()),
        ],
      ),
      _Activity.play => _fullQuiz(),
      _ => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 48, child: _discover(elements)),
          const SizedBox(width: 14),
          Expanded(
            flex: 52,
            child: switch (_activity) {
              _Activity.learn => _learn(),
              _Activity.explore => _explorer(elements),
              _ => _classification(elements),
            },
          ),
        ],
      ),
    };
    return KeyedSubtree(
      key: ValueKey('session4-${_activity.name}-activity'),
      child: content,
    );
  }

  Widget _panelTitle(String title, IconData icon, Color color) => Container(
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
      ],
    ),
  );

  Widget _learn() {
    final word = _words[_word];
    return _Panel(
      color: _cyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _panelTitle('The 18 Groups', Icons.menu_book, _cyan),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: _line(
                  '${_word + 1} / 4 · ${word.term}',
                  key: const ValueKey('session4-lesson-title'),
                  color: _cyan,
                  size: 24,
                ),
              ),
              _line('${_readWords.length} read', size: 14),
            ],
          ),
          const SizedBox(height: 9),
          Expanded(
            flex: 3,
            child: _paragraph('Definition: ${word.definition}', size: 24),
          ),
          Expanded(
            flex: 4,
            child: _paragraph('Example: ${word.example}', size: 23),
          ),
          Expanded(
            flex: 3,
            child: _paragraph(
              'Why it matters: ${word.importance}',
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
                    _word == 0 ? null : () => setState(() => _word--),
                    key: const ValueKey('session4-lesson-previous'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _button(
                    _word == 3 ? 'Finish learning' : 'Read & continue',
                    () {
                      final last = _word == 3;
                      setState(() {
                        _readWords.add(_word);
                        if (_word < 3) _word++;
                      });
                      if (last) _changeActivity(_Activity.explore);
                    },
                    key: const ValueKey('session4-lesson-next'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _heading(String file, String label, {Widget? trailing}) => SizedBox(
    height: 37,
    child: Row(
      children: [
        Expanded(
          child: Image.asset(
            '$_assets$file',
            fit: BoxFit.contain,
            alignment: Alignment.centerLeft,
            semanticLabel: label,
          ),
        ),
        ?trailing,
      ],
    ),
  );

  Color _groupColor(int group) => switch (group) {
    1 => _red,
    2 => _green,
    17 => _gold,
    18 => _purple,
    _ => Color.lerp(_cyan, _purple, (group - 3).clamp(0, 13) / 13)!,
  };

  Widget _discover(List<ElementData> elements, {bool compact = false}) =>
      _Panel(
        color: _cyan,
        child: Column(
          children: [
            SizedBox(
              height: 37,
              child: Row(
                children: [
                  Expanded(
                    child: _panelTitle('The 18 Groups', Icons.menu_book, _cyan),
                  ),
                  IconButton(
                    key: const ValueKey('session4-scientific-words'),
                    tooltip: 'Scientific Words',
                    onPressed: _scientificWords,
                    icon: const Icon(
                      Icons.text_snippet_outlined,
                      color: _cyan,
                      size: 23,
                    ),
                  ),
                  IconButton(
                    key: const ValueKey('session4-zoom-table'),
                    tooltip: 'Enlarge periodic table',
                    onPressed: () => _zoomTable(elements),
                    icon: const Icon(
                      Icons.open_in_full,
                      size: 23,
                      color: _cyan,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            SizedBox(
              height: 32,
              child: _paragraph(
                'The periodic table has 18 vertical columns called groups. Tap a number or element.',
                size: 17,
              ),
            ),
            const SizedBox(height: 5),
            Expanded(child: _table(elements)),
            const SizedBox(height: 5),
            _line(
              'Group $_group · ${_names[_group - 1]}',
              key: const ValueKey('session4-group-name'),
              size: 20,
              color: _groupColor(_group),
            ),
            SizedBox(
              height: compact ? 45 : 72,
              child: _paragraph(
                _groupInfo(_group),
                key: const ValueKey('session4-group-info'),
                size: compact ? 14 : 18,
              ),
            ),
            SizedBox(
              height: 31,
              child: Row(
                children: [
                  for (final group in _families) ...[
                    if (group != 1) const SizedBox(width: 6),
                    Expanded(
                      child: _button(
                        'Group $group',
                        () => _chooseGroup(group),
                        key: ValueKey('session4-family-$group'),
                        color: _groupColor(group),
                        active: _group == group,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );

  Widget _table(List<ElementData> elements, {ValueChanged<int>? onChoose}) {
    final byNumber = {for (final element in elements) element.number: element};
    void choose(int group) => (onChoose ?? _chooseGroup)(group);
    return Column(
      children: [
        Expanded(
          flex: 7,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var column = 0; column < 18; column++)
                Expanded(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: .5),
                    decoration: BoxDecoration(
                      color: _groupColor(column + 1)
                          .withValues(alpha: _group == column + 1 ? .28 : .09),
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(
                        color: _groupColor(column + 1)
                            .withValues(alpha: _group == column + 1 ? 1 : .28),
                        width: .8,
                      ),
                    ),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 24,
                          child: Semantics(
                            label: 'Group ${column + 1}, ${_names[column]}',
                            button: true,
                            child: InkWell(
                              key: ValueKey('session4-column-${column + 1}'),
                              onTap: () => choose(column + 1),
                              child: Center(
                                child: _line(
                                  '${column + 1}',
                                  size: 13,
                                  color: _groupColor(column + 1),
                                ),
                              ),
                            ),
                          ),
                        ),
                        for (var row = 0; row < 7; row++)
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(.7),
                              child: _cell(
                                byNumber[PeriodicTableLayout.atomicNumberAt(
                                  row,
                                  column,
                                )],
                                () => choose(column + 1),
                                marker: column == 2 && row >= 5
                                    ? row == 5
                                          ? '57–71'
                                          : '89–103'
                                    : null,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          flex: 2,
          child: Column(
            children: [
              for (var row = 7; row < 9; row++)
                Expanded(
                  child: Row(
                    children: [
                      for (var col = 0; col < 18; col++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(.7),
                            child: _cell(
                              byNumber[PeriodicTableLayout.atomicNumberAt(
                                row,
                                col,
                              )],
                              null,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SizedBox(
          height: 13,
          child: _line(
            'f-block rows: Periods 6 & 7 · not extra groups',
            size: 11,
            color: const Color(0xFFBDDBFF),
          ),
        ),
      ],
    );
  }

  Widget _cell(ElementData? element, VoidCallback? onTap, {String? marker}) {
    if (element == null) {
      return marker == null
          ? const SizedBox.shrink()
          : Center(child: _line(marker, size: 7, color: _purple));
    }
    final location = session4Location(element.number);
    final tile = ElementTile(
      number: element.number,
      symbol: element.symbol,
      category: element.category,
      highlightColor: location.group == _group ? _groupColor(_group) : null,
    );
    return Tooltip(
      message:
          '${element.name} · Z=${element.number} · Period ${location.period}${location.group == null ? ' · f-block' : ' · Group ${location.group}'}',
      child: Semantics(
        label:
            '${element.name}, atomic number ${element.number}, period ${location.period}${location.group == null ? ', f-block' : ', group ${location.group}'}',
        button: onTap != null,
        child: InkWell(
          key: ValueKey('session4-element-${element.number}'),
          onTap: onTap,
          child: tile,
        ),
      ),
    );
  }

  Widget _explorer(List<ElementData> elements) {
    final byNumber = {for (final element in elements) element.number: element};
    return _Panel(
      color: _green,
      child: Column(
        children: [
          _heading('explorer_heading.png', 'Group Explorer'),
          const SizedBox(height: 6),
          SizedBox(
            height: 29,
            child: Row(
              children: [
                for (final group in _families) ...[
                  if (group != 1) const SizedBox(width: 5),
                  Expanded(
                    child: _button(
                      'G$group',
                      () => _chooseGroup(group),
                      key: ValueKey('session4-compare-group-$group'),
                      color: _groupColor(group),
                      active: _compareGroup == group,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 5),
          _line(
            'Group $_compareGroup · ${_names[_compareGroup - 1]}',
            size: 20,
            color: _green,
          ),
          _line(
            'Tap a member to change comparison ${_slot == 0 ? 'A' : 'B'}.',
            size: 12,
          ),
          const SizedBox(height: 5),
          Expanded(
            flex: 5,
            child: Column(
              children: [
                for (final number in _members[_compareGroup]!)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: InkWell(
                        key: ValueKey('session4-member-$number'),
                        onTap: () => _compare(number),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 170),
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(9),
                            color: _pair.contains(number)
                                ? _green.withValues(alpha: .16)
                                : const Color(0xFF081437),
                            border: Border.all(
                              color: _pair.contains(number)
                                  ? _green
                                  : const Color(0xFF205A7D),
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 33,
                                child: _line(
                                  byNumber[number]!.symbol,
                                  size: 24,
                                  color: _groupColor(_compareGroup),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: _line(byNumber[number]!.name, size: 17),
                              ),
                              Expanded(
                                flex: 4,
                                child: _line(
                                  'Z $number · P${session4Location(number).period} · G$_compareGroup',
                                  size: 12,
                                ),
                              ),
                              const SizedBox(width: 4),
                              SizedBox(
                                width: 16,
                                child: _line(
                                  _pair[0] == number
                                      ? 'A'
                                      : _pair[1] == number
                                      ? 'B'
                                      : '',
                                  size: 15,
                                  color: _green,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            flex: 3,
            child: Column(
              children: [
                for (var slot = 0; slot < 2; slot++)
                  Expanded(
                    child: InkWell(
                      key: ValueKey('session4-slot-$slot'),
                      onTap: () => setState(() => _slot = slot),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: _paragraph(
                          '${slot == 0 ? 'A' : 'B'} · ${byNumber[_pair[slot]]!.name} (${byNumber[_pair[slot]]!.symbol}), Z=${_pair[slot]}, P${session4Location(_pair[slot]).period}, G$_compareGroup\n${_properties[_pair[slot]]}',
                          key: ValueKey('session4-comparison-$slot'),
                          size: 15,
                          color: _slot == slot
                              ? const Color(0xFFB8FFDC)
                              : Colors.white,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            height: 48,
            child: _paragraph(
              _differences[_compareGroup]!,
              size: 14,
              color: const Color(0xFFB8FFDC),
            ),
          ),
          _line(
            'Examples shown; the full table includes other members.',
            size: 10,
          ),
        ],
      ),
    );
  }

  Widget _classification(List<ElementData> elements, {bool compact = false}) {
    final byNumber = {for (final element in elements) element.number: element};
    final remaining = _cards
        .where((number) => !_placed.contains(number))
        .toList();
    return _Panel(
      color: _purple,
      child: Column(
        children: [
          _heading('classification_heading.png', 'Group Classification'),
          const SizedBox(height: 5),
          _line(
            'Group It · Drag cards into a group below.',
            size: compact ? 13 : 17,
          ),
          const SizedBox(height: 7),
          Expanded(
            flex: 2,
            child: remaining.isEmpty
                ? Center(
                    child: _line(
                      'All 6 elements grouped! ✓',
                      color: _green,
                      size: 22,
                    ),
                  )
                : Column(
                    children: [
                      for (
                        var row = 0;
                        row < (remaining.length / 3).ceil();
                        row++
                      )
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (
                                  var col = 0;
                                  col < math.min(3, remaining.length - row * 3);
                                  col++
                                ) ...[
                                  if (col > 0) const SizedBox(width: 6),
                                  Expanded(
                                    child: _source(
                                      byNumber[remaining[row * 3 + col]]!,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 4),
          _line(
            '${_placed.length} / 6 correct${_selectedCard == null ? '' : ' · ${byNumber[_selectedCard]!.symbol} selected'}',
            key: const ValueKey('session4-placed-count'),
            size: compact ? 12 : 15,
            color: _purple,
          ),
          const SizedBox(height: 7),
          Expanded(
            flex: 3,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final group in [1, 17, 18]) ...[
                  if (group != 1) const SizedBox(width: 7),
                  Expanded(child: _target(group, byNumber, compact: compact)),
                ],
              ],
            ),
          ),
          SizedBox(
            height: compact ? 32 : 37,
            child: Semantics(
              liveRegion: true,
              child: _paragraph(
                _dropFeedback,
                key: const ValueKey('session4-drop-feedback'),
                size: compact ? 13 : 17,
                color: _dropCorrect == null
                    ? Colors.white
                    : _dropCorrect!
                    ? _green
                    : _red,
              ),
            ),
          ),
          SizedBox(
            height: 30,
            child: _button(
              'Retry Group It',
              () => setState(() {
                _placed.clear();
                _selectedCard = null;
                _dropCorrect = null;
                _dropFeedback = 'Drag a card, or tap a card then a group.';
              }),
              key: const ValueKey('session4-retry'),
              color: _purple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _source(ElementData element) {
    final artwork = switch (element.number) {
      3 => 'lithium_small_card.png',
      11 => 'sodium_small_card.png',
      19 => 'potassium_small_card.png',
      17 => 'challenge_chlorine_card.png',
      _ => null,
    };
    Widget card() => Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          colors: [_purple.withValues(alpha: .3), const Color(0xFF0B1040)],
        ),
        border: Border.all(
          color: _selectedCard == element.number ? _gold : _purple,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Expanded(
            flex: 2,
            child: artwork == null
                ? _line(element.symbol, size: 27)
                : Image.asset(
                    '$_assets$artwork',
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
          ),
          Expanded(child: _line(element.name, size: 12)),
        ],
      ),
    );
    return Semantics(
      label: '${element.name}, drag or tap to select',
      button: true,
      child: Draggable<int>(
        key: ValueKey('session4-card-${element.number}'),
        data: element.number,
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: 94 * _scale,
            height: 57 * _scale,
            child: FittedBox(
              child: SizedBox(width: 94, height: 57, child: card()),
            ),
          ),
        ),
        childWhenDragging: const SizedBox.shrink(),
        child: InkWell(
          onTap: () => setState(() => _selectedCard = element.number),
          child: card(),
        ),
      ),
    );
  }

  Widget _target(
    int group,
    Map<int, ElementData> elements, {
    bool compact = false,
  }) => DragTarget<int>(
    // Accept all unplaced cards, including wrong answers, so feedback teaches.
    onWillAcceptWithDetails: (details) =>
        _cards.contains(details.data) && !_placed.contains(details.data),
    onAcceptWithDetails: (details) => _place(details.data, group),
    builder: (context, candidates, rejected) => InkWell(
      key: ValueKey('session4-target-$group'),
      onTap: () {
        if (_selectedCard != null) _place(_selectedCard!, group);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: candidates.isEmpty ? _groupColor(group) : Colors.white,
            width: candidates.isEmpty ? 1.5 : 2.5,
          ),
          color: _groupColor(group)
              .withValues(alpha: candidates.isEmpty ? .09 : .28),
        ),
        child: Column(
          children: [
            _line(
              'Group $group',
              size: compact ? 15 : 18,
              color: _groupColor(group),
            ),
            SizedBox(
              height: compact ? 20 : 28,
              child: _paragraph(_names[group - 1], size: compact ? 10 : 12),
            ),
            for (var slot = 0; slot < 3; slot++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Builder(
                    builder: (context) {
                      final placed = _cards
                          .where(
                            (number) =>
                                _placed.contains(number) &&
                                session4Location(number).group == group,
                          )
                          .toList();
                      final number = slot < placed.length ? placed[slot] : null;
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(
                              scale: animation,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                        child: number == null
                            ? Container(
                                key: ValueKey('empty-$slot'),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(7),
                                  border: Border.all(
                                    color: _groupColor(group)
                                        .withValues(alpha: .35),
                                  ),
                                ),
                              )
                            : Container(
                                key: ValueKey('session4-placed-$number'),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(7),
                                  color: _green.withValues(alpha: .2),
                                  border: Border.all(color: _green),
                                ),
                                child: _line(
                                  '✓ ${elements[number]!.symbol}',
                                  size: 23,
                                  color: _green,
                                ),
                              ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  String _choice(int value) =>
      _question == 4 ? '$value groups' : 'Group $value';

  Widget _quizChoices({bool wrap = false}) {
    final question = session4Questions[_question];
    return Column(
      children: [
        for (var row = 0; row < 2; row++) ...[
          if (row > 0) const SizedBox(height: 7),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var col = 0; col < 2; col++) ...[
                  if (col > 0) const SizedBox(width: 7),
                  Expanded(
                    child: _button(
                      _choice(_orders[_question][row * 2 + col]),
                      !_started || _answered
                          ? null
                          : () => _answer(_orders[_question][row * 2 + col]),
                      key: ValueKey('session4-answer-${row * 2 + col}'),
                      wrap: wrap,
                      color: !_answered
                          ? _gold
                          : _orders[_question][row * 2 + col] ==
                                question.correct
                          ? _green
                          : _orders[_question][row * 2 + col] ==
                                _answers[_question]
                          ? _red
                          : _gold,
                      active:
                          _answered &&
                          _orders[_question][row * 2 + col] == question.correct,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _fullQuiz() {
    final question = session4Questions[_question];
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
                            ? 'Guess the Group · Complete!'
                            : 'Guess the Group · ${_question + 1} / 5',
                        key: const ValueKey('session4-question-number'),
                        size: 26,
                        color: _gold,
                        italic: true,
                      ),
                    ),
                    _line(
                      'Score: $_score / 50',
                      key: const ValueKey('session4-score'),
                      size: 24,
                      color: _gold,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                if (_results)
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.emoji_events, color: _gold, size: 75),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _paragraph(
                            'Final score: $_score / 50\n${_score ~/ 10} of 5 correct\n${_score == 50 ? 'Excellent group finding!' : 'Keep exploring and try again!'}',
                            key: const ValueKey('session4-results'),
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
                      key: const ValueKey('session4-question'),
                      size: 33,
                    ),
                  ),
                  Expanded(flex: 4, child: _quizChoices(wrap: true)),
                  const SizedBox(height: 5),
                ],
                SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: _paragraph(
                            _results
                                ? 'Play again to try a new answer order.'
                                : !_answered
                                ? 'Choose an answer. Each correct answer earns 10 points.'
                                : _answers[_question] == null
                                ? 'Time’s up! ${_choice(question.correct)} is correct.'
                                : correct
                                ? '✓ Correct! +10 points'
                                : '✗ ${_choice(question.correct)} is correct.',
                            key: const ValueKey('session4-quiz-feedback'),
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
                        width: 200,
                        child: _button(
                          _results
                              ? 'Play Again'
                              : !_started
                              ? 'Start Quiz'
                              : _question == 4
                              ? 'See Results'
                              : 'Next Question',
                          _results || !_started || _answered
                              ? _quizAction
                              : null,
                          key: const ValueKey('session4-quiz-action'),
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
                _line('GROUP CHALLENGE', color: _gold, size: 20),
                const SizedBox(height: 12),
                _line(
                  _results
                      ? 'Quiz finished'
                      : _started && !_answered
                      ? 'Time left'
                      : 'Ready when you are',
                  size: 16,
                  color: _gold,
                ),
                SizedBox(
                  height: 58,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.timer_outlined, color: _gold, size: 34),
                      const SizedBox(width: 6),
                      Flexible(
                        child: _line(
                          '00:${_seconds.toString().padLeft(2, '0')}',
                          key: const ValueKey('session4-countdown'),
                          size: 34,
                          color: _seconds <= 5 ? _red : _gold,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Image.asset(
                    '${_assets}challenge_message.png',
                    fit: BoxFit.contain,
                    excludeFromSemantics: true,
                  ),
                ),
                Expanded(
                  child: _paragraph(
                    'Look at the column.\nFind its family.\nGuess the group!',
                    size: 19,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 36,
                  child: _button(
                    'Scientific Words',
                    _scientificWords,
                    key: const ValueKey('session4-scientific-words'),
                    color: _cyan,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quiz() {
    final question = session4Questions[_question];
    final correct = _answered && _answers[_question] == question.correct;
    return _Panel(
      color: _gold,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 34,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _line(
                  _results
                      ? 'Guess the Group · Complete!'
                      : 'Guess the Group · ${_question + 1} / 5',
                  key: const ValueKey('session4-question-number'),
                  size: 21,
                  color: _gold,
                ),
                Expanded(
                  child: _paragraph(
                    _results
                        ? 'Final score: $_score / 50\n${_score ~/ 10} of 5 correct'
                        : question.prompt,
                    key: ValueKey(
                      _results ? 'session4-results' : 'session4-question',
                    ),
                    size: _results ? 27 : 23,
                  ),
                ),
                _line(
                  'Score: $_score / 50',
                  key: const ValueKey('session4-score'),
                  size: 19,
                  color: _gold,
                ),
                if (_answered && !_results)
                  SizedBox(
                    height: 25,
                    child: Semantics(
                      liveRegion: true,
                      child: _paragraph(
                        _answers[_question] == null
                            ? 'Time’s up! ${_choice(question.correct)} is correct.'
                            : correct
                            ? '✓ Correct! +10 points'
                            : '✗ ${_choice(question.correct)} is correct.',
                        key: const ValueKey('session4-quiz-feedback'),
                        size: 14,
                        color: correct ? _green : _red,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 39,
            child: _results
                ? Center(
                    child: _line(
                      _score == 50
                          ? 'Excellent group finding!'
                          : 'Keep exploring and try again!',
                      color: _green,
                      size: 27,
                    ),
                  )
                : _quizChoices(),
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 16,
            child: Column(
              children: [
                _line(
                  _results
                      ? 'Quiz finished'
                      : _started && !_answered
                      ? 'Time left'
                      : 'Ready when you are',
                  size: 14,
                  color: _gold,
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.timer_outlined, color: _gold, size: 34),
                      const SizedBox(width: 6),
                      Flexible(
                        child: _line(
                          '00:${_seconds.toString().padLeft(2, '0')}',
                          key: const ValueKey('session4-countdown'),
                          size: 34,
                          color: _seconds <= 5 ? _red : _gold,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 36,
                  child: _button(
                    _results
                        ? 'Play Again'
                        : !_started
                        ? 'Start Quiz'
                        : _question == 4
                        ? 'See Results'
                        : 'Next Question',
                    _results || !_started || _answered ? _quizAction : null,
                    key: const ValueKey('session4-quiz-action'),
                    color: _gold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 11,
            child: Image.asset(
              '${_assets}challenge_message.png',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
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
  String text, {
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
        text,
        key: key,
        style: TextStyle(
          color: color,
          fontSize: size,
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
  bool active = false,
  bool wrap = false,
}) => Semantics(
  button: true,
  enabled: onTap != null,
  selected: active,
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
            color: color.withValues(alpha: onTap != null || active ? 1 : .5),
            width: active ? 2.5 : 1.5,
          ),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              color.withValues(alpha: active ? .48 : .20),
              const Color(0xFF07153E),
            ],
          ),
          boxShadow: active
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
  const _Panel({required this.color, required this.child});
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(11),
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
