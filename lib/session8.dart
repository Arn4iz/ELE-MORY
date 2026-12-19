import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'audio_balance.dart';
import 'package:flutter/material.dart';

import 'student_profile.dart';

import 'element_tile.dart';

const _assets = 'assets/session8/';
const _cyan = Color(0xFF0DE5FF);
const _green = Color(0xFF43FF96);
const _purple = Color(0xFFDA83FF);
const _gold = Color(0xFFFFC53D);
const _red = Color(0xFFFF657C);

const session8Lessons = [
  (
    term: 'Atomic Structure',
    definition: 'The parts of an atom and how they are arranged.',
    example: 'A neutral carbon-12 atom contains 6 protons, 6 neutrons, and 6 electrons.',
    importance: "Understanding atomic structure explains how an element's particles relate to its identity and properties.",
  ),
  (
    term: 'Valence Electrons',
    definition: 'Electrons in the outermost occupied shell.',
    example:
        'A chlorine atom has seven electrons in its outermost occupied shell.',
    importance: 'Valence electrons help explain why elements form bonds and why elements in a group have related properties.',
  ),
  (
    term: 'Group',
    definition: 'A vertical column in the periodic table.',
    example:
        'Sodium and other Group 1 elements appear in the same vertical column.',
    importance: 'A group helps organize elements with similar properties and often similar valence-electron patterns.',
  ),
  (
    term: 'Period',
    definition: 'A horizontal row in the periodic table.',
    example:
        'Sodium appears in the third horizontal row of the periodic table.',
    importance: 'A period helps show the number of occupied electron energy levels in an atom.',
  ),
  (
    term: 'Element Family',
    definition: 'Elements with similar chemical properties.',
    example: 'Chlorine belongs to the halogen family in Group 17.',
    importance: 'Family classification helps organize elements with similar chemical properties and predict their behavior.',
  ),
  (
    term: 'Chemical Property',
    definition: 'How a substance behaves in a chemical reaction.',
    example: 'Iron reacts with oxygen and moisture, producing rust.',
    importance: 'Chemical properties help us understand how substances react and how they can be used safely.',
  ),
  (
    term: 'Reactivity',
    definition: 'How easily an element reacts.',
    example: 'Potassium reacts readily with water, showing that it is highly reactive.',
    importance: 'Understanding reactivity helps predict how elements behave and how to handle reactive substances safely.',
  ),
  (
    term: 'Periodic Table Arrangement',
    definition: 'How elements are organized by atomic number and properties.',
    example: 'The periodic table places elements in order of increasing atomic number, with repeating patterns in their properties.',
    importance: 'This arrangement makes it easier to locate elements, compare their properties, and predict patterns in their behavior.',
  ),
];

enum Session8Field {
  element('Element'),
  symbol('Symbol'),
  period('Period'),
  group('Group'),
  family('Family'),
  valence('Valence Electrons'),
  reactivity('Reactivity');

  const Session8Field(this.label);
  final String label;
}

class Session8Element {
  const Session8Element(
    this.name,
    this.symbol,
    this.number,
    this.shells,
    this.group,
    this.family,
    this.reactivity,
  );
  final String name, symbol, family, reactivity;
  final int number, group;
  final List<int> shells;
  int get period => shells.length;
  int get valence => shells.last;
  String get arrangement => shells.join('–');
  String value(Session8Field field) => switch (field) {
    Session8Field.element => name,
    Session8Field.symbol => symbol,
    Session8Field.period => 'Period $period',
    Session8Field.group => 'Group $group',
    Session8Field.family => family,
    Session8Field.valence => '$valence',
    Session8Field.reactivity => reactivity,
  };
  String explain(Session8Field field) => switch (field) {
    Session8Field.element || Session8Field.symbol =>
      '$number protons mean atomic number $number: $name ($symbol). The proton count identifies an element.',
    Session8Field.period =>
      '$arrangement occupies $period electron shells, placing $name in Period $period.',
    Session8Field.group =>
      '$name has $valence valence ${valence == 1 ? 'electron' : 'electrons'}. For this main-group element, that pattern corresponds to Group $group.',
    Session8Field.family =>
      'Group $group places $name in the $family family, whose members have related chemical properties.',
    Session8Field.valence =>
      'The outermost occupied shell in $arrangement contains $valence ${valence == 1 ? 'electron' : 'electrons'}.',
    Session8Field.reactivity =>
      '$name is a ${reactivity.toLowerCase()}. Its outer electrons help explain its chemical behavior; reaction conditions also matter.',
  };
  String get connection =>
      '$number protons → $name ($symbol). $arrangement → $period occupied shells → Period $period. $valence valence ${valence == 1 ? 'electron' : 'electrons'} → Group $group → $family. $reactivity.';
}

