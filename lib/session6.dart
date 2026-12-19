import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'audio_balance.dart';
import 'package:flutter/material.dart';

import 'student_profile.dart';

import 'element_tile.dart';

const _assets = 'assets/session6/';
const _cyan = Color(0xFF0DE5FF);
const _green = Color(0xFF43FF96);
const _purple = Color(0xFFDA83FF);
const _gold = Color(0xFFFFC53D);
const _red = Color(0xFFFF657C);

class Session6Topic {
  const Session6Topic(
    this.name,
    this.location,
    this.definition,
    this.example,
    this.importance,
    this.properties,
  );
  final String name;
  final String location;
  final String definition;
  final String example;
  final String importance;
  final String properties;
}

/// The first nine topics are families. The last three are broader categories,
/// which overlap families rather than replacing them.
/// Background: https://openstax.org/books/chemistry-2e/pages/18-summary
const session6Topics = [
  Session6Topic(
    'Alkali Metals',
    'Group 1 · left edge',
    'Reactive metals in Group 1, except Hydrogen.',
    'Lithium is used in rechargeable batteries, while sodium compounds are used in many everyday products.',
    'Recognizing alkali metals helps explain their shared high reactivity and the need for careful handling.',
    'Soft, highly reactive metals. They often form +1 ions; reactivity generally increases down the group. Hydrogen is excluded.',
  ),
  Session6Topic(
    'Alkaline Earth Metals',
    'Group 2 · left side',
    'Reactive metals in Group 2.',
    'Magnesium is used in lightweight alloys, and calcium compounds are used in cement.',
    'This family classification helps explain the properties and practical uses of Group 2 metals.',
    'Reactive metals that commonly form +2 ions. Their reactions differ: magnesium and calcium do not react with water equally readily.',
  ),
  Session6Topic(
    'Transition Metals',
    'Mainly Groups 3–12 · central metal block',
    'Metals found mainly in Groups 3–12.',
    'Iron is used in construction, and copper is used in electrical wiring.',
    'Transition metals are important in construction, tools, transport, and electrical applications because of their useful properties.',
    'Usually useful conductors and alloy materials. Many form ions with different charges. This activity uses familiar examples such as iron and copper.',
  ),
  Session6Topic(
    'Halogens',
    'Group 17 · near the right edge',
    'Reactive nonmetals in Group 17.',
    'Chlorine is used to disinfect swimming-pool water when properly controlled.',
    'Knowing halogens helps explain their reactivity and their uses in disinfectants and other compounds.',
    'Reactive nonmetals that form halide compounds. F₂, Cl₂, Br₂, and I₂ are diatomic; their physical states and reactivity differ.',
  ),
  Session6Topic(
    'Noble Gases',
    'Group 18 · right edge',
    'Elements in Group 18 that usually do not react easily.',
    'Neon is used in some illuminated signs, while helium is used in balloons.',
    'Their low reactivity makes noble gases useful in applications where stable gases are needed.',
    'Usually very unreactive gases. Some heavier noble gases, such as xenon, can form compounds under suitable conditions.',
  ),
  Session6Topic(
    'Boron Family',
    'Group 13 · right-hand block',
    'Elements in Group 13.',
    'Aluminium, a Group 13 element, is used to make cans and aircraft parts.',
    'Knowing this family helps students compare Group 13 elements and understand their different uses.',
    'Group 13 includes boron, a metalloid, and metals such as aluminium. Members share group patterns but can have quite different properties.',
  ),
  Session6Topic(
    'Carbon Family',
    'Group 14 · right-hand block',
    'Elements in Group 14.',
    'Carbon is found in living things, while silicon is widely used in electronic devices.',
    'The family helps explain elements important in life, materials, and modern technology.',
    'Includes carbon (a nonmetal), silicon (a metalloid), and tin (a metal). A family is not the same as a broad property category.',
  ),
  Session6Topic(
    'Nitrogen Family',
    'Group 15 · right-hand block',
    'Elements in Group 15.',
    'Nitrogen is a major part of the air, and phosphorus is used in fertilizers.',
    'Understanding this family helps explain elements important in biological processes and agriculture.',
    'The examples include nonmetals and metalloids. Nitrogen and phosphorus have related group patterns but different reactivity.',
  ),
  Session6Topic(
    'Oxygen Family',
    'Group 16 · right-hand block',
    'Elements in Group 16.',
    'Oxygen is needed for respiration, while sulfur is used to make some industrial products.',
    'This family groups elements with related properties and helps explain their roles in nature and industry.',
    'Includes oxygen, sulfur, selenium, and tellurium. Their group patterns are related, but their properties and broad categories can differ.',
  ),
  Session6Topic(
    'Metals',
    'A broad category · across several families',
    'Elements that usually conduct heat and electricity well.',
    'Copper carries electric current through many household wires.',
    'Their ability to conduct heat and electricity makes metals useful in buildings, tools, and electrical systems.',
    'Usually good conductors, often useful in alloys. Metals occur in several different element families.',
  ),
  Session6Topic(
    'Nonmetals',
    'A broad category · mainly right side, plus hydrogen',
    'Elements that usually do not conduct heat and electricity well.',
    'Oxygen supports respiration, and sulfur is used in the production of some materials.',
    'Understanding nonmetals helps explain their roles in living systems and in many chemical compounds.',
    'Usually poor conductors. Graphite, a form of carbon, is an important exception. Hydrogen is a nonmetal in Group 1, not an alkali metal.',
  ),
  Session6Topic(
    'Metalloids',
    'A broad category · near the metal–nonmetal boundary',
    'Elements with properties of both metals and nonmetals.',
    'Silicon is used in computer chips and other electronic components.',
    'Their mixed properties make metalloids useful in electronics and other specialized materials.',
    'Show a mixture of metallic and nonmetallic behavior. Silicon and germanium are examples used in semiconductor materials.',
  ),
];

