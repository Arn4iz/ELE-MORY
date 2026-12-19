import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'audio_balance.dart';
import 'package:flutter/material.dart';

import 'student_profile.dart';

const _assets = 'assets/session5/';
const _cyan = Color(0xFF0DE5FF);
const _green = Color(0xFF43FF96);
const _purple = Color(0xFFDA83FF);
const _gold = Color(0xFFFFC53D);
const _red = Color(0xFFFF657C);

class Session5Atom {
  const Session5Atom(
    this.name,
    this.symbol,
    this.number,
    this.shells,
    this.group,
  );
  final String name;
  final String symbol;
  final int number;
  final List<int> shells;
  final int group;
  int get valence => shells.last;
  String get arrangement => shells.join('–');
}

/// Neutral, ground-state main-group atoms used throughout this session.
const session5Atoms = [
  Session5Atom('Lithium', 'Li', 3, [2, 1], 1),
  Session5Atom('Sodium', 'Na', 11, [2, 8, 1], 1),
  Session5Atom('Magnesium', 'Mg', 12, [2, 8, 2], 2),
  Session5Atom('Chlorine', 'Cl', 17, [2, 8, 7], 17),
  Session5Atom('Neon', 'Ne', 10, [2, 8], 18),
];

/// Electrons keep their identities while moving between shells and the tray.
/// Every atom has its own build, so changing activities/elements retains work.
class Session5Build {
  Session5Build(this.atom) : _placements = List<int?>.filled(atom.number, null);
  final Session5Atom atom;
  final List<int?> _placements;
  bool checked = false;
  String? feedback;
  Map<String, dynamic> captureCheckpoint() => {
    'placements': _placements,
    'checked': checked,
    'feedback': feedback,
  };

  void restoreCheckpoint(Map<String, dynamic> data) {
    _placements.setAll(0, List<int?>.from(data['placements']));
    checked = data['checked'];
    feedback = data['feedback'];
  }

  List<int?> get placements => List.unmodifiable(_placements);
  List<int> get counts => List.generate(
    atom.shells.length,
    (shell) => _placements.where((value) => value == shell).length,
  );
  int get placedCount => _placements.whereType<int>().length;
  bool get allPlaced => placedCount == atom.number;
  bool get correct =>
      checked &&
      allPlaced &&
      List.generate(
        atom.shells.length,
        (shell) => counts[shell] == atom.shells[shell],
      ).every((match) => match);

  void place(int electron, int shell) {
    RangeError.checkValidIndex(electron, _placements, 'electron');
    RangeError.checkValidIndex(shell, atom.shells, 'shell');
    _placements[electron] = shell;
    checked = false;
    feedback = null;
  }

  void remove(int electron) {
    RangeError.checkValidIndex(electron, _placements, 'electron');
    _placements[electron] = null;
    checked = false;
    feedback = null;
  }

  bool? check() {
    if (!allPlaced || checked) return null;
    checked = true;
    feedback = correct
        ? 'Correct! Shell ${atom.shells.length} has ${atom.valence} valence ${atom.valence == 1 ? 'electron' : 'electrons'} → Group ${atom.group}.'
        : 'Not quite. Rearrange the electrons, then check again.';
    return correct;
  }

  void retry() {
    final kept = List.filled(atom.shells.length, 0);
    for (var electron = 0; electron < atom.number; electron++) {
      final shell = _placements[electron];
      if (shell == null) continue;
      if (kept[shell] < atom.shells[shell]) {
        kept[shell]++;
      } else {
        _placements[electron] = null;
      }
    }
    checked = false;
    feedback = 'Correct shell placements kept. Place the remaining electrons.';
  }

  void reset() {
    _placements.fillRange(0, atom.number, null);
    checked = false;
    feedback = 'Arrangement reset. Place all ${atom.number} electrons.';
  }
}

const _lessons = [
  (
    title: 'Valence Electron',
    definition: 'An electron in the outermost occupied shell of an atom.',
    example: 'Sodium has one electron in its outermost occupied shell.',
    importance: 'Valence electrons help explain bonding, group patterns, and an element’s reactivity.',
  ),
  (
    title: 'Electron Configuration',
    definition: 'How electrons are arranged in an atom.',
    example: 'Sodium’s electron configuration is 1s² 2s² 2p⁶ 3s¹.',
    importance: 'Explains how electrons occupy energy levels and orbitals, helping explain chemical behavior.',
  ),
  (
    title: 'Outer Shell',
    definition: 'The outermost occupied shell of an atom.',
    example: 'Sodium’s outer shell contains one electron.',
    importance: 'Its electrons are involved in chemical bonding and reactions.',
  ),
  (
    title: 'Chemical Reactivity',
    definition: 'How easily an element reacts with other substances.',
    example: 'Sodium reacts readily with water and must be stored carefully under suitable conditions.',
    importance: 'Helps predict chemical changes and determine appropriate safety precautions.',
  ),
];
const _objectives = [
  'Explain the relationship between valence electrons and the arrangement of elements in groups.',
  'Identify the number of valence electrons of selected main-group elements.',
  'Appreciate how atomic structure creates patterns in the periodic table.',
];