const session8Elements = [
  Session8Element(
    'Chlorine',
    'Cl',
    17,
    [2, 8, 7],
    17,
    'Halogens',
    'Relatively reactive nonmetal',
  ),
  Session8Element(
    'Sodium',
    'Na',
    11,
    [2, 8, 1],
    1,
    'Alkali Metals',
    'Highly reactive metal',
  ),
  Session8Element(
    'Magnesium',
    'Mg',
    12,
    [2, 8, 2],
    2,
    'Alkaline Earth Metals',
    'Reactive metal; slower with cold water',
  ),
  Session8Element(
    'Neon',
    'Ne',
    10,
    [2, 8],
    18,
    'Noble Gases',
    'Very unreactive gas',
  ),
  Session8Element(
    'Potassium',
    'K',
    19,
    [2, 8, 8, 1],
    1,
    'Alkali Metals',
    'Highly reactive metal',
  ),
];
const session8ExploreFields = [
  Session8Field.element,
  Session8Field.symbol,
  Session8Field.period,
  Session8Field.group,
  Session8Field.family,
  Session8Field.reactivity,
];
const session8BuildFields = [
  Session8Field.element,
  Session8Field.symbol,
  Session8Field.period,
  Session8Field.group,
  Session8Field.family,
  Session8Field.valence,
];

/// A local draft: validation never discards other fields, and retry retains
/// correct entries. Explore, Simulate, and Play each own independent drafts.
class Session8Build {
  Session8Build(this.element, List<Session8Field> fields)
    : fields = List.unmodifiable(fields);
  final Session8Element element;
  final List<Session8Field> fields;
  final _answers = <Session8Field, String>{};
  Map<Session8Field, String> get answers => Map.unmodifiable(_answers);
  bool checked = false;
  int currentField = 0;
  Map<String, dynamic> captureCheckpoint() => {
    'currentField': currentField,
    'checked': checked,
    'answers': {
      for (final entry in _answers.entries) entry.key.name: entry.value,
    },
  };

  void restoreCheckpoint(Map<String, dynamic> data) {
    currentField = data['currentField'];
    checked = data['checked'];
    _answers
      ..clear()
      ..addEntries(
        (data['answers'] as Map<String, dynamic>).entries.map(
          (e) =>
              MapEntry(Session8Field.values.byName(e.key), e.value as String),
        ),
      );
  }

  bool get complete => fields.every(_answers.containsKey);
  bool matches(Session8Field field) => _answers[field] == element.value(field);
  bool get correct => checked && fields.every(matches);
  void select(Session8Field field, String value) {
    if (!fields.contains(field)) {
      throw ArgumentError.value(field, 'field');
    }
    if (!checked) {
      _answers[field] = value;
    }
  }

  bool? check() {
    if (!complete || checked) {
      return null;
    }
    checked = true;
    return correct;
  }

  void retry() {
    if (!checked || correct) {
      return;
    }
    _answers.removeWhere((field, value) => !matches(field));
    checked = false;
    currentField = fields.indexWhere((field) => !_answers.containsKey(field));
  }

  void reset() {
    _answers.clear();
    checked = false;
    currentField = 0;
  }
}

List<String> session8Choices(
  Session8Element element,
  Session8Field field,
  math.Random random,
) {
  final correct = element.value(field);
  final pool = switch (field) {
    Session8Field.period => ['Period 1', 'Period 2', 'Period 3', 'Period 4'],
    Session8Field.group => ['Group 1', 'Group 2', 'Group 17', 'Group 18'],
    Session8Field.valence => ['1', '2', '7', '8'],
    _ =>
      session8Elements.map((element) => element.value(field)).toSet().toList(),
  }..remove(correct);
  pool.shuffle(random);
  return [correct, ...pool.take(3)]..shuffle(random);
}

enum _Activity { overview, learn, explore, simulate, play }

class Session8Screen extends StatefulWidget {
  const Session8Screen({super.key, this.soundPlayer, this.random});
  @visibleForTesting
  final Future<void> Function(String file)? soundPlayer;
  @visibleForTesting
  final math.Random? random;
  @override
  State<Session8Screen> createState() => _Session8ScreenState();
}