enum Session6Category { metal, nonmetal, metalloid }

const _categoryNames = ['Metal', 'Nonmetal', 'Metalloid'];

class Session6Element {
  const Session6Element(
    this.symbol,
    this.name,
    this.number,
    this.period,
    this.group,
    this.family,
    this.category,
    this.property,
  );
  final String symbol;
  final String name;
  final int number;
  final int period;
  final int group;
  final int? family;
  final Session6Category category;
  final String property;
  String get categoryName => _categoryNames[category.index];
  String get familyName => family == null
      ? 'Hydrogen: not an alkali metal'
      : session6Topics[family!].name;
}

// Curated, familiar examples keep family sorting unambiguous. Group 12 metals
// are not used as transition-metal answers: the strict definition depends on
// incomplete d subshells. https://goldbook.iupac.org/terms/view/T06456
const session6Elements = [
  Session6Element(
    'H',
    'Hydrogen',
    1,
    1,
    1,
    null,
    Session6Category.nonmetal,
    'A flammable nonmetal gas; not an alkali metal.',
  ),
  Session6Element(
    'Li',
    'Lithium',
    3,
    2,
    1,
    0,
    Session6Category.metal,
    'Soft metal; reacts with water less vigorously than sodium.',
  ),
  Session6Element(
    'Na',
    'Sodium',
    11,
    3,
    1,
    0,
    Session6Category.metal,
    'Soft, reactive metal; reacts readily with water.',
  ),
  Session6Element(
    'K',
    'Potassium',
    19,
    4,
    1,
    0,
    Session6Category.metal,
    'Soft metal; reacts with water more vigorously than sodium.',
  ),
  Session6Element(
    'Rb',
    'Rubidium',
    37,
    5,
    1,
    0,
    Session6Category.metal,
    'Very reactive metal that reacts rapidly with water.',
  ),
  Session6Element(
    'Cs',
    'Cesium',
    55,
    6,
    1,
    0,
    Session6Category.metal,
    'Very reactive metal; commonly forms +1 ions.',
  ),
  Session6Element(
    'Be',
    'Beryllium',
    4,
    2,
    2,
    1,
    Session6Category.metal,
    'A protective oxide film reduces its reactivity.',
  ),
  Session6Element(
    'Mg',
    'Magnesium',
    12,
    3,
    2,
    1,
    Session6Category.metal,
    'Burns in air with a bright white light.',
  ),
  Session6Element(
    'Ca',
    'Calcium',
    20,
    4,
    2,
    1,
    Session6Category.metal,
    'Reacts with cold water and releases hydrogen.',
  ),
  Session6Element(
    'Sr',
    'Strontium',
    38,
    5,
    2,
    1,
    Session6Category.metal,
    'Reacts readily with water and oxygen.',
  ),
  Session6Element(
    'Ba',
    'Barium',
    56,
    6,
    2,
    1,
    Session6Category.metal,
    'Reactive metal that commonly forms +2 ions.',
  ),
  Session6Element(
    'Ti',
    'Titanium',
    22,
    4,
    4,
    2,
    Session6Category.metal,
    'A protective oxide film gives good corrosion resistance.',
  ),
  Session6Element(
    'Fe',
    'Iron',
    26,
    4,
    8,
    2,
    Session6Category.metal,
    'Reacts with oxygen and moisture, producing rust.',
  ),
  Session6Element(
    'Cu',
    'Copper',
    29,
    4,
    11,
    2,
    Session6Category.metal,
    'Good electrical conductor; slowly forms a patina in air.',
  ),
  Session6Element(
    'Ni',
    'Nickel',
    28,
    4,
    10,
    2,
    Session6Category.metal,
    'Corrosion-resistant metal used in alloys.',
  ),
  Session6Element(
    'Ag',
    'Silver',
    47,
    5,
    11,
    2,
    Session6Category.metal,
    'Good conductor; tarnishes in sulfur-containing air.',
  ),
  Session6Element(
    'F',
    'Fluorine',
    9,
    2,
    17,
    3,
    Session6Category.nonmetal,
    'Extremely reactive gas; forms fluoride compounds.',
  ),
  Session6Element(
    'Cl',
    'Chlorine',
    17,
    3,
    17,
    3,
    Session6Category.nonmetal,
    'Reactive gas used in properly controlled disinfection.',
  ),
  Session6Element(
    'Br',
    'Bromine',
    35,
    4,
    17,
    3,
    Session6Category.nonmetal,
    'Reactive liquid at room temperature; forms bromides.',
  ),
  Session6Element(
    'I',
    'Iodine',
    53,
    5,
    17,
    3,
    Session6Category.nonmetal,
    'Solid halogen; less reactive than chlorine.',
  ),
  Session6Element(
    'He',
    'Helium',
    2,
    1,
    18,
    4,
    Session6Category.nonmetal,
    'Very unreactive, light gas used in balloons.',
  ),
  Session6Element(
    'Ne',
    'Neon',
    10,
    2,
    18,
    4,
    Session6Category.nonmetal,
    'Very unreactive gas used in some illuminated signs.',
  ),
  Session6Element(
    'Ar',
    'Argon',
    18,
    3,
    18,
    4,
    Session6Category.nonmetal,
    'Usually unreactive; used in protective atmospheres.',
  ),
  Session6Element(
    'Kr',
    'Krypton',
    36,
    4,
    18,
    4,
    Session6Category.nonmetal,
    'Usually unreactive; compounds form in special conditions.',
  ),
  Session6Element(
    'Xe',
    'Xenon',
    54,
    5,
    18,
    4,
    Session6Category.nonmetal,
    'Usually unreactive, but can form some compounds.',
  ),
  Session6Element(
    'B',
    'Boron',
    5,
    2,
    13,
    5,
    Session6Category.metalloid,
    'Metalloid that forms compounds with nonmetals.',
  ),
  Session6Element(
    'Al',
    'Aluminium',
    13,
    3,
    13,
    5,
    Session6Category.metal,
    'Metal that forms a protective oxide film.',
  ),
  Session6Element(
    'Ga',
    'Gallium',
    31,
    4,
    13,
    5,
    Session6Category.metal,
    'Metal with a low melting point.',
  ),
  Session6Element(
    'In',
    'Indium',
    49,
    5,
    13,
    5,
    Session6Category.metal,
    'Soft metal used in electronic components.',
  ),
  Session6Element(
    'C',
    'Carbon',
    6,
    2,
    14,
    6,
    Session6Category.nonmetal,
    'Nonmetal; graphite is an electrical conductor.',
  ),
  Session6Element(
    'Si',
    'Silicon',
    14,
    3,
    14,
    6,
    Session6Category.metalloid,
    'Semiconductor used in computer chips.',
  ),
  Session6Element(
    'Ge',
    'Germanium',
    32,
    4,
    14,
    6,
    Session6Category.metalloid,
    'Metalloid used in semiconductor devices.',
  ),
  Session6Element(
    'Sn',
    'Tin',
    50,
    5,
    14,
    6,
    Session6Category.metal,
    'Metal that forms compounds with different oxidation states.',
  ),
  Session6Element(
    'N',
    'Nitrogen',
    7,
    2,
    15,
    7,
    Session6Category.nonmetal,
    'Relatively unreactive gas that makes up much of the air.',
  ),
  Session6Element(
    'P',
    'Phosphorus',
    15,
    3,
    15,
    7,
    Session6Category.nonmetal,
    'Reactive nonmetal; phosphate compounds are used in fertilizers.',
  ),
  Session6Element(
    'As',
    'Arsenic',
    33,
    4,
    15,
    7,
    Session6Category.metalloid,
    'Metalloid with metallic and nonmetallic properties.',
  ),
  Session6Element(
    'Sb',
    'Antimony',
    51,
    5,
    15,
    7,
    Session6Category.metalloid,
    'Metalloid used in hardening alloys.',
  ),
  Session6Element(
    'O',
    'Oxygen',
    8,
    2,
    16,
    8,
    Session6Category.nonmetal,
    'Supports combustion but does not itself burn.',
  ),
  Session6Element(
    'S',
    'Sulfur',
    16,
    3,
    16,
    8,
    Session6Category.nonmetal,
    'Combines with metals to form sulfides.',
  ),
  Session6Element(
    'Se',
    'Selenium',
    34,
    4,
    16,
    8,
    Session6Category.nonmetal,
    'Nonmetal that forms selenide compounds.',
  ),
  Session6Element(
    'Te',
    'Tellurium',
    52,
    5,
    16,
    8,
    Session6Category.metalloid,
    'Metalloid that forms telluride compounds.',
  ),
];