enum _Activity { overview, learn, explore, simulate, play }

typedef _Electron = ({int atom, int id});

class Session5Screen extends StatefulWidget {
  const Session5Screen({super.key, this.soundPlayer, this.random});
  @visibleForTesting
  final Future<void> Function(String file)? soundPlayer;
  @visibleForTesting
  final math.Random? random;

  @override
  State<Session5Screen> createState() => _Session5ScreenState();
}

class _Session5ScreenState extends State<Session5Screen>
    with SessionTracking<Session5Screen> {
  @override
  Iterable<int> get startedActivities => [
    if (_activity != _Activity.overview) _activity.index - 1,
  ];

  @override
  Map<String, dynamic> captureCheckpoint() => {
    'activity': _activity.name,
    'lesson': _lesson,
    'learnShell': _learnShell,
    'slot': _slot,
    'explored': _explored,
    'challenge': _challenge,
    'selectedElectron': _selectedElectron,
    'question': _question,
    'valenceAnswer': _valenceAnswer,
    'groupAnswer': _groupAnswer,
    'gameFinished': _gameFinished,
    'read': _read.toList(),
    'pair': _pair,
    'matches': _matches,
    'valenceChoices': _valenceChoices,
    'groupChoices': _groupChoices,
    'builds': [for (final item in _builds) item.captureCheckpoint()],
    'gameAtoms': [for (final atom in _gameAtoms) session5Atoms.indexOf(atom)],
  };

  @override
  void restoreCheckpoint(Map<String, dynamic> data) {
    _activity = _Activity.values.byName(data['activity']);
    _lesson = data['lesson'];
    _learnShell = data['learnShell'];
    _slot = data['slot'];
    _explored = data['explored'];
    _challenge = data['challenge'];
    _selectedElectron = data['selectedElectron'];
    _question = data['question'];
    _valenceAnswer = data['valenceAnswer'];
    _groupAnswer = data['groupAnswer'];
    _gameFinished = data['gameFinished'];
    _read
      ..clear()
      ..addAll(List<int>.from(data['read']));
    _pair.setAll(0, List<int>.from(data['pair']));
    _matches
      ..clear()
      ..addAll(List<bool>.from(data['matches']));
    _valenceChoices = [
      for (final row in data['valenceChoices']) List<int>.from(row),
    ];
    _groupChoices = [
      for (final row in data['groupChoices']) List<int>.from(row),
    ];
    for (var i = 0; i < _builds.length; i++) {
      _builds[i].restoreCheckpoint(data['builds'][i]);
    }
    _gameAtoms = [for (final i in data['gameAtoms']) session5Atoms[i]];
  }

  @override
  int get sessionNumber => 5;

  @override
  List<double> get activityProgress => [
    _read.length / 4,
    _explored ? 1 : 0,
    _builds.where((build) => build.correct).length / _builds.length,
    _gameFinished ? 1 : _question / 5,
  ];

  _Activity _activity = _Activity.overview;
  int _lesson = 0;
  final _read = <int>{};
  int _learnShell = 2;
  final _pair = [0, 1];
  int _slot = 0;
  bool _explored = false;
  final _builds = [for (final atom in session5Atoms) Session5Build(atom)];
  int _challenge = 1;
  int? _selectedElectron;
  Session5Build get _build => _builds[_challenge];
  late final math.Random _random = widget.random ?? math.Random();
  late List<Session5Atom> _gameAtoms = List.of(session5Atoms)..shuffle(_random);
  late List<List<int>> _valenceChoices = _shuffleChoices([1, 2, 7, 8]);
  late List<List<int>> _groupChoices = _shuffleChoices([1, 2, 17, 18]);
  int _question = 0;
  int? _valenceAnswer;
  int? _groupAnswer;
  final _matches = <bool>[];
  bool _gameFinished = false;
  bool get _answered => _matches.length > _question;
  int get _score => _matches.where((correct) => correct).length * 10;
  int get _completed => [
    _read.length == 4,
    _explored,
    _builds.every((build) => build.correct),
    _gameFinished,
  ].where((done) => done).length;
  ForegroundAudioPlayer? _audio;
  double _scale = 1;

  List<List<int>> _shuffleChoices(List<int> values) => [
    for (var index = 0; index < 5; index++)
      List<int>.of(values)..shuffle(_random),
  ];

  @override
  void dispose() {
    _audio?.dispose();
    super.dispose();
  }

  Future<void> _sound(bool correct) async {
    // Use the bundled filename case on Android and other case-sensitive targets.
    final file = correct ? 'success.MP3' : 'wrong.MP3';
    try {
      if (widget.soundPlayer case final player?) {
        await player(file);
      } else {
        await (_audio ??= ForegroundAudioPlayer()).play(AssetSource('audio/$file'));
      }
    } catch (_) {
      /* Visual feedback remains available without audio. */
    }
  }

  void _mode(_Activity activity) => setState(() => _activity = activity);
  void _choose(int atom) => setState(() {
    _pair[_slot] = atom;
    _slot = 1 - _slot;
    _explored = true;
  });
  void _chooseChallenge(int index) => setState(() {
    _challenge = index;
    _selectedElectron = null;
  });
  void _drop(_Electron electron, int shell) {
    if (electron.atom != _build.atom.number) return;
    setState(() {
      _build.place(electron.id, shell);
      _selectedElectron = null;
    });
  }

  void _returnElectron(_Electron electron) {
    if (electron.atom != _build.atom.number) return;
    setState(() {
      _build.remove(electron.id);
      _selectedElectron = null;
    });
  }

  void _check() {
    final correct = _build.check();
    if (correct == null) return;
    setState(() {});
    _sound(correct);
  }

  void _match(int answer, {required bool valence}) {
    if (_answered || _gameFinished) return;
    bool? correct;
    setState(() {
      if (valence) {
        _valenceAnswer = answer;
      } else {
        _groupAnswer = answer;
      }
      if (_valenceAnswer != null && _groupAnswer != null) {
        final atom = _gameAtoms[_question];
        correct = _valenceAnswer == atom.valence && _groupAnswer == atom.group;
        _matches.add(correct!);
      }
    });
    if (correct != null) _sound(correct!);
  }

  void _nextMatch() => setState(() {
    if (!_answered) return;
    if (_question == 4) {
      _gameFinished = true;
    } else {
      _question++;
      _valenceAnswer = null;
      _groupAnswer = null;
    }
  });
  void _replay() => setState(() {
    _gameAtoms = List.of(session5Atoms)..shuffle(_random);
    _valenceChoices = _shuffleChoices([1, 2, 7, 8]);
    _groupChoices = _shuffleChoices([1, 2, 17, 18]);
    _question = 0;
    _valenceAnswer = null;
    _groupAnswer = null;
    _matches.clear();
    _gameFinished = false;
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
                  key: const ValueKey('session5-artboard'),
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
              _line('SESSION 5  /  THE PERIODIC TABLE', color: _cyan, size: 15),
              Expanded(
                child: _line(
                  'Valence Electrons and Element Arrangement',
                  size: 32,
                  italic: true,
                ),
              ),
              _line(
                'Discover outer electrons, bonding, and group patterns.',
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
                Expanded(child: _line('Session 5 progress', size: 14)),
                _line(
                  '$_completed / 4',
                  key: const ValueKey('session5-progress'),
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
              key: ValueKey('session5-${activity.name}-button'),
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
    final child = switch (_activity) {
      _Activity.overview => _overview(),
      _Activity.play => _play(),
      _ => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 48,
            child: switch (_activity) {
              _Activity.learn => _learnModel(),
              _Activity.explore => _elementSelector(),
              _ => _simulationModel(),
            },
          ),
          const SizedBox(width: 14),
          Expanded(
            flex: 52,
            child: switch (_activity) {
              _Activity.learn => _learn(),
              _Activity.explore => _comparison(),
              _ => _simulate(),
            },
          ),
        ],
      ),
    };
    return KeyedSubtree(
      key: ValueKey('session5-${_activity.name}-activity'),
      child: child,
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
                    for (var index = 0; index < _objectives.length; index++)
                      Expanded(
                        child: Row(
                          children: [
                            _line('${index + 1}', color: _cyan, size: 24),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _paragraph(_objectives[index], size: 17),
                            ),
                          ],
                        ),
                      ),
                    SizedBox(
                      height: 32,
                      child: _button(
                        'Learn the 4 scientific terms',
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
                    _title('Compare Atoms', Icons.search, _green),
                    const SizedBox(height: 8),
                    Expanded(
                      child: Row(
                        children: [
                          for (var slot = 0; slot < 2; slot++) ...[
                            if (slot > 0) const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                children: [
                                  _line(
                                    session5Atoms[_pair[slot]].symbol,
                                    color: slot == 0 ? _purple : _cyan,
                                    size: 26,
                                  ),
                                  Expanded(
                                    child: _AtomModel(
                                      atom: session5Atoms[_pair[slot]],
                                      onTap: () => _mode(_Activity.explore),
                                    ),
                                  ),
                                  _line(
                                    session5Atoms[_pair[slot]].arrangement,
                                    size: 19,
                                  ),
                                  _line(
                                    '${session5Atoms[_pair[slot]].valence} outer · G${session5Atoms[_pair[slot]].group}',
                                    size: 14,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 49,
                      child: _paragraph(
                        'Compare outer electrons, arrangements, and groups.',
                        size: 16,
                      ),
                    ),
                    SizedBox(
                      height: 32,
                      child: _button(
                        'Explore 5 elements',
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
                      'Build an Arrangement',
                      Icons.science_outlined,
                      _purple,
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          SizedBox(
                            width: 83,
                            child: Image.asset(
                              '${_assets}sodium_card.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _paragraph(
                              'Build Sodium\n2–8–1\nThen try Li, Mg, Cl, and Ne.',
                              size: 19,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _paragraph(
                        'Drag electrons into shells. Rearrange them, then check the complete atom. Gold highlights the valence electrons after success.',
                        size: 17,
                      ),
                    ),
                    _line(
                      '${_builds.where((build) => build.correct).length} / 5 atoms built',
                      size: 16,
                      color: _purple,
                    ),
                    const SizedBox(height: 9),
                    SizedBox(
                      height: 32,
                      child: _button(
                        'Start building',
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
                width: 100,
                child: Image.asset(
                  '${_assets}flask_icon.png',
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
                      'Valence Match',
                      Icons.sports_esports_outlined,
                      _gold,
                    ),
                    Expanded(
                      child: _paragraph(
                        'Match Element → Valence Electrons → Group.\nUse the patterns you discover in atomic structure.',
                        size: 21,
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
                    _line('Score: $_score / 50', size: 24, color: _gold),
                    const SizedBox(height: 9),
                    _line('${_matches.length} / 5 matches answered', size: 15),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 37,
                      child: _button(
                        _gameFinished ? 'View results' : 'Play Valence Match',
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

  Widget _learnModel() => _Panel(
    color: _cyan,
    child: Column(
      children: [
        _title('Electron-Shell Model', Icons.bubble_chart, _cyan),
        const SizedBox(height: 10),
        _line('Sodium · Na · Atomic number 11', size: 23, color: _cyan),
        Expanded(
          child: _AtomModel(
            key: const ValueKey('session5-learn-model'),
            atom: session5Atoms[1],
            selectedShell: _learnShell,
            onShellTap: (shell) => setState(() => _learnShell = shell),
          ),
        ),
        _line(
          'Arrangement: 2–8–1 · Valence: 1 · Group 1',
          size: 20,
          color: _gold,
        ),
        SizedBox(
          height: 58,
          child: _paragraph(
            _learnShell == 2
                ? 'The glowing gold electron is in the outermost occupied shell. It is sodium’s single valence electron.'
                : 'Shell ${_learnShell + 1} has ${session5Atoms[1].shells[_learnShell]} inner electrons. The valence electron is in shell 3.',
            key: const ValueKey('session5-model-feedback'),
            size: 18,
          ),
        ),
        _line(
          'Tap a shell to inspect it and replay the animation.',
          size: 14,
          color: _cyan,
        ),
        const SizedBox(height: 4),
        _line(
          'Simplified model · electrons do not follow fixed paths.',
          size: 12,
        ),
      ],
    ),
  );

  Widget _learn() {
    final lesson = _lessons[_lesson];
    return _Panel(
      color: _cyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title('Valence Electrons', Icons.menu_book, _cyan),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: _line(
                  '${_lesson + 1} / 4 · ${lesson.title}',
                  key: const ValueKey('session5-lesson-title'),
                  size: 24,
                  color: _cyan,
                ),
              ),
              _line('${_read.length} read', size: 14),
            ],
          ),
          Expanded(
            flex: 3,
            child: _paragraph('Definition: ${lesson.definition}', size: 23),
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
                    _lesson == 0 ? null : () => setState(() => _lesson--),
                    key: const ValueKey('session5-lesson-previous'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _button(
                    _lesson == 3 ? 'Finish learning' : 'Read & continue',
                    () {
                      final last = _lesson == 3;
                      setState(() {
                        _read.add(_lesson);
                        if (!last) _lesson++;
                      });
                      if (last) _mode(_Activity.explore);
                    },
                    key: const ValueKey('session5-lesson-next'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _comparisonText() {
    final a = session5Atoms[_pair[0]];
    final b = session5Atoms[_pair[1]];
    if (a.number == b.number) {
      return 'These are the same element, so their arrangements, valence electrons, and group are identical.';
    }
    if (a.group == b.group) {
      return '${a.name} and ${b.name} both have ${a.valence} valence electron and belong to Group ${a.group}. They have ${a.shells.length} and ${b.shells.length} occupied shells, respectively.';
    }
    return '${a.name} has ${a.valence} valence ${a.valence == 1 ? 'electron' : 'electrons'} (Group ${a.group}); ${b.name} has ${b.valence} (Group ${b.group}). Their different outer-shell populations create different group patterns.';
  }

  Widget _elementSelector() => _Panel(
    color: _cyan,
    child: Column(
      children: [
        _title('Select Elements', Icons.search, _cyan),
        const SizedBox(height: 10),
        _line(
          'Editing comparison ${_slot == 0 ? 'A' : 'B'}',
          color: _cyan,
          size: 21,
        ),
        SizedBox(
          height: 58,
          child: _paragraph(
            'Tap either comparison card, then choose an element below. Gold marks the outer shell and valence electrons.',
            size: 18,
          ),
        ),
        Expanded(
          flex: 5,
          child: Column(
            children: [
              for (var index = 0; index < session5Atoms.length; index++) ...[
                if (index > 0) const SizedBox(height: 7),
                Expanded(
                  child: _button(
                    '${session5Atoms[index].symbol} · ${session5Atoms[index].name} · ${session5Atoms[index].arrangement}',
                    () => _choose(index),
                    key: ValueKey(
                      'session5-select-${session5Atoms[index].symbol}',
                    ),
                    color: _pair[_slot] == index ? _green : _cyan,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          flex: 2,
          child: _paragraph(
            _comparisonText(),
            key: const ValueKey('session5-comparison-feedback'),
            size: 20,
            color: const Color(0xFFB7EFFF),
          ),
        ),
        _line(
          'Selected neutral main-group atoms · simplified models',
          size: 12,
        ),
      ],
    ),
  );

  Widget _comparison() => _Panel(
    color: _green,
    child: Column(
      children: [
        _title('Compare Atoms', Icons.search, _green),
        const SizedBox(height: 8),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var slot = 0; slot < 2; slot++) ...[
                if (slot > 0) const SizedBox(width: 10),
                Expanded(child: _comparisonCard(slot)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 10),
        _line(
          'Same outer-electron count → same group in these examples.',
          size: 15,
          color: _green,
        ),
      ],
    ),
  );

  Widget _comparisonCard(int slot) {
    final atom = session5Atoms[_pair[slot]];
    final color = slot == 0 ? _purple : _cyan;
    void select() => setState(() => _slot = slot);
    return InkWell(
      key: ValueKey('session5-comparison-slot-$slot'),
      onTap: select,
      child: _Panel(
        color: color,
        padding: const EdgeInsets.all(7),
        child: Column(
          children: [
            _line(
              '${slot == 0 ? 'A' : 'B'}${_slot == slot ? ' · SELECTING' : ' · TAP TO EDIT'}',
              size: 13,
              color: color,
            ),
            const SizedBox(height: 6),
            _line(
              '${atom.name} (${atom.symbol})',
              key: ValueKey('session5-comparison-name-$slot'),
              size: 23,
            ),
            _line('Atomic number: ${atom.number}', size: 16),
            Expanded(
              child: _AtomModel(atom: atom, onTap: select),
            ),
            _line(
              atom.arrangement,
              key: ValueKey('session5-arrangement-$slot'),
              size: 26,
            ),
            _line(
              '${atom.valence} valence ${atom.valence == 1 ? 'electron' : 'electrons'}',
              key: ValueKey('session5-valence-$slot'),
              size: 19,
              color: _gold,
            ),
            _line(
              'Group ${atom.group}',
              key: ValueKey('session5-comparison-group-$slot'),
              size: 23,
              color: color,
            ),
            const SizedBox(height: 7),
            _line('Gold: outer · Cyan: inner', size: 12),
          ],
        ),
      ),
    );
  }

  Widget _simulationModel() {
    final atom = _build.atom;
    return _Panel(
      color: _cyan,
      child: Column(
        children: [
          _title('Electron-Shell Model', Icons.bubble_chart, _cyan),
          const SizedBox(height: 8),
          _line(
            '${atom.name} (${atom.symbol}) · Z = ${atom.number}',
            size: 23,
            color: _cyan,
          ),
          _line('Target arrangement: ${atom.arrangement}', size: 18),
          Expanded(child: _shellBoard()),
          SizedBox(
            height: 42,
            child: _paragraph(
              _build.correct
                  ? 'Gold identifies the ${atom.valence} valence ${atom.valence == 1 ? 'electron' : 'electrons'} in the outermost shell.'
                  : 'Drag an electron to a shell. Drag placed electrons to move them, or tap an electron then a shell.',
              size: 17,
              color: _build.correct ? _gold : Colors.white,
            ),
          ),
          _line(
            'Simplified shell model · not to scale',
            size: 12,
            color: _cyan,
          ),
        ],
      ),
    );
  }

  Widget _shellBoard() {
    final build = _build;
    final atom = build.atom;
    final placements = build.placements;
    final counts = build.counts;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);
        final center = size.center(Offset.zero);
        final radius = _modelRadius(size);
        final positions = <int, Offset>{};
        for (var shell = 0; shell < counts.length; shell++) {
          final electrons = [
            for (var id = 0; id < atom.number; id++)
              if (placements[id] == shell) id,
          ];
          for (var index = 0; index < electrons.length; index++) {
            final angle = index * 2 * math.pi / electrons.length;
            positions[electrons[index]] =
                center +
                Offset(math.cos(angle), math.sin(angle)) *
                    (radius * (shell + 1) / counts.length);
          }
        }
        return Stack(
          key: ValueKey('session5-board-${atom.symbol}'),
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _AtomPainter(
                  atom: atom,
                  counts: counts,
                  time: 1,
                  highlight: build.correct,
                  drawElectrons: false,
                  fontFamily: DefaultTextStyle.of(context).style.fontFamily,
                ),
              ),
            ),
            for (var shell = 0; shell < counts.length; shell++)
              Positioned.fill(
                child: ClipPath(
                  clipper: _ShellBandClipper(shell, counts.length),
                  child: DragTarget<_Electron>(
                    key: ValueKey('session5-ring-${shell + 1}'),
                    onWillAcceptWithDetails: (details) =>
                        details.data.atom == atom.number,
                    onAcceptWithDetails: (details) =>
                        _drop(details.data, shell),
                    builder: (context, candidates, rejected) => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        if (_selectedElectron != null) {
                          _drop((
                            atom: atom.number,
                            id: _selectedElectron!,
                          ), shell);
                        }
                      },
                      child: ColoredBox(
                        color: candidates.isEmpty
                            ? Colors.transparent
                            : _cyan.withValues(alpha: .18),
                      ),
                    ),
                  ),
                ),
              ),
            for (final entry in positions.entries)
              AnimatedPositioned(
                key: ValueKey('session5-position-${entry.key}'),
                duration: const Duration(milliseconds: 220),
                left: entry.value.dx - 8,
                top: entry.value.dy - 8,
                width: 16,
                height: 16,
                child: _electron(
                  entry.key,
                  placed: true,
                  valence:
                      build.correct &&
                      placements[entry.key] == counts.length - 1,
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _electron(int id, {bool placed = false, bool valence = false}) {
    final atom = _build.atom;
    final color = valence ? _gold : _cyan;
    Widget dot() => AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
        border: Border.all(
          color: _selectedElectron == id ? Colors.white : color,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: valence ? .85 : .35),
            blurRadius: valence ? 13 : 4,
          ),
        ],
      ),
      child: const Center(
        child: FittedBox(
          child: Text(
            '−',
            style: TextStyle(
              color: Color(0xFF042549),
              fontSize: 13,
              height: 1,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
    return Semantics(
      label:
          'Electron ${id + 1}${placed ? ', shell ${_build.placements[id]! + 1}' : ', source tray'}',
      button: true,
      child: Draggable<_Electron>(
        key: ValueKey('session5-${placed ? 'placed' : 'source'}-electron-$id'),
        data: (atom: atom.number, id: id),
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox.square(dimension: 22 * _scale, child: dot()),
        ),
        childWhenDragging: Opacity(opacity: .2, child: dot()),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => setState(() => _selectedElectron = id),
          child: dot(),
        ),
      ),
    );
  }

  Widget _simulate() {
    final build = _build;
    final atom = build.atom;
    final remaining = [
      for (var id = 0; id < atom.number; id++)
        if (build.placements[id] == null) id,
    ];
    return _Panel(
      color: _purple,
      child: Column(
        children: [
          _title('Build ${atom.name}', Icons.science_outlined, _purple),
          const SizedBox(height: 8),
          SizedBox(
            height: 33,
            child: Row(
              children: [
                for (var index = 0; index < session5Atoms.length; index++) ...[
                  if (index > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _button(
                      session5Atoms[index].symbol,
                      () => _chooseChallenge(index),
                      key: ValueKey(
                        'session5-challenge-${session5Atoms[index].symbol}',
                      ),
                      color: _purple,
                      selected: _challenge == index,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 7),
          _line(
            '${build.placedCount} / ${atom.number} electrons placed',
            key: const ValueKey('session5-placed-count'),
            size: 19,
            color: _purple,
          ),
          const SizedBox(height: 7),
          Expanded(
            flex: 3,
            child: DragTarget<_Electron>(
              key: const ValueKey('session5-source-tray'),
              onWillAcceptWithDetails: (details) =>
                  details.data.atom == atom.number,
              onAcceptWithDetails: (details) => _returnElectron(details.data),
              builder: (context, candidates, rejected) => Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: _cyan.withValues(alpha: candidates.isEmpty ? .06 : .2),
                  border: Border.all(color: _cyan.withValues(alpha: .5)),
                ),
                child: Column(
                  children: [
                    _line(
                      'Source tray · ${remaining.length} electrons remaining',
                      size: 14,
                    ),
                    const SizedBox(height: 5),
                    Expanded(
                      child: remaining.isEmpty
                          ? Center(
                              child: _paragraph(
                                'All electrons are placed. Drag one here to return it, or move it to another shell.',
                                size: 16,
                              ),
                            )
                          : Column(
                              children: [
                                for (
                                  var row = 0;
                                  row < (remaining.length / 6).ceil();
                                  row++
                                )
                                  Expanded(
                                    child: Row(
                                      children: [
                                        for (
                                          var col = 0;
                                          col <
                                              math.min(
                                                6,
                                                remaining.length - row * 6,
                                              );
                                          col++
                                        )
                                          Expanded(
                                            child: Center(
                                              child: SizedBox.square(
                                                dimension: 22,
                                                child: _electron(
                                                  remaining[row * 6 + col],
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 7),
          Expanded(
            flex: 3,
            child: Column(
              children: [
                for (var shell = 0; shell < atom.shells.length; shell++) ...[
                  if (shell > 0) const SizedBox(height: 6),
                  Expanded(
                    child: DragTarget<_Electron>(
                      onWillAcceptWithDetails: (details) =>
                          details.data.atom == atom.number,
                      onAcceptWithDetails: (details) =>
                          _drop(details.data, shell),
                      builder: (context, candidates, rejected) => _button(
                        'Shell ${shell + 1}: ${build.counts[shell]} / ${atom.shells[shell]}',
                        () {
                          if (_selectedElectron != null) {
                            _drop((
                              atom: atom.number,
                              id: _selectedElectron!,
                            ), shell);
                          }
                        },
                        key: ValueKey('session5-shell-${shell + 1}'),
                        color: build.correct && shell == atom.shells.length - 1
                            ? _gold
                            : build.checked &&
                                  build.counts[shell] != atom.shells[shell]
                            ? _red
                            : _cyan,
                        selected: candidates.isNotEmpty,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            height: 50,
            child: Semantics(
              liveRegion: true,
              child: _paragraph(
                build.feedback ??
                    'Place all ${atom.number} electrons before checking. Tap or drag placed electrons to rearrange them.',
                key: const ValueKey('session5-build-feedback'),
                size: 17,
                color: build.checked
                    ? build.correct
                          ? _green
                          : _red
                    : Colors.white,
              ),
            ),
          ),
          SizedBox(
            height: 36,
            child: _button(
              'Check Arrangement',
              build.allPlaced && !build.checked ? _check : null,
              key: const ValueKey('session5-check'),
              color: _green,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: Row(
              children: [
                Expanded(
                  child: _button(
                    'Retry',
                    build.checked && !build.correct
                        ? () => setState(() {
                            build.retry();
                            _selectedElectron = null;
                          })
                        : null,
                    key: const ValueKey('session5-retry'),
                    color: _purple,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _button(
                    'Reset',
                    () => setState(() {
                      build.reset();
                      _selectedElectron = null;
                    }),
                    key: const ValueKey('session5-reset'),
                    color: _purple,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: _button(
                    'Next Element',
                    () => _chooseChallenge(
                      (_challenge + 1) % session5Atoms.length,
                    ),
                    key: const ValueKey('session5-next-element'),
                    color: _gold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _answers({required bool valence}) {
    final atom = _gameAtoms[_question];
    final choices = valence
        ? _valenceChoices[_question]
        : _groupChoices[_question];
    final picked = valence ? _valenceAnswer : _groupAnswer;
    final correct = valence ? atom.valence : atom.group;
    return Column(
      children: [
        _line(valence ? 'VALENCE ELECTRONS' : 'GROUP', size: 20, color: _gold),
        const SizedBox(height: 8),
        Expanded(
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
                            valence
                                ? '${choices[row * 2 + col]}'
                                : 'Group ${choices[row * 2 + col]}',
                            _answered
                                ? null
                                : () => _match(
                                    choices[row * 2 + col],
                                    valence: valence,
                                  ),
                            key: ValueKey(
                              'session5-${valence ? 'valence' : 'group'}-answer-${choices[row * 2 + col]}',
                            ),
                            color: _answered
                                ? choices[row * 2 + col] == correct
                                      ? _green
                                      : choices[row * 2 + col] == picked
                                      ? _red
                                      : _gold
                                : _gold,
                            selected: _answered
                                ? choices[row * 2 + col] == correct
                                : choices[row * 2 + col] == picked,
                            wrap: true,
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
      ],
    );
  }

  Widget _play() {
    final atom = _gameAtoms[_question];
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
                        _gameFinished
                            ? 'Valence Match · Complete!'
                            : 'Valence Match · Question ${_question + 1} / 5',
                        key: const ValueKey('session5-game-progress'),
                        color: _gold,
                        size: 26,
                        italic: true,
                      ),
                    ),
                    _line(
                      'Score: $_score / 50',
                      key: const ValueKey('session5-game-score'),
                      size: 24,
                      color: _gold,
                    ),
                  ],
                ),
                if (_gameFinished)
                  Expanded(
                    child: Row(
                      children: [
                        const Icon(Icons.emoji_events, color: _gold, size: 75),
                        const SizedBox(width: 15),
                        Expanded(
                          child: _paragraph(
                            'Final score: $_score / 50\n${_matches.where((correct) => correct).length} of 5 matches correct\n${_score == 50 ? 'Excellent! You found the group patterns.' : 'Explore the outer electrons and try again!'}',
                            key: const ValueKey('session5-game-results'),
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
                      '${atom.name} (${atom.symbol})',
                      key: const ValueKey('session5-game-element'),
                      size: 32,
                    ),
                  ),
                  Expanded(
                    flex: 4,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _answers(valence: true)),
                        const SizedBox(width: 16),
                        Expanded(child: _answers(valence: false)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                SizedBox(
                  height: 56,
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: _paragraph(
                            _gameFinished
                                ? 'Replay to try a new order.'
                                : !_answered
                                ? 'Select both the valence-electron count and the group.'
                                : '${_matches[_question] ? 'Correct! +10 points.' : 'Not quite.'} ${atom.name} → ${atom.valence} → Group ${atom.group}.',
                            key: const ValueKey('session5-game-feedback'),
                            size: 18,
                            color: !_answered || _gameFinished
                                ? Colors.white
                                : _matches[_question]
                                ? _green
                                : _red,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 190,
                        child: _button(
                          _gameFinished
                              ? 'Play Again'
                              : _question == 4
                              ? 'See Results'
                              : 'Next Element',
                          _gameFinished
                              ? _replay
                              : _answered
                              ? _nextMatch
                              : null,
                          key: const ValueKey('session5-game-next'),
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
                _line('VALENCE MATCH', size: 20, color: _gold),
                Expanded(flex: 3, child: _AtomModel(atom: atom)),
                Expanded(
                  child: _paragraph(
                    'Element → Valence Electrons → Group\nGold: outer electrons\nCyan: inner electrons',
                    size: 18,
                  ),
                ),
                const SizedBox(height: 8),
                _line(
                  '${_matches.length} / 5 answered',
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

double _modelRadius(Size size) => math.max(0, size.shortestSide / 2 - 28);

class _AtomModel extends StatefulWidget {
  const _AtomModel({
    super.key,
    required this.atom,
    this.selectedShell,
    this.onTap,
    this.onShellTap,
  });
  final Session5Atom atom;
  final int? selectedShell;
  final VoidCallback? onTap;
  final ValueChanged<int>? onShellTap;
  @override
  State<_AtomModel> createState() => _AtomModelState();
}

class _AtomModelState extends State<_AtomModel>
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
  void didUpdateWidget(_AtomModel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.atom.number != widget.atom.number) {
      _animation.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final size = Size(constraints.maxWidth, constraints.maxHeight);
      return Semantics(
        label:
            '${widget.atom.name}: ${widget.atom.arrangement}; ${widget.atom.valence} valence electrons in gold, group ${widget.atom.group}',
        button: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (details) {
            widget.onTap?.call();
            final distance =
                (details.localPosition - size.center(Offset.zero)).distance;
            final radius = _modelRadius(size);
            if (radius > 0) {
              widget.onShellTap?.call(
                (distance / radius * widget.atom.shells.length).round().clamp(
                      1,
                      widget.atom.shells.length,
                    ) -
                    1,
              );
            }
            _animation.forward(from: 0);
          },
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) => CustomPaint(
              size: size,
              painter: _AtomPainter(
                atom: widget.atom,
                counts: widget.atom.shells,
                time: MediaQuery.disableAnimationsOf(context)
                    ? 1
                    : _animation.value,
                selectedShell: widget.selectedShell,
                fontFamily: DefaultTextStyle.of(context).style.fontFamily,
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _AtomPainter extends CustomPainter {
  const _AtomPainter({
    required this.atom,
    required this.counts,
    required this.time,
    this.selectedShell,
    this.highlight = true,
    this.drawElectrons = true,
    this.fontFamily,
  });
  final Session5Atom atom;
  final List<int> counts;
  final double time;
  final int? selectedShell;
  final bool highlight;
  final bool drawElectrons;
  final String? fontFamily;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = _modelRadius(size);
    canvas.drawCircle(
      center,
      math.min(18, radius / 6),
      Paint()..color = _purple.withValues(alpha: .7),
    );
    void label(String value, Offset offset, Color color, double size) {
      final painter = TextPainter(
        text: TextSpan(
          text: value,
          style: TextStyle(
            color: color,
            fontSize: size,
            fontWeight: FontWeight.bold,
            fontFamily: fontFamily,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, offset);
    }

    if (radius >= 60) {
      label(atom.symbol, center - const Offset(10, 10), Colors.white, 16);
    }
    for (var shell = 0; shell < counts.length; shell++) {
      final outer = shell == counts.length - 1 && highlight;
      final color = outer ? _gold : _cyan;
      final r = radius * (shell + 1) / counts.length;
      canvas.drawCircle(
        center,
        r,
        Paint()
          ..color = color.withValues(alpha: .8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = selectedShell == shell || outer ? 2.2 : 1.3,
      );
      if (radius / counts.length >= 30) {
        label('n=${shell + 1}', center + Offset(r + 8, 5), color, 9);
      }
      if (!drawElectrons) continue;
      for (var electron = 0; electron < counts[shell]; electron++) {
        final angle =
            electron * 2 * math.pi / counts[shell] +
            time * 2 * math.pi * (shell.isEven ? 1 : -1);
        final position = center + Offset(math.cos(angle), math.sin(angle)) * r;
        final dot = (radius / 28).clamp(2.0, 4.0);
        if (outer) {
          final pulse = .5 + .5 * math.sin(time * 6 * math.pi).abs();
          canvas.drawCircle(
            position,
            dot * (2.2 + pulse),
            Paint()
              ..color = _gold.withValues(alpha: .22 + pulse * .2)
              ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
          );
        }
        canvas.drawCircle(
          position,
          outer ? dot * 1.15 : dot,
          Paint()..color = color,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_AtomPainter oldDelegate) =>
      oldDelegate.time != time ||
      oldDelegate.atom != atom ||
      oldDelegate.counts != counts ||
      oldDelegate.highlight != highlight ||
      oldDelegate.selectedShell != selectedShell ||
      oldDelegate.fontFamily != fontFamily;
}

class _ShellBandClipper extends CustomClipper<Path> {
  const _ShellBandClipper(this.shell, this.count);
  final int shell;
  final int count;
  @override
  Path getClip(Size size) {
    final center = size.center(Offset.zero);
    final step = _modelRadius(size) / count;
    final radius = step * (shell + 1);
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addOval(Rect.fromCircle(center: center, radius: radius + step * .43))
      ..addOval(
        Rect.fromCircle(
          center: center,
          radius: math.max(0, radius - step * .43),
        ),
      );
  }

  @override
  bool shouldReclip(_ShellBandClipper oldClipper) =>
      oldClipper.shell != shell || oldClipper.count != count;
}

// Session 3 UI helpers reused verbatim; earlier sessions remain unchanged.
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