class _Session8ScreenState extends State<Session8Screen>
    with SessionTracking<Session8Screen> {
  @override
  Iterable<int> get startedActivities => [
    if (_activity != _Activity.overview) _activity.index - 1,
  ];

  @override
  Map<String, dynamic> captureCheckpoint() => {
    'activity': _activity.name,
    'lesson': _lesson,
    'discovery': _discovery,
    'simulation': _simulation,
    'question': _question,
    'results': _results,
    'read': _read.toList(),
    'discoveries': [for (final item in _discoveries) item.captureCheckpoint()],
    'simulations': [for (final item in _simulations) item.captureCheckpoint()],
    'gameOrder': [
      for (final build in _game) session8Elements.indexOf(build.element),
    ],
    'game': [for (final item in _game) item.captureCheckpoint()],
    'choices': [
      for (final build in [..._discoveries, ..._simulations, ..._game])
        {for (final field in build.fields) field.name: _options(build, field)},
    ],
  };

  @override
  void restoreCheckpoint(Map<String, dynamic> data) {
    _activity = _Activity.values.byName(data['activity']);
    _lesson = data['lesson'];
    _discovery = data['discovery'];
    _simulation = data['simulation'];
    _question = data['question'];
    _results = data['results'];
    _read
      ..clear()
      ..addAll(List<int>.from(data['read']));
    for (var i = 0; i < _discoveries.length; i++) {
      _discoveries[i].restoreCheckpoint(data['discoveries'][i]);
    }
    for (var i = 0; i < _simulations.length; i++) {
      _simulations[i].restoreCheckpoint(data['simulations'][i]);
    }
    _game = [
      for (final i in data['gameOrder'])
        Session8Build(session8Elements[i], session8BuildFields),
    ];
    for (var i = 0; i < _game.length; i++) {
      _game[i].restoreCheckpoint(data['game'][i]);
    }
    final builds = [..._discoveries, ..._simulations, ..._game];
    for (var i = 0; i < builds.length; i++) {
      _choices[builds[i]] = {
        for (final field in builds[i].fields)
          field: List<String>.from(data['choices'][i][field.name]),
      };
    }
  }

  @override
  int get sessionNumber => 8;

  @override
  List<double> get activityProgress => [
    _read.length / 8,
    _discoveries.any((build) => build.correct) ? 1 : 0,
    _simulations.any((build) => build.correct) ? 1 : 0,
    _results ? 1 : _question / 5,
  ];

  _Activity _activity = _Activity.overview;
  int _lesson = 0;
  final _read = <int>{};
  late final _random = widget.random ?? math.Random();
  final _discoveries = [
    for (final element in session8Elements)
      Session8Build(element, session8ExploreFields),
  ];
  final _simulations = [
    for (final element in session8Elements)
      Session8Build(element, session8BuildFields),
  ];
  late List<Session8Build> _game = _newGame();
  final _choices = <Session8Build, Map<Session8Field, List<String>>>{};
  int _discovery = 0, _simulation = 0, _question = 0;
  bool _results = false;
  ForegroundAudioPlayer? _audio;
  double _scale = 1;
  Session8Build get _exploring => _discoveries[_discovery];
  Session8Build get _building => _simulations[_simulation];
  Session8Build get _playing => _game[_question];
  int get _score => _game.where((build) => build.correct).length * 10;
  int get _completed => [
    _read.length == 8,
    _discoveries.any((build) => build.correct),
    _simulations.any((build) => build.correct),
    _results,
  ].where((done) => done).length;
  List<Session8Build> _newGame() => [
    for (final element in session8Elements)
      Session8Build(element, session8BuildFields),
  ]..shuffle(_random);
  List<String> _options(Session8Build build, Session8Field field) =>
      (_choices[build] ??= {})[field] ??= session8Choices(
        build.element,
        field,
        _random,
      );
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
      /* Visual feedback remains available offline. */
    }
  }

  void _mode(_Activity activity) => setState(() => _activity = activity);
  void _setLesson(int lesson) => setState(() => _lesson = lesson);
  void _discoverAnswer(String answer) {
    final build = _exploring;
    final field = build.fields[build.currentField];
    if (build.checked || build.matches(field)) {
      return;
    }
    setState(() => build.select(field, answer));
    _sound(build.matches(field));
  }

  void _discoveryNext() => setState(() {
    final build = _exploring;
    if (build.checked) {
      _discovery = (_discovery + 1) % _discoveries.length;
    } else if (build.matches(build.fields[build.currentField])) {
      if (build.currentField == build.fields.length - 1) {
        build.check();
      } else {
        build.currentField++;
      }
    }
  });
  void _selectDraft(Session8Build build, String answer) =>
      setState(() => build.select(build.fields[build.currentField], answer));
  void _checkDraft(Session8Build build) {
    final correct = build.check();
    if (correct == null) {
      return;
    }
    setState(() {});
    _sound(correct);
  }

  void _nextGame() => setState(() {
    if (_results) {
      for (final build in _game) {
        _choices.remove(build);
      }
      _game = _newGame();
      _question = 0;
      _results = false;
    } else if (_playing.checked) {
      if (_question == _game.length - 1) {
        _results = true;
      } else {
        _question++;
      }
    }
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
                  key: const ValueKey('session8-artboard'),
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
              _line('SESSION 8  /  THE PERIODIC TABLE', color: _cyan, size: 15),
              Expanded(
                child: _line(
                  'Connecting Atomic Structure, Groups, Periods, and Reactivity',
                  size: 32,
                  italic: true,
                ),
              ),
              _line(
                'Connect atomic structure, position, families, and behavior.',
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
                Expanded(child: _line('Session 8 progress', size: 14)),
                _line(
                  '$_completed / 4',
                  key: const ValueKey('session8-progress'),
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
              key: ValueKey('session8-${activity.name}-button'),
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
      _Activity.learn => Row(
        children: [
          Expanded(flex: 48, child: _connectionMap()),
          const SizedBox(width: 14),
          Expanded(flex: 52, child: _learn()),
        ],
      ),
      _Activity.explore => Row(
        children: [
          Expanded(flex: 48, child: _clues(_exploring, explore: true)),
          const SizedBox(width: 14),
          Expanded(flex: 52, child: _explore()),
        ],
      ),
      _Activity.simulate => Row(
        children: [
          Expanded(flex: 48, child: _clues(_building)),
          const SizedBox(width: 14),
          Expanded(flex: 52, child: _draft(_building)),
        ],
      ),
      _Activity.play => _play(),
    };
    return SizedBox.expand(
      key: ValueKey('session8-${_activity.name}-activity'),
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
                      'Explain how atomic structure and chemical properties, such as reactivity, determine the arrangement of elements into 7 periods and 18 groups.',
                      'Analyze the periodic table and use atomic structure and reactivity to explain the position and properties of elements.',
                      'Appreciate the periodic table as a useful tool for understanding and predicting the behavior of elements.',
                    ])
                      Expanded(child: _paragraph('• $objective', size: 18)),
                    SizedBox(
                      height: 33,
                      child: _button(
                        'Connect 8 scientific terms',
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
                    _title('Identify Element X', Icons.search, _green),
                    Expanded(
                      flex: 2,
                      child: Image.asset(
                        '${_assets}element_x_card.png',
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: _paragraph(
                        'Atomic number: 17\nArrangement: 2–8–7\nValence electrons: 7\nConnect the clues to reveal an identity.',
                        size: 20,
                      ),
                    ),
                    SizedBox(
                      height: 33,
                      child: _button(
                        'Explore the clues',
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
                      'Build an Identity',
                      Icons.science_outlined,
                      _purple,
                    ),
                    Expanded(
                      child: _paragraph(
                        'Protons → Element\nOccupied shells → Period\nValence electrons → Group\nFamily → Chemical properties',
                        size: 22,
                      ),
                    ),
                    Expanded(
                      child: _paragraph(
                        'Complete an information card from clues. Check every connection, then try another unknown element.',
                        size: 19,
                      ),
                    ),
                    _line(
                      '${_simulations.where((build) => build.correct).length} / 5 identities built',
                      size: 16,
                      color: _purple,
                    ),
                    const SizedBox(height: 9),
                    SizedBox(
                      height: 33,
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
                width: 120,
                child: Image.asset(
                  '${_assets}trophy.png',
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
                      'Periodic Table Master Challenge',
                      Icons.sports_esports_outlined,
                      _gold,
                    ),
                    Expanded(
                      child: _paragraph(
                        'Use clues to complete five element identities.\nEarn 10 points for each correct card.',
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
                    _line(
                      '${_game.where((build) => build.checked).length} / 5 checked',
                      size: 16,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 37,
                      child: _button(
                        _results ? 'View results' : 'Play the challenge',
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

  Widget _connectionMap() => _Panel(
    color: _cyan,
    child: Column(
      children: [
        _title('Connect the Concepts', Icons.hub_outlined, _cyan),
        const SizedBox(height: 6),
        _line('Tap a term to review its connection.', size: 17),
        const SizedBox(height: 7),
        Expanded(
          child: Column(
            children: [
              for (var node = 0; node < 6; node++) ...[
                if (node > 0)
                  const SizedBox(
                    height: 18,
                    child: Icon(Icons.arrow_downward, color: _cyan, size: 18),
                  ),
                Expanded(
                  child: node == 2
                      ? Row(
                          children: [
                            Expanded(
                              child: _button(
                                'Group · vertical column',
                                () => _setLesson(2),
                                key: const ValueKey('session8-map-2'),
                                selected: _lesson == 2,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _button(
                                'Period · horizontal row',
                                () => _setLesson(3),
                                key: const ValueKey('session8-map-3'),
                                selected: _lesson == 3,
                              ),
                            ),
                          ],
                        )
                      : _conceptNode([0, 1, 2, 4, 5, 6][node]),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 34,
          child: _button(
            'Periodic Table Arrangement',
            () => _setLesson(7),
            key: const ValueKey('session8-map-7'),
            selected: _lesson == 7,
          ),
        ),
        SizedBox(
          height: 47,
          child: _paragraph(
            'Increasing atomic number sets the order. Electron structure explains patterns in 7 periods and 18 groups.',
            size: 16,
            color: const Color(0xFFB7EFFF),
          ),
        ),
      ],
    ),
  );

  Widget _conceptNode(int lesson) => Semantics(
    label: session8Lessons[lesson].term,
    button: true,
    selected: _lesson == lesson,
    child: InkWell(
      key: ValueKey('session8-map-$lesson'),
      onTap: () => _setLesson(lesson),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: _cyan.withValues(alpha: _lesson == lesson ? .22 : .03),
          border: Border.all(
            color: _lesson == lesson ? _cyan : Colors.transparent,
            width: 2,
          ),
        ),
        child: Image.asset(
          '$_assets${switch (lesson) {
            0 => 'atomic_structure_button.png',
            1 => 'valence_electrons_button.png',
            4 => 'element_families_button.png',
            5 => 'chemical_properties_button.png',
            _ => 'reactivity_button.png',
          }}',
          fit: BoxFit.contain,
          excludeFromSemantics: true,
        ),
      ),
    ),
  );

  Widget _learn() {
    final lesson = session8Lessons[_lesson];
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
                  '${_lesson + 1} / 8 · ${lesson.term}',
                  key: const ValueKey('session8-lesson-title'),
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
              key: const ValueKey('session8-definition'),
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
                    key: const ValueKey('session8-lesson-previous'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _button(
                    _lesson == 7 ? 'Finish learning' : 'Read & continue',
                    () {
                      setState(() => _read.add(_lesson));
                      if (_lesson == 7) {
                        _mode(_Activity.explore);
                      } else {
                        _setLesson(_lesson + 1);
                      }
                    },
                    key: const ValueKey('session8-lesson-next'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _clues(
    Session8Build build, {
    bool explore = false,
    bool game = false,
  }) {
    final element = build.element;
    final revealed = build.checked;
    final color = game
        ? _gold
        : explore
        ? _green
        : _cyan;
    return _Panel(
      color: color,
      child: Column(
        children: [
          _title(
            revealed
                ? '${element.name} (${element.symbol})'
                : 'Unknown Element · X',
            Icons.search,
            color,
          ),
          SizedBox(
            height: 105,
            child: Row(
              children: [
                SizedBox(
                  width: 70,
                  height: 70,
                  child: revealed
                      ? ElementTile(
                          number: element.number,
                          symbol: element.symbol,
                          category: element.family,
                        )
                      : Image.asset(
                          '${_assets}element_x_card.png',
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _paragraph(
                    explore
                        ? 'Atomic number: ${element.number}\nElectron arrangement: ${element.arrangement}\nValence electrons: ${element.valence}'
                        : '${element.number} protons\n${element.valence} valence electrons\nGroup ${element.group} · Period ${element.period}',
                    key: const ValueKey('session8-clues'),
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 3,
            child: _ShellModel(
              key: ValueKey('session8-shell-model-${element.number}'),
              element: element,
            ),
          ),
          _line(
            'Gold: outer electrons · Cyan: inner electrons',
            size: 14,
            color: _gold,
          ),
          SizedBox(
            height: 19,
            child: _line(
              'Simplified shell model · tap to replay',
              size: 12,
              color: const Color(0xFFBDD5EA),
            ),
          ),
          Expanded(
            flex: 2,
            child: _paragraph(
              revealed
                  ? element.connection
                  : explore
                  ? 'Use the proton count to identify the element. Count occupied shells for its period and outer electrons for its main-group pattern.'
                  : 'Use all four clues to build an information card. Select a field, choose its value, then check the complete identity.',
              key: const ValueKey('session8-connections'),
              size: 19,
              color: const Color(0xFFB7EFFF),
            ),
          ),
        ],
      ),
    );
  }

  Widget _explore() {
    final build = _exploring;
    final field = build.fields[build.currentField];
    final answer = build.answers[field];
    final correct = build.matches(field);
    return _Panel(
      color: _green,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title('Identify the Unknown Element', Icons.search, _green),
          const SizedBox(height: 7),
          _line(
            'Unknown ${_discovery + 1} / 5 · ${build.checked ? 'Identified!' : 'Field ${build.currentField + 1} / 6'}',
            key: const ValueKey('session8-explore-progress'),
            size: 20,
            color: _green,
          ),
          if (build.checked)
            Expanded(child: _identity(build.element))
          else ...[
            SizedBox(
              height: 65,
              child: _paragraph(
                'Identify the ${field.label.toLowerCase()}.',
                key: const ValueKey('session8-explore-prompt'),
                size: 27,
              ),
            ),
            Expanded(
              flex: 3,
              child: _answerGrid(
                _options(build, field),
                (value) => _discoverAnswer(value),
                prefix: 'session8-explore-choice',
                selected: answer,
                correct: answer == null ? null : build.element.value(field),
                locked: correct,
                color: _green,
              ),
            ),
            Expanded(
              flex: 2,
              child: Semantics(
                liveRegion: true,
                child: _paragraph(
                  answer == null
                      ? 'Choose an answer using the clues. Correct fields stay completed.'
                      : '${correct ? 'Correct!' : 'Try again.'} ${build.element.explain(field)}',
                  key: const ValueKey('session8-explore-feedback'),
                  size: 20,
                  color: answer == null
                      ? Colors.white
                      : correct
                      ? _green
                      : _red,
                ),
              ),
            ),
          ],
          SizedBox(
            height: 37,
            child: Row(
              children: [
                Expanded(
                  child: _button(
                    'Previous',
                    build.checked
                        ? () => setState(
                            () => _discovery =
                                (_discovery + _discoveries.length - 1) %
                                _discoveries.length,
                          )
                        : build.currentField == 0
                        ? null
                        : () => setState(() => build.currentField--),
                    key: const ValueKey('session8-explore-previous'),
                    color: _green,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _button(
                    build.checked
                        ? 'Next Unknown'
                        : build.currentField == 5
                        ? 'Reveal identity'
                        : 'Next field',
                    correct || build.checked ? _discoveryNext : null,
                    key: const ValueKey('session8-explore-next'),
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

  Widget _identity(Session8Element element) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        flex: 2,
        child: _paragraph(
          '${element.name} (${element.symbol})\nAtomic Number: ${element.number}',
          key: const ValueKey('session8-completed-identity'),
          size: 27,
          color: _green,
        ),
      ),
      for (final line in [
        'Period: ${element.period} · Group: ${element.group}',
        'Family: ${element.family}',
        'Valence Electrons: ${element.valence}',
        'Electron arrangement: ${element.arrangement}',
        'Reactivity: ${element.reactivity}',
      ])
        Expanded(child: _paragraph(line, size: 21)),
    ],
  );

  Widget _draft(Session8Build build, {bool game = false}) {
    final color = game ? _gold : _purple;
    final field = build.fields[build.currentField];
    return _Panel(
      color: color,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title(
            game ? 'Complete the Identity Card' : 'Build an Element Identity',
            Icons.badge_outlined,
            color,
          ),
          const SizedBox(height: 6),
          _line(
            'Atomic Number: ${build.element.number} · ${build.answers.length} / 6 fields filled',
            key: const ValueKey('session8-draft-progress'),
            size: 19,
            color: color,
          ),
          const SizedBox(height: 7),
          Expanded(
            flex: 3,
            child: Column(
              children: [
                for (var index = 0; index < build.fields.length; index++) ...[
                  if (index > 0) const SizedBox(height: 3),
                  Expanded(child: _draftField(build, index, color)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 6),
          if (build.checked && build.correct)
            Expanded(
              flex: 3,
              child: _paragraph(
                'Identity complete!\n${build.element.name} (${build.element.symbol})\n${build.element.reactivity}\n${game ? '+10 points' : 'Try the next element when ready.'}',
                key: const ValueKey('session8-card-result'),
                size: 25,
                color: _green,
              ),
            )
          else ...[
            _line(
              build.checked
                  ? 'Correct ${field.label.toLowerCase()}: ${build.element.value(field)}'
                  : 'Choose ${field.label.toLowerCase()}',
              key: const ValueKey('session8-draft-prompt'),
              size: 19,
              color: color,
            ),
            const SizedBox(height: 5),
            Expanded(
              flex: 3,
              child: _answerGrid(
                _options(build, field),
                (value) => _selectDraft(build, value),
                prefix: 'session8-draft-choice',
                selected: build.answers[field],
                correct: build.checked ? build.element.value(field) : null,
                locked: build.checked,
                color: color,
              ),
            ),
          ],
          SizedBox(
            height: 59,
            child: Semantics(
              liveRegion: true,
              child: _paragraph(
                !build.checked
                    ? 'Select any field to edit it. Check the card after all six fields are filled.'
                    : build.correct
                    ? build.element.explain(Session8Field.valence)
                    : 'Some fields need another look. Green shows correct entries; red shows your incorrect entries. ${game ? 'Review the correct values, then continue.' : 'Retry keeps your correct entries.'}',
                key: const ValueKey('session8-draft-feedback'),
                size: 17,
                color: !build.checked
                    ? Colors.white
                    : build.correct
                    ? _green
                    : _red,
              ),
            ),
          ),
          SizedBox(
            height: 35,
            child: game
                ? Row(
                    children: [
                      Expanded(
                        child: _button(
                          'Check Card',
                          build.complete && !build.checked
                              ? () => _checkDraft(build)
                              : null,
                          key: const ValueKey('session8-check-card'),
                          color: _green,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _button(
                          _question == 4 ? 'See Results' : 'Next Element',
                          build.checked ? _nextGame : null,
                          key: const ValueKey('session8-next-question'),
                          color: _gold,
                        ),
                      ),
                    ],
                  )
                : Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: _button(
                          'Check Card',
                          build.complete && !build.checked
                              ? () => _checkDraft(build)
                              : null,
                          key: const ValueKey('session8-check-card'),
                          color: _green,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: _button(
                          'Retry',
                          build.checked && !build.correct
                              ? () => setState(build.retry)
                              : null,
                          key: const ValueKey('session8-retry-card'),
                          color: _purple,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        child: _button(
                          'Reset',
                          () => setState(build.reset),
                          key: const ValueKey('session8-reset-card'),
                          color: _purple,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        flex: 2,
                        child: _button(
                          'Next Element',
                          build.correct
                              ? () => setState(
                                  () => _simulation =
                                      (_simulation + 1) % _simulations.length,
                                )
                              : null,
                          key: const ValueKey('session8-next-element'),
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

  Widget _draftField(Session8Build build, int index, Color color) {
    final field = build.fields[index];
    final answer = build.answers[field];
    final fieldColor = !build.checked
        ? color
        : build.matches(field)
        ? _green
        : _red;
    return InkWell(
      key: ValueKey('session8-field-${field.name}'),
      onTap: () => setState(() => build.currentField = index),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: fieldColor.withValues(
            alpha: build.currentField == index ? .24 : .06,
          ),
          border: Border.all(
            color: fieldColor,
            width: build.currentField == index ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(flex: 2, child: _line(field.label, size: 16)),
            const SizedBox(width: 8),
            Expanded(
              flex: 3,
              child: _line(
                build.checked && !build.matches(field)
                    ? '${answer ?? '?'} → ${build.element.value(field)}'
                    : answer ?? 'Tap to choose',
                key: ValueKey('session8-value-${field.name}'),
                size: 17,
                color: answer == null ? const Color(0xFFBDD5EA) : fieldColor,
              ),
            ),
            if (build.checked)
              Icon(
                build.matches(field) ? Icons.check_circle : Icons.cancel,
                color: fieldColor,
                size: 17,
              ),
          ],
        ),
      ),
    );
  }

  Widget _answerGrid(
    List<String> options,
    ValueChanged<String> onSelect, {
    required String prefix,
    required String? selected,
    required String? correct,
    required bool locked,
    required Color color,
  }) => Column(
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
                    options[row * 2 + col],
                    locked ? null : () => onSelect(options[row * 2 + col]),
                    key: ValueKey('$prefix-${options[row * 2 + col]}'),
                    wrap: true,
                    color: correct != null && options[row * 2 + col] == correct
                        ? _green
                        : correct != null && options[row * 2 + col] == selected
                        ? _red
                        : color,
                    selected:
                        options[row * 2 + col] == selected ||
                        correct != null && options[row * 2 + col] == correct,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ],
  );

  Widget _play() => Column(
    children: [
      SizedBox(
        height: 38,
        child: Row(
          children: [
            Expanded(
              child: _line(
                _results
                    ? 'Periodic Table Master Challenge · Complete!'
                    : 'Master Challenge · Element ${_question + 1} / 5',
                key: const ValueKey('session8-question-progress'),
                size: 24,
                color: _gold,
                italic: true,
              ),
            ),
            _line(
              'Score: $_score / 50',
              key: const ValueKey('session8-score'),
              size: 24,
              color: _gold,
            ),
          ],
        ),
      ),
      const SizedBox(height: 6),
      Expanded(
        child: _results
            ? _Panel(
                color: _gold,
                child: Row(
                  children: [
                    Expanded(
                      child: Image.asset(
                        '$_assets${_score == 50 ? 'master_badge.png' : 'trophy.png'}',
                        fit: BoxFit.contain,
                        excludeFromSemantics: true,
                      ),
                    ),
                    const SizedBox(width: 25),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _paragraph(
                              'Final score: $_score / 50\n${_score ~/ 10} of 5 identities correct\n${_score == 50 ? 'You connected the patterns!' : 'Review the connections and try again.'}',
                              key: const ValueKey('session8-results'),
                              size: 30,
                              color: _gold,
                            ),
                          ),
                          SizedBox(
                            height: 42,
                            child: _button(
                              'Play Again',
                              _nextGame,
                              key: const ValueKey('session8-play-again'),
                              color: _gold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            : Row(
                children: [
                  Expanded(flex: 48, child: _clues(_playing, game: true)),
                  const SizedBox(width: 14),
                  Expanded(flex: 52, child: _draft(_playing, game: true)),
                ],
              ),
      ),
    ],
  );
}

/// A neutral-atom shell illustration, with outer electrons in gold. This is a
/// simplified energy-level model rather than a picture of fixed electron paths.
class _ShellModel extends StatefulWidget {
  const _ShellModel({super.key, required this.element});
  final Session8Element element;
  @override
  State<_ShellModel> createState() => _ShellModelState();
}

class _ShellModelState extends State<_ShellModel>
    with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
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
  Widget build(BuildContext context) => Semantics(
    label:
        '${widget.element.number} protons, ${widget.element.arrangement}, ${widget.element.valence} outer electrons',
    button: true,
    child: GestureDetector(
      onTap: () => _animation.forward(from: 0),
      behavior: HitTestBehavior.opaque,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) => CustomPaint(
          painter: _ShellPainter(
            widget.element,
            MediaQuery.disableAnimationsOf(context) ? 1 : _animation.value,
            DefaultTextStyle.of(context).style.copyWith(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          size: Size.infinite,
        ),
      ),
    ),
  );
}

class _ShellPainter extends CustomPainter {
  _ShellPainter(this.element, this.time, this.labelStyle);
  final Session8Element element;
  final double time;
  final TextStyle labelStyle;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.max(0.0, size.shortestSide / 2 - 12);
    final paint = Paint();
    for (var shell = 0; shell < element.shells.length; shell++) {
      final outer = shell == element.shells.length - 1;
      final color = outer ? _gold : _cyan;
      final r = radius * (shell + 1) / element.shells.length;
      canvas.drawCircle(
        center,
        r,
        paint
          ..color = color.withValues(alpha: outer ? .8 : .4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = outer ? 2 : 1,
      );
      for (var electron = 0; electron < element.shells[shell]; electron++) {
        final angle =
            electron * 2 * math.pi / element.shells[shell] +
            time * 2 * math.pi * (shell.isEven ? 1 : -1);
        final point = center + Offset(math.cos(angle), math.sin(angle)) * r;
        if (outer) {
          canvas.drawCircle(
            point,
            7,
            paint
              ..style = PaintingStyle.fill
              ..color = color.withValues(alpha: .17),
          );
        }
        canvas.drawCircle(
          point,
          outer ? 3.5 : 2.6,
          paint
            ..style = PaintingStyle.fill
            ..color = color,
        );
      }
    }
    canvas.drawCircle(
      center,
      math.min(18, radius * .21),
      paint
        ..style = PaintingStyle.fill
        ..color = _purple.withValues(alpha: .7),
    );
    final label = TextPainter(
      text: TextSpan(text: '${element.number}p', style: labelStyle),
      textDirection: TextDirection.ltr,
    )..layout();
    label.paint(canvas, center - Offset(label.width / 2, label.height / 2));
  }

  @override
  bool shouldRepaint(_ShellPainter oldDelegate) =>
      oldDelegate.element != element ||
      oldDelegate.time != time ||
      oldDelegate.labelStyle != labelStyle;
}

// Session 3 visual helpers, matching the existing session layout.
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
  const _Panel({required this.child, required this.color});
  final Widget child;
  final Color color;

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