List<Session6Element> session6Members(int topic) {
  RangeError.checkValidIndex(topic, session6Topics, 'topic');
  return session6Elements
      .where(
        (element) => topic < 9
            ? element.family == topic
            : element.category.index == topic - 9,
      )
      .toList();
}

const session6Questions = [
  (
    prompt: 'Which family is found in Group 17?',
    clue: 'Reactive nonmetals that form salts with metals.',
    correct: 3,
    element: null,
  ),
  (
    prompt: 'Which family is found in Group 18?',
    clue: 'Helium and neon belong to this usually unreactive family.',
    correct: 4,
    element: null,
  ),
  (
    prompt: 'Which family contains Sodium?',
    clue: 'Na is a soft, reactive metal in Period 3, Group 1.',
    correct: 0,
    element: 11,
  ),
  (
    prompt: 'Which family contains Magnesium?',
    clue: 'Mg is a reactive metal in Period 3, Group 2.',
    correct: 1,
    element: 12,
  ),
  (
    prompt: 'Which family is generally very unreactive?',
    clue: 'These stable gases are useful in signs and balloons.',
    correct: 4,
    element: null,
  ),
];

enum _Activity { overview, learn, explore, simulate, play }

class Session6Screen extends StatefulWidget {
  const Session6Screen({super.key, this.soundPlayer, this.random});
  @visibleForTesting
  final Future<void> Function(String file)? soundPlayer;
  @visibleForTesting
  final math.Random? random;
  @override
  State<Session6Screen> createState() => _Session6ScreenState();
}

class _Session6ScreenState extends State<Session6Screen>
    with SessionTracking<Session6Screen> {
  @override
  Iterable<int> get startedActivities => [
    if (_activity != _Activity.overview) _activity.index - 1,
  ];

  @override
  Map<String, dynamic> captureCheckpoint() => {
    'activity': _activity.name,
    'lesson': _lesson,
    'topic': _topic,
    'memberPage': _memberPage,
    'slot': _slot,
    'compared': _compared,
    'selectedCard': _selectedCard,
    'sortedOnce': _sortedOnce,
    'sortFeedback': _sortFeedback,
    'sortCorrect': _sortCorrect,
    'question': _question,
    'results': _results,
    'badgeEarned': _badgeEarned,
    'read': _read.toList(),
    'placed': _placed.toList(),
    'sortCards': _sortCards,
    'answers': _answers,
    'answerOrders': _answerOrders,
    'pair': [for (final element in _pair) element.number],
  };

  @override
  void restoreCheckpoint(Map<String, dynamic> data) {
    _activity = _Activity.values.byName(data['activity']);
    _lesson = data['lesson'];
    _topic = data['topic'];
    _memberPage = data['memberPage'];
    _slot = data['slot'];
    _compared = data['compared'];
    _selectedCard = data['selectedCard'];
    _sortedOnce = data['sortedOnce'];
    _sortFeedback = data['sortFeedback'];
    _sortCorrect = data['sortCorrect'];
    _question = data['question'];
    _results = data['results'];
    _badgeEarned = data['badgeEarned'];
    _read
      ..clear()
      ..addAll(List<int>.from(data['read']));
    _placed
      ..clear()
      ..addAll(List<int>.from(data['placed']));
    _sortCards
      ..clear()
      ..addAll(List<int>.from(data['sortCards']));
    _answers
      ..clear()
      ..addAll(List<int>.from(data['answers']));
    _answerOrders = [
      for (final row in data['answerOrders']) List<int>.from(row),
    ];
    _pair = [for (final number in data['pair']) _element(number)];
  }

  @override
  int get sessionNumber => 6;

  @override
  List<double> get activityProgress => [
    _read.length / 12,
    _compared ? 1 : 0,
    _sortedOnce ? 1 : _placed.length / _sortCards.length,
    _badgeEarned ? 1 : _question / 5,
  ];

  _Activity _activity = _Activity.overview;
  int _lesson = 0;
  final _read = <int>{};
  int _topic = 3;
  int _memberPage = 0;
  List<Session6Element> _pair = [session6Elements[16], session6Elements[17]];
  int _slot = 0;
  bool _compared = false;
  late final math.Random _random = widget.random ?? math.Random();
  List<int> _sortCards = [11, 17, 12, 10, 19];
  final _placed = <int>{};
  int? _selectedCard = 11;
  bool _sortedOnce = false;
  String _sortFeedback =
      'Use each card’s group and property clues to choose a family.';
  bool? _sortCorrect;
  late List<List<int>> _answerOrders = _shuffleAnswers();
  int _question = 0;
  final _answers = <int>[];
  bool _results = false;
  bool _badgeEarned = false;
  ForegroundAudioPlayer? _audio;
  double _scale = 1;
  bool get _answered => _answers.length > _question;
  int get _score =>
      _answers
          .asMap()
          .entries
          .where((entry) => entry.value == session6Questions[entry.key].correct)
          .length *
      10;
  int get _completed => [
    _read.length == 12,
    _compared,
    _sortedOnce,
    _badgeEarned,
  ].where((done) => done).length;
  Session6Element _element(int number) =>
      session6Elements.firstWhere((element) => element.number == number);
  List<List<int>> _shuffleAnswers() => [
    for (var index = 0; index < 5; index++) [0, 1, 3, 4]..shuffle(_random),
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
      /* Visual feedback still works without audio. */
    }
  }

  void _mode(_Activity activity) => setState(() => _activity = activity);
  void _chooseTopic(int topic) => setState(() {
    if (_activity == _Activity.learn) {
      _lesson = topic;
    } else {
      _topic = topic;
      _memberPage = 0;
      _slot = 0;
      _pair = session6Members(topic).take(2).toList();
    }
  });
  void _compare(Session6Element element) => setState(() {
    _pair[_slot] = element;
    _slot = 1 - _slot;
    _compared = true;
  });
  void _place(int number, int family) {
    if (!_sortCards.contains(number) || _placed.contains(number)) return;
    final element = _element(number);
    final correct = element.family == family;
    setState(() {
      _sortCorrect = correct;
      _sortFeedback =
          '${correct ? '✓ Correct!' : '✗ Try again.'} ${element.symbol} → ${element.familyName} (Group ${element.group}).';
      if (correct) {
        _placed.add(number);
        _selectedCard = null;
        if (_placed.length == _sortCards.length) _sortedOnce = true;
      } else {
        _selectedCard = number;
      }
    });
    _sound(correct);
  }

  void _resetSort({bool random = false}) => setState(() {
    if (random) {
      final families = List.generate(9, (index) => index)..shuffle(_random);
      _sortCards = [
        for (final family in families.take(5))
          (session6Members(family)..shuffle(_random)).first.number,
      ]..shuffle(_random);
    }
    _placed.clear();
    _selectedCard = _sortCards.first;
    _sortCorrect = null;
    _sortFeedback =
        'Use each card’s group and property clues to choose a family.';
  });
  void _answer(int family) {
    if (_answered || _results) return;
    setState(() => _answers.add(family));
    _sound(family == session6Questions[_question].correct);
  }

  void _nextQuestion() => setState(() {
    if (!_answered) return;
    if (_question == 4) {
      _results = true;
      _badgeEarned = true;
    } else {
      _question++;
    }
  });
  void _replay() => setState(() {
    _answers.clear();
    _question = 0;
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
                  key: const ValueKey('session6-artboard'),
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
              _line('SESSION 6  /  THE PERIODIC TABLE', color: _cyan, size: 15),
              Expanded(
                child: _line(
                  'Element Families and Chemical Properties',
                  size: 32,
                  italic: true,
                ),
              ),
              _line(
                'Find families, compare properties, and discover useful patterns.',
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
                Expanded(child: _line('Session 6 progress', size: 14)),
                _line(
                  '$_completed / 4',
                  key: const ValueKey('session6-progress'),
                  size: 19,
                  color: _cyan,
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
              key: ValueKey('session6-${activity.name}-button'),
              color: [_cyan, _cyan, _green, _purple, _gold][activity.index],
              selected: _activity == activity,
            ),
          ),
        ],
      ],
    ),
  );
  Widget _title(String title, IconData icon, Color color) => Container(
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
  Color _color(int topic) => [
    _red,
    _gold,
    _cyan,
    _green,
    _purple,
    const Color(0xFFB7A0FF),
    _green,
    const Color(0xFFFF8FCF),
    _cyan,
    _cyan,
    _gold,
    _purple,
  ][topic];

  Widget _content() {
    final content = switch (_activity) {
      _Activity.overview => _overview(),
      _Activity.play => _play(),
      _ => Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(flex: 48, child: _selector()),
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
      key: ValueKey('session6-${_activity.name}-activity'),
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
                      'Identify the major element families and describe their common properties.',
                      'Classify elements into their appropriate families using their positions and properties.',
                      'Value the usefulness of element families in understanding and comparing elements.',
                    ])
                      Expanded(child: _paragraph('• $objective', size: 18)),
                    SizedBox(
                      height: 33,
                      child: _button(
                        'Learn 12 scientific topics',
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
                    _title('Explore Families', Icons.search, _green),
                    const SizedBox(height: 8),
                    _line('Halogens · Group 17', color: _green, size: 22),
                    Expanded(
                      child: Column(
                        children: [
                          for (var row = 0; row < 2; row++)
                            Expanded(
                              child: Row(
                                children: [
                                  for (var col = 0; col < 2; col++)
                                    Expanded(
                                      child: Padding(
                                        padding: const EdgeInsets.all(6),
                                        child: _picture(
                                          session6Members(3)[row * 2 + col],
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
                      height: 38,
                      child: _paragraph(
                        'Compare properties and positions in the periodic table.',
                        size: 16,
                      ),
                    ),
                    SizedBox(
                      height: 33,
                      child: _button(
                        'Explore and compare',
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
                    _title('Sort the Family', Icons.science_outlined, _purple),
                    Expanded(
                      child: Row(
                        children: [
                          for (final number in [11, 17, 12, 10, 19])
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: _picture(_element(number), drag: true),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: _paragraph(
                        'Use group positions and chemical properties to sort Na, Cl, Mg, Ne, and K. Then try a new random set.',
                        size: 18,
                      ),
                    ),
                    _line(
                      _sortedOnce
                          ? 'A full sorting round completed ✓'
                          : '5 cards · 9 family targets',
                      size: 15,
                      color: _purple,
                    ),
                    const SizedBox(height: 9),
                    SizedBox(
                      height: 33,
                      child: _button(
                        'Start sorting',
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
                width: 140,
                child: Image.asset(
                  '${_assets}mascot_with_message.png',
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
                      'Family Match',
                      Icons.sports_esports_outlined,
                      _gold,
                    ),
                    Expanded(
                      child: _paragraph(
                        'Match a family using position and property clues.\nComplete all five questions to earn your Family Expert badge.',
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
                      _badgeEarned
                          ? 'Family Expert ✓'
                          : '${_answers.length} / 5 answered',
                      color: _badgeEarned ? _green : Colors.white,
                      size: 17,
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 37,
                      child: _button(
                        _results ? 'View results' : 'Play Family Match',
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

  Widget _selector() {
    final selected = _activity == _Activity.learn ? _lesson : _topic;
    return _Panel(
      color: _cyan,
      child: Column(
        children: [
          _title('The 9 Element Families', Icons.account_tree_outlined, _cyan),
          const SizedBox(height: 10),
          Expanded(
            flex: 4,
            child: Column(
              children: [
                for (var row = 0; row < 3; row++) ...[
                  if (row > 0) const SizedBox(height: 8),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var col = 0; col < 3; col++) ...[
                          if (col > 0) const SizedBox(width: 8),
                          Expanded(
                            child: _button(
                              session6Topics[row * 3 + col].name,
                              () => _chooseTopic(row * 3 + col),
                              key: ValueKey('session6-topic-${row * 3 + col}'),
                              color: _color(row * 3 + col),
                              selected: selected == row * 3 + col,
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
          const SizedBox(height: 9),
          _line('Broader property categories', size: 17, color: _cyan),
          const SizedBox(height: 6),
          SizedBox(
            height: 38,
            child: Row(
              children: [
                for (var index = 9; index < 12; index++) ...[
                  if (index > 9) const SizedBox(width: 8),
                  Expanded(
                    child: _button(
                      session6Topics[index].name,
                      () => _chooseTopic(index),
                      key: ValueKey('session6-topic-$index'),
                      color: _color(index),
                      selected: selected == index,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            height: 49,
            child: _paragraph(
              'An element can have both labels: silicon is in the Carbon Family and is a metalloid.',
              size: 16,
              color: const Color(0xFFB7EFFF),
            ),
          ),
          _line(
            session6Topics[selected].name,
            key: const ValueKey('session6-selected-topic'),
            size: 23,
            color: _color(selected),
          ),
          Expanded(
            flex: 2,
            child: _paragraph(session6Topics[selected].properties, size: 18),
          ),
          _line(
            'Hydrogen: Group 1, nonmetal; not an alkali metal.',
            size: 13,
            color: _cyan,
          ),
        ],
      ),
    );
  }

  Widget _learn() {
    final lesson = session6Topics[_lesson];
    return _Panel(
      color: _cyan,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _title('Families and Properties', Icons.menu_book, _cyan),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: _line(
                  '${_lesson + 1} / 12 · ${lesson.name}',
                  key: const ValueKey('session6-lesson-title'),
                  size: 24,
                  color: _cyan,
                ),
              ),
              _line('${_read.length} read', size: 14),
            ],
          ),
          SizedBox(
            height: 35,
            child: _line(lesson.location, size: 17, color: _gold),
          ),
          Expanded(
            flex: 3,
            child: _paragraph(
              'Definition: ${lesson.definition}',
              key: const ValueKey('session6-definition'),
              size: 23,
            ),
          ),
          Expanded(
            flex: 4,
            child: _paragraph('Real-life example: ${lesson.example}', size: 22),
          ),
          Expanded(
            flex: 3,
            child: _paragraph(
              'Why it matters: ${lesson.importance}',
              size: 21,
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
                    key: const ValueKey('session6-lesson-previous'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: _button(
                    _lesson == 11 ? 'Finish learning' : 'Read & continue',
                    () {
                      final last = _lesson == 11;
                      setState(() {
                        _read.add(_lesson);
                        if (!last) _lesson++;
                      });
                      if (last) _mode(_Activity.explore);
                    },
                    key: const ValueKey('session6-lesson-next'),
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
    final a = _pair[0], b = _pair[1];
    if (a.number == b.number) {
      return 'Both cards show ${a.name}, so the family, position and properties are identical.';
    }
    if (_topic < 9) {
      return 'Both belong to ${session6Topics[_topic].name}. ${a.symbol}: Period ${a.period}, Group ${a.group}; ${b.symbol}: Period ${b.period}, Group ${b.group}. Their properties can differ even within a family.';
    }
    return 'Both are ${session6Topics[_topic].name.toLowerCase()}, a broader category. ${a.symbol}: ${a.familyName}; ${b.symbol}: ${b.familyName}. Category and family describe different patterns.';
  }

  Widget _explore() {
    final members = session6Members(_topic);
    final page = members.skip(_memberPage * 4).take(4).toList();
    return _Panel(
      color: _green,
      child: Column(
        children: [
          _title('Family Explorer', Icons.search, _green),
          const SizedBox(height: 7),
          _line(
            '${session6Topics[_topic].name} · ${session6Topics[_topic].location}',
            size: 20,
            color: _green,
          ),
          SizedBox(
            height: 31,
            child: Row(
              children: [
                Expanded(
                  child: _line(
                    'Choose comparison ${_slot == 0 ? 'A' : 'B'} · examples ${_memberPage + 1}/${(members.length / 4).ceil()}',
                    size: 14,
                  ),
                ),
                SizedBox(
                  width: 36,
                  child: _button(
                    '‹',
                    _memberPage == 0
                        ? null
                        : () => setState(() => _memberPage--),
                    key: const ValueKey('session6-members-previous'),
                    color: _green,
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 36,
                  child: _button(
                    '›',
                    (_memberPage + 1) * 4 >= members.length
                        ? null
                        : () => setState(() => _memberPage++),
                    key: const ValueKey('session6-members-next'),
                    color: _green,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 39,
            child: Row(
              children: [
                for (var index = 0; index < page.length; index++) ...[
                  if (index > 0) const SizedBox(width: 6),
                  Expanded(
                    child: _button(
                      '${page[index].symbol} · ${page[index].name}',
                      () => _compare(page[index]),
                      key: ValueKey('session6-member-${page[index].number}'),
                      color: _green,
                      selected: _pair[_slot].number == page[index].number,
                    ),
                  ),
                ],
              ],
            ),
          ),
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
          SizedBox(
            height: 76,
            child: _paragraph(
              _comparisonText(),
              key: const ValueKey('session6-comparison-feedback'),
              size: 17,
              color: const Color(0xFFB8FFDC),
            ),
          ),
        ],
      ),
    );
  }

  Widget _comparisonCard(int slot) {
    final element = _pair[slot];
    final color = slot == 0 ? _purple : _cyan;
    return InkWell(
      key: ValueKey('session6-comparison-$slot'),
      onTap: () => setState(() => _slot = slot),
      child: _Panel(
        color: color,
        padding: const EdgeInsets.all(7),
        child: Column(
          children: [
            _line(
              '${slot == 0 ? 'A' : 'B'}${_slot == slot ? ' · SELECTING' : ' · TAP TO EDIT'}',
              size: 11,
              color: color,
            ),
            Expanded(flex: 2, child: _picture(element)),
            _line(
              '${element.name} (${element.symbol})',
              key: ValueKey('session6-element-name-$slot'),
              size: 20,
            ),
            _line(
              'Z ${element.number} · Period ${element.period} · Group ${element.group}',
              key: ValueKey('session6-location-$slot'),
              size: 14,
            ),
            _line(
              '${element.familyName} · ${element.categoryName}',
              size: 12,
              color: color,
            ),
            Expanded(
              flex: 2,
              child: _paragraph(
                element.property,
                key: ValueKey('session6-property-$slot'),
                size: 17,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _picture(Session6Element element, {bool drag = false}) {
    final file = drag
        ? switch (element.number) {
            11 => 'sodium_drag_card.png',
            17 => 'chlorine_drag_card.png',
            12 => 'magnesium_drag_card.png',
            10 => 'neon_drag_card.png',
            19 => 'potassium_drag_card.png',
            _ => null,
          }
        : switch (element.number) {
            9 => 'fluorine_card.png',
            17 => 'chlorine_card.png',
            35 => 'bromine_card.png',
            53 => 'iodine_card.png',
            _ => null,
          };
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
        number: element.number,
        symbol: element.symbol,
        category: element.categoryName,
        highlightColor: element.family == null
            ? _cyan
            : _color(element.family!),
      ),
    );
  }

  Widget _simulate() {
    final remaining = _sortCards
        .where((number) => !_placed.contains(number))
        .toList();
    final selected = _selectedCard == null ? null : _element(_selectedCard!);
    return _Panel(
      color: _purple,
      child: Column(
        children: [
          _title('Sort the Family', Icons.science_outlined, _purple),
          const SizedBox(height: 6),
          _line(
            '${_placed.length} / 5 correct · drag, or tap a card then a family.',
            key: const ValueKey('session6-sort-progress'),
            size: 16,
            color: _purple,
          ),
          const SizedBox(height: 7),
          SizedBox(
            height: 71,
            child: remaining.isEmpty
                ? Center(
                    child: _line(
                      'All five cards sorted! ✓',
                      size: 23,
                      color: _green,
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
                        Expanded(child: _source(_element(remaining[index]))),
                      ],
                    ],
                  ),
          ),
          SizedBox(
            height: 53,
            child: _paragraph(
              selected == null
                  ? 'Choose another card. Use its position and properties as clues.'
                  : '${selected.name} (${selected.symbol}) · Z=${selected.number}, Period ${selected.period}, Group ${selected.group}\n${selected.property}',
              key: const ValueKey('session6-sort-clue'),
              size: 16,
            ),
          ),
          Expanded(
            child: Column(
              children: [
                for (var row = 0; row < 3; row++) ...[
                  if (row > 0) const SizedBox(height: 6),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var col = 0; col < 3; col++) ...[
                          if (col > 0) const SizedBox(width: 6),
                          Expanded(child: _target(row * 3 + col)),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(
            height: 45,
            child: Semantics(
              liveRegion: true,
              child: _paragraph(
                _sortFeedback,
                key: const ValueKey('session6-sort-feedback'),
                size: 16,
                color: _sortCorrect == null
                    ? Colors.white
                    : _sortCorrect!
                    ? _green
                    : _red,
              ),
            ),
          ),
          SizedBox(
            height: 34,
            child: Row(
              children: [
                Expanded(
                  child: _button(
                    'Retry this set',
                    _resetSort,
                    key: const ValueKey('session6-sort-retry'),
                    color: _purple,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _button(
                    'New Random Set',
                    () => _resetSort(random: true),
                    key: const ValueKey('session6-random-set'),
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

  Widget _source(Session6Element element) {
    Widget card() => Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: _purple.withValues(alpha: .1),
        border: Border.all(
          color: _selectedCard == element.number ? _gold : _purple,
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Expanded(child: _picture(element, drag: true)),
          _line(element.symbol, size: 15),
        ],
      ),
    );
    return Semantics(
      label: '${element.name}, Group ${element.group}. ${element.property}',
      button: true,
      child: Draggable<int>(
        key: ValueKey('session6-card-${element.number}'),
        data: element.number,
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: 74 * _scale,
            height: 68 * _scale,
            child: FittedBox(
              child: SizedBox(width: 74, height: 68, child: card()),
            ),
          ),
        ),
        childWhenDragging: Opacity(opacity: .3, child: card()),
        child: InkWell(
          onTap: () => setState(() => _selectedCard = element.number),
          child: card(),
        ),
      ),
    );
  }

  Widget _target(int family) => DragTarget<int>(
    onWillAcceptWithDetails: (details) =>
        _sortCards.contains(details.data) && !_placed.contains(details.data),
    onAcceptWithDetails: (details) => _place(details.data, family),
    builder: (context, candidates, rejected) => InkWell(
      key: ValueKey('session6-target-$family'),
      onTap: () {
        if (_selectedCard != null) _place(_selectedCard!, family);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 170),
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: _color(family)
              .withValues(alpha: candidates.isEmpty ? .08 : .25),
          border: Border.all(
            color: candidates.isEmpty ? _color(family) : Colors.white,
            width: candidates.isEmpty ? 1.5 : 2.5,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              flex: 2,
              child: _paragraph(
                session6Topics[family].name,
                size: 16,
                color: _color(family),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: _line(
                  _placed.any((number) => _element(number).family == family)
                      ? '✓ ${_sortCards.where((number) => _placed.contains(number) && _element(number).family == family).map((number) => _element(number).symbol).join(' · ')}'
                      : 'Drop here',
                  key: ValueKey(
                    'session6-target-summary-$family-${_placed.length}',
                  ),
                  size: 14,
                  color:
                      _placed.any((number) => _element(number).family == family)
                      ? _green
                      : Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _badge() => Semantics(
    label: 'Family Expert badge earned',
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _gold.withValues(alpha: .16),
            border: Border.all(color: _gold, width: 3),
            boxShadow: [
              BoxShadow(color: _gold.withValues(alpha: .35), blurRadius: 16),
            ],
          ),
          child: const Icon(Icons.workspace_premium, size: 58, color: _gold),
        ),
        const SizedBox(height: 12),
        _line(
          'FAMILY EXPERT',
          key: const ValueKey('session6-badge'),
          size: 24,
          color: _gold,
        ),
      ],
    ),
  );

  Widget _play() {
    final question = session6Questions[_question];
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
                            ? 'Family Match · Complete!'
                            : 'Family Match · Question ${_question + 1} / 5',
                        key: const ValueKey('session6-question-progress'),
                        size: 26,
                        color: _gold,
                        italic: true,
                      ),
                    ),
                    _line(
                      'Score: $_score / 50',
                      key: const ValueKey('session6-score'),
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
                            'Final score: $_score / 50\n${_score ~/ 10} of 5 correct\nFamily Expert badge earned!\n${_score == 50 ? 'Excellent family matching!' : 'Review the family clues and try again.'}',
                            key: const ValueKey('session6-results'),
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
                      key: const ValueKey('session6-question'),
                      size: 31,
                    ),
                  ),
                  SizedBox(
                    height: 52,
                    child: _paragraph(
                      'Clue: ${question.clue}',
                      key: const ValueKey('session6-question-clue'),
                      size: 19,
                      color: const Color(0xFFFFE5A3),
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
                                      session6Topics[_answerOrders[_question][row *
                                                  2 +
                                              col]]
                                          .name,
                                      _answered
                                          ? null
                                          : () => _answer(
                                              _answerOrders[_question][row * 2 +
                                                  col],
                                            ),
                                      key: ValueKey(
                                        'session6-answer-${_answerOrders[_question][row * 2 + col]}',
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
                  height: 52,
                  child: Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: _paragraph(
                            _results
                                ? 'Your badge stays earned when you play again.'
                                : !_answered
                                ? 'Match the clue to a family. Correct matches earn 10 points.'
                                : '${correct ? '✓ Correct! +10 points.' : '✗ Not quite.'} ${session6Topics[question.correct].name}.',
                            key: const ValueKey('session6-play-feedback'),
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
                          key: const ValueKey('session6-next-question'),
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
                _line('FAMILY MATCH', size: 20, color: _gold),
                Expanded(
                  flex: 3,
                  child: _badgeEarned
                      ? _badge()
                      : Image.asset(
                          '${_assets}mascot_with_message.png',
                          fit: BoxFit.contain,
                          excludeFromSemantics: true,
                        ),
                ),
                if (!_results && question.element != null)
                  Expanded(child: _picture(_element(question.element!))),
                Expanded(
                  child: _paragraph(
                    'Position → Properties → Family\nThink, compare, then choose!',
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
