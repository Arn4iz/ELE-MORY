import 'dart:convert';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'audio_balance.dart';
import 'package:flutter/material.dart';

import 'student_profile.dart';
import 'package:flutter/services.dart';

import 'learn.dart' show ElementData;
import 'element_tile.dart';
import 'periodic_table_layout.dart';
import 'play_session.dart';

class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, this.soundPlayer, this.random});

  @visibleForTesting
  final Future<void> Function(String fileName)? soundPlayer;
  @visibleForTesting
  final math.Random? random;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen>
    with SessionTracking<PlayScreen> {
  @override
  int get sessionNumber => 1;
  @override
  String get checkpointKey => 'play';
  @override
  Iterable<int> get startedActivities => [
    if (_session case final session?)
      (session.mode == PlayMode.findElement
              ? PeriodicTableActivity.find
              : PeriodicTableActivity.atoms)
          .index,
  ];

  final _rounds = <PlayMode, PlaySession>{};
  final _drafts = <PlayMode, List<int>>{};

  @override
  Map<String, dynamic> captureCheckpoint() => {
    'active': _session?.mode.name,
    'rounds': {
      for (final entry in _rounds.entries)
        entry.key.name: entry.value.captureCheckpoint(),
    },
    'drafts': {
      for (final entry in _drafts.entries) entry.key.name: entry.value,
    },
  };

  @override
  void restoreCheckpoint(Map<String, dynamic> data) {
    for (final entry in (data['rounds'] as Map<String, dynamic>).entries) {
      final mode = PlayMode.values.byName(entry.key);
      _rounds[mode] = PlaySession.fromCheckpoint(entry.value);
      _drafts[mode] = List<int>.from(data['drafts'][entry.key]);
    }
    final active = data['active'];
    if (active != null) _session = _rounds[PlayMode.values.byName(active)];
  }

  static const _assets = 'assets/play/';
  static const _targetIcon = 'target_icon_transparent.png';
  static const _starIcon = 'star_icon_transparent.png';
  late Future<List<ElementData>> _elements = _loadElements();
  ForegroundAudioPlayer? _audio;
  PlaySession? _session;
  List<int> get _particles => _drafts[_session!.mode]!;
  bool _audioUnavailable = false;

  Future<List<ElementData>> _loadElements() async {
    final source = await rootBundle.loadString('assets/Learn/elements.json');
    return (jsonDecode(source) as List<dynamic>)
        .map((record) => ElementData.fromJson(record as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  void dispose() {
    _audio?.dispose();
    super.dispose();
  }

  String _title(PlayMode mode) => switch (mode) {
    PlayMode.findElement => 'Find the Element',
    PlayMode.atomicStructure => 'Atomic Structure · Week 2',
  };

  void _start(PlayMode mode, List<ElementData> elements, {bool replay = false}) {
    setState(() {
      if (replay) {
        _rounds.remove(mode);
        _drafts.remove(mode);
      }
      _session = _rounds[mode] ??= switch (mode) {
        PlayMode.findElement => PlaySession.findElements(
          elements,
          random: widget.random,
        ),
        PlayMode.atomicStructure => PlaySession.atomicStructure(
          random: widget.random,
        ),
      };
      _drafts.putIfAbsent(mode, () => [0, 0, 0]);
      _audioUnavailable = false;
    });
  }

  Future<void> _sound(
    bool correct,
    PlaySession session,
    int questionIndex,
  ) async {
    final file = correct ? 'success.MP3' : 'wrong.MP3';
    try {
      final player = widget.soundPlayer;
      if (player != null) {
        await player(file);
      } else {
        await (_audio ??= ForegroundAudioPlayer()).play(AssetSource('audio/$file'));
      }
    } catch (_) {
      if (mounted &&
          identical(session, _session) &&
          session.index == questionIndex) {
        setState(() => _audioUnavailable = true);
      }
    }
  }

  void _answer(PlayQuestion question, {int? choice, int? element}) {
    final session = _session!;
    // Ignore taps on a fading outgoing question or an already checked answer.
    if (session.isComplete || !identical(session.current, question)) return;
    bool? correct;
    setState(() {
      correct = element != null
          ? session.answerElement(element)
          : choice == null
          ? session.answerAtom(_particles)
          : session.answerChoice(choice);
    });
    if (correct != null) {
      final fraction = (session.index + 1) / session.questions.length;
      ProgressScope.of(context)?.recordTableActivity(
        session.mode == PlayMode.findElement
            ? PeriodicTableActivity.find
            : PeriodicTableActivity.atoms,
        fraction,
      );
      _sound(correct!, session, session.index);
    }
  }

  void _next() {
    setState(() {
      if (_session!.next()) {
        _particles.fillRange(0, 3, 0);
        _audioUnavailable = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: false,
    backgroundColor: const Color(0xFF01072E),
    body: SafeArea(
      maintainBottomViewPadding: true,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/Learn/Picture3.png', fit: BoxFit.cover),
          const ColoredBox(color: Color(0x5501072E)),
          LayoutBuilder(
            builder: (context, constraints) {
              final scale = math.min(
                constraints.maxWidth / 740,
                constraints.maxHeight / 380,
              );
              final width = constraints.maxWidth / scale;
              final height = constraints.maxHeight / scale;
              return FittedBox(
                child: SizedBox(
                  key: const ValueKey('play-artboard'),
                  width: width,
                  height: height,
                  child: FutureBuilder<List<ElementData>>(
                    future: _elements,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _text('Unable to load the game.', size: 18),
                              _button(
                                'Retry',
                                () =>
                                    setState(() => _elements = _loadElements()),
                              ),
                            ],
                          ),
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final elements = snapshot.data!;
                      final session = _session;
                      return Stack(
                        children: [
                          Positioned(
                            left: 8,
                            right: 8,
                            top: 4,
                            height: 48,
                            child: _header(context),
                          ),
                          if (session == null)
                            Positioned(
                              left: 12,
                              right: 12,
                              top: 64,
                              bottom: 12,
                              child: _menu(elements),
                            )
                          else if (session.isComplete)
                            Positioned(
                              left: 12,
                              right: 12,
                              top: 64,
                              bottom: 12,
                              child: _results(session, elements),
                            )
                          else ...[
                            Positioned(
                              left: 12,
                              right: 12,
                              top: 60,
                              height: 48,
                              child: _challengeBar(session, width),
                            ),
                            Positioned(
                              left: 12,
                              right: 12,
                              top: 116,
                              bottom: 12,
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 180),
                                transitionBuilder: (child, animation) =>
                                    FadeTransition(
                                      opacity: animation,
                                      child: child,
                                    ),
                                child: _question(session, width, elements),
                              ),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    ),
  );

  Widget _header(BuildContext context) => _panel(
    padding: const EdgeInsets.all(6),
    child: Row(
      children: [
        _assetButton('Back', 'assets/Learn/Picture10.png', () {
          if (_session != null) {
            setState(() => _session = null);
          } else {
            Navigator.of(context).pop();
          }
        }),
        const SizedBox(width: 12),
        Expanded(
          child: Align(
            alignment: Alignment.centerLeft,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PLAY',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      height: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    _session == null
                        ? 'Find the Element'
                        : _title(_session!.mode),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      height: 1.1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Image.asset(
          '${_assets}Picture1_HD.png',
          width: 70,
          fit: BoxFit.contain,
          semanticLabel: 'Elemory',
        ),
        const SizedBox(width: 10),
        _assetButton(
          'Home',
          'assets/Learn/Picture9.png',
          () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ],
    ),
  );

  Widget _menu(List<ElementData> elements) => Column(
    children: [
      SizedBox(height: 30, child: _text('Choose your challenge', size: 23)),
      const SizedBox(height: 10),
      Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _modeCard(
                title: 'Find the Element',
                description: 'Match names, symbols, and atomic numbers.\n4 table challenges + 12 multiple-choice questions\n10 points per correct answer',
                asset: _targetIcon,
                onStart: () => _start(PlayMode.findElement, elements),
                key: const ValueKey('play-start-find'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _modeCard(
                title: 'Atomic Structure · Week 2',
                description: 'Discover protons, neutrons, and electrons.\n9 questions + 3 particle-count activities\n10 points per correct answer',
                asset: _starIcon,
                onStart: () => _start(PlayMode.atomicStructure, elements),
                key: const ValueKey('play-start-atomic'),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _modeCard({
    required String title,
    required String description,
    required String asset,
    required VoidCallback onStart,
    required Key key,
  }) => _panel(
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Image.asset('$_assets$asset', height: 44, excludeFromSemantics: true),
          const SizedBox(height: 8),
          SizedBox(height: 28, child: _text(title, size: 21)),
          const SizedBox(height: 8),
          Expanded(child: _paragraph(description, width: 280, size: 17)),
          const SizedBox(height: 12),
          SizedBox(
            height: 40,
            width: 180,
            child: _button('Start game', onStart, key: key),
          ),
        ],
      ),
    ),
  );

  Widget _challengeBar(PlaySession session, double width) => Row(
    children: [
      Expanded(
        child: Container(
          key: const ValueKey('play-challenge-banner'),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFFB222EF), Color(0xFF6311C0)],
            ),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: const Color(0xFFE38EFF), width: 1.5),
          ),
          child: Row(
            children: [
              Image.asset(
                '$_assets$_targetIcon',
                width: 32,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _paragraph(
                  session.current.prompt,
                  width: width - 270,
                  size: 21,
                  key: const ValueKey('play-question-text'),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(width: 12),
      SizedBox(
        width: 148,
        child: _panel(
          padding: const EdgeInsets.all(4),
          child: Column(
            children: [
              Expanded(
                child: _text(
                  'Score ${session.score}/${session.maxScore}',
                  key: const ValueKey('play-score'),
                  size: 16,
                ),
              ),
              SizedBox(
                height: 15,
                child: _text(
                  'Question ${session.index + 1}/${session.questions.length}',
                  key: const ValueKey('play-progress'),
                  size: 11,
                ),
              ),
              const SizedBox(height: 2),
              LinearProgressIndicator(
                value:
                    (session.index + (session.isAnswered ? 1 : 0)) /
                    session.questions.length,
                minHeight: 3,
                backgroundColor: const Color(0xFF082E64),
                color: const Color(0xFF21D9F5),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _question(
    PlaySession session,
    double width,
    List<ElementData> elements,
  ) {
    final question = session.current;
    final feedbackWidth = (width * 0.29).clamp(232.0, 290.0);
    return Row(
      key: ValueKey('play-question-${session.index}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: question.findElement != null
              ? _periodicTable(session, question, elements)
              : question.atom != null
              ? _atomLab(session, question)
              : _choices(session, question),
        ),
        const SizedBox(width: 12),
        SizedBox(width: feedbackWidth, child: _feedback(session, elements)),
      ],
    );
  }

  Widget _periodicTable(
    PlaySession session,
    PlayQuestion question,
    List<ElementData> elements,
  ) => _panel(
    key: const ValueKey('play-periodic-table'),
    padding: const EdgeInsets.all(4),
    child: Column(
      children: [
        SizedBox(
          height: 19,
          child: _text(
            'Tap the correct element on the periodic table.',
            size: 12,
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final pitch = math.min(
                constraints.maxWidth / 18,
                (constraints.maxHeight - 14) / 9.5,
              );
              return Center(
                child: SizedBox(
                  width: 18 * pitch,
                  height: 14 + 9.5 * pitch,
                  child: Stack(
                    children: [
                      for (var column = 0; column < 18; column++)
                        Positioned(
                          left: column * pitch,
                          top: 0,
                          width: pitch - 1.5,
                          height: 11,
                          child: _text('${column + 1}', size: 9),
                        ),
                      for (var row = 0; row < 9; row++)
                        for (var column = 0; column < 18; column++)
                          if (PeriodicTableLayout.atomicNumberAt(row, column)
                              case final number?)
                            Positioned(
                              left: column * pitch,
                              top: 14 + (row < 7 ? row : row + 0.5) * pitch,
                              width: pitch - 1.5,
                              height: pitch - 1.5,
                              child: _tableTile(
                                session,
                                question,
                                elements.firstWhere(
                                  (element) => element.number == number,
                                ),
                              ),
                            ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );

  Widget _tableTile(
    PlaySession session,
    PlayQuestion question,
    ElementData element,
  ) {
    final correct =
        session.isAnswered && question.findElement == element.number;
    final wrong =
        session.isAnswered &&
        session.selectedElement == element.number &&
        !correct;
    return Semantics(
      label: '${element.name}, atomic number ${element.number}',
      button: true,
      selected: correct || wrong,
      enabled: !session.isAnswered,
      child: InkWell(
        key: ValueKey('play-element-${element.number}'),
        onTap: session.isAnswered
            ? null
            : () => _answer(question, element: element.number),
        borderRadius: BorderRadius.circular(4),
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        child: ElementTile(
          number: element.number,
          symbol: element.symbol,
          category: element.category,
          selected: correct || wrong,
          highlightColor: correct
              ? const Color(0xFF7AFFAE)
              : wrong
              ? const Color(0xFFFF8595)
              : null,
        ),
      ),
    );
  }

  Widget _choices(PlaySession session, PlayQuestion question) => Column(
    children: [
      for (var row = 0; row < 2; row++) ...[
        if (row > 0) const SizedBox(height: 10),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var column = 0; column < 2; column++) ...[
                if (column > 0) const SizedBox(width: 10),
                Expanded(child: _choice(session, question, row * 2 + column)),
              ],
            ],
          ),
        ),
      ],
    ],
  );

  Widget _choice(PlaySession session, PlayQuestion question, int index) {
    final correct = session.isAnswered && index == question.correctIndex;
    final wrong =
        session.isAnswered && session.selectedChoice == index && !correct;
    final color = correct
        ? const Color(0xFF7AFFAE)
        : wrong
        ? const Color(0xFFFF8595)
        : const Color(0xFF3DDCFF);
    return Semantics(
      label: '${String.fromCharCode(65 + index)}. ${question.choices[index]}',
      button: true,
      enabled: !session.isAnswered,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          key: ValueKey('play-choice-$index'),
          onTap: session.isAnswered
              ? null
              : () => _answer(question, choice: index),
          borderRadius: BorderRadius.circular(14),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  correct
                      ? const Color(0xFF076447)
                      : wrong
                      ? const Color(0xFF6C2148)
                      : const Color(0xFF074EA0),
                  const Color(0xFF061C52),
                ],
              ),
              border: Border.all(
                color: color,
                width: correct || wrong ? 2 : 1.3,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 6),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 21,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _text(
                      String.fromCharCode(65 + index),
                      size: 17,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Expanded(
                  child: _paragraph(
                    question.choices[index],
                    width: 160,
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _atomLab(PlaySession session, PlayQuestion question) => _panel(
    child: Column(
      children: [
        SizedBox(height: 26, child: _text('Set the particle counts', size: 19)),
        const SizedBox(height: 8),
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var particle = 0; particle < 3; particle++) ...[
                if (particle > 0) const SizedBox(width: 8),
                Expanded(child: _counter(session, particle)),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 38,
          width: 180,
          child: _button(
            'Check atom',
            session.isAnswered ? null : () => _answer(question),
            key: const ValueKey('play-check'),
          ),
        ),
      ],
    ),
  );

  Widget _counter(PlaySession session, int index) => Column(
    children: [
      SizedBox(
        height: 23,
        child: _text(
          const ['Protons', 'Neutrons', 'Electrons'][index],
          size: 15,
          color: const Color(0xFF83EFFF),
        ),
      ),
      const SizedBox(height: 4),
      Expanded(
        child: _text(
          '${_particles[index]}',
          key: ValueKey('play-particle-$index'),
          size: 38,
        ),
      ),
      const SizedBox(height: 4),
      SizedBox(
        height: 32,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(child: _stepper(index, -1, session)),
            const SizedBox(width: 4),
            Expanded(child: _stepper(index, 1, session)),
          ],
        ),
      ),
    ],
  );

  Widget _stepper(int index, int delta, PlaySession session) => IconButton(
    key: ValueKey('play-${delta > 0 ? 'plus' : 'minus'}-$index'),
    tooltip:
        '${delta > 0 ? 'Add' : 'Remove'} ${const ['proton', 'neutron', 'electron'][index]}',
    padding: EdgeInsets.zero,
    onPressed:
        session.isAnswered ||
            _particles[index] + delta < 0 ||
            _particles[index] + delta > 40
        ? null
        : () => setState(() => _particles[index] += delta),
    icon: Icon(
      delta > 0 ? Icons.add_circle_outline : Icons.remove_circle_outline,
      color: session.isAnswered ? Colors.white30 : const Color(0xFF83EFFF),
      size: 25,
    ),
  );

  Widget _feedback(PlaySession session, List<ElementData> elements) {
    final correct = session.lastCorrect;
    final question = session.current;
    final elementNumber = question.elementNumber;
    final element = elementNumber == null
        ? null
        : elements.firstWhere((e) => e.number == elementNumber);
    final message = correct == null
        ? question.findElement != null
              ? 'Find the element, then tap its box. Earn 10 points for a correct answer.'
              : question.atom != null
              ? 'Adjust each count, then choose Check atom.\nNeutral atom: protons = electrons.\nNeutrons = mass number - protons.'
              : 'Choose A, B, C, or D. Each correct answer earns 10 points.'
        : '${correct ? 'Correct! +10 points.' : 'Not quite. +0 points.'} ${question.explanation}${_audioUnavailable ? ' Sound unavailable.' : ''}';
    return _panel(
      key: const ValueKey('play-feedback-panel'),
      child: Column(
        children: [
          if (correct != null) ...[
            SizedBox(
              height: 30,
              child: correct
                  ? Image.asset(
                      '${_assets}check_icon.png',
                      excludeFromSemantics: true,
                    )
                  : _text(
                      'Try the next challenge!',
                      size: 16,
                      color: const Color(0xFFFFADB8),
                    ),
            ),
            const SizedBox(height: 6),
          ],
          Expanded(
            flex: 2,
            child: Semantics(
              liveRegion: true,
              child: _paragraph(
                message,
                width: 220,
                size: 17,
                color: correct == null
                    ? Colors.white
                    : correct
                    ? const Color(0xFF8DFFB2)
                    : const Color(0xFFFFADB8),
                key: const ValueKey('play-feedback'),
              ),
            ),
          ),
          if (correct != null && element != null) ...[
            const SizedBox(height: 8),
            Expanded(flex: 2, child: _elementInfo(element)),
          ],
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            width: double.infinity,
            child: _button(
              session.index == session.questions.length - 1
                  ? 'See results'
                  : 'Next',
              session.isAnswered ? _next : null,
              key: const ValueKey('play-next'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _elementInfo(ElementData element) => FittedBox(
    fit: BoxFit.scaleDown,
    child: SizedBox(
      width: 220,
      child: Column(
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 38,
                child: ElementTile(
                  number: element.number,
                  symbol: element.symbol,
                  category: element.category,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _text(
                  '${element.name} (${element.symbol})',
                  key: const ValueKey('play-element-info'),
                  size: 18,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            'Atomic number: ${element.number}\nAtomic mass: ${element.mass}\n${element.category}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              height: 1.2,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _results(PlaySession session, List<ElementData> elements) {
    final percent = (session.correctCount * 100 / session.questions.length)
        .round();
    final topics = session.topicResults.entries.toList();
    final weakest = topics.reduce(
      (a, b) => a.value.$1 / a.value.$2 <= b.value.$1 / b.value.$2 ? a : b,
    );
    return _panel(
      key: const ValueKey('play-results'),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Image.asset(
              percent >= 70
                  ? 'assets/celebrateUI/Golden Trophy Achievement Celebration.png'
                  : 'assets/celebrateUI/Glowing Coral Try Again Panel.png',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            flex: 3,
            child: Column(
              children: [
                SizedBox(
                  height: 30,
                  child: _text(
                    percent >= 80
                        ? 'Excellent work!'
                        : percent >= 50
                        ? 'Good progress!'
                        : 'Keep practicing!',
                    size: 24,
                  ),
                ),
                SizedBox(
                  height: 42,
                  child: _text(
                    'Final score: ${session.score}/${session.maxScore}',
                    key: const ValueKey('play-final-score'),
                    size: 28,
                    color: const Color(0xFFFFE777),
                  ),
                ),
                SizedBox(
                  height: 25,
                  child: _text(
                    '${session.correctCount}/${session.questions.length} correct · $percent% accuracy',
                    size: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (final topic in topics)
                        SizedBox(
                          height: 22,
                          child: _text(
                            '${topic.key}: ${topic.value.$1}/${topic.value.$2}',
                            size: 16,
                          ),
                        ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 34,
                  child: _paragraph(
                    percent == 100
                        ? 'You mastered this round. Play again for more practice!'
                        : 'Next step: practice ${weakest.key.toLowerCase()}.',
                    width: 360,
                    size: 15,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 42,
                  child: Row(
                    children: [
                      Expanded(
                        child: _button(
                          'Play again',
                          () => _start(session.mode, elements, replay: true),
                          key: const ValueKey('play-replay'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _button(
                          'Choose game',
                          () => setState(() => _session = null),
                          key: const ValueKey('play-modes'),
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
    );
  }

  Widget _assetButton(String label, String assetPath, VoidCallback onTap) =>
      SizedBox.square(
        dimension: 36,
        child: Semantics(
          button: true,
          label: label,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Image.asset(
              assetPath,
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
        ),
      );

  Widget _button(String text, VoidCallback? onPressed, {Key? key}) =>
      OutlinedButton(
        key: key,
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white38,
          backgroundColor: const Color(0xFF064596),
          side: BorderSide(
            color: onPressed == null
                ? const Color(0xFF397194)
                : const Color(0xFF4CDFFF),
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10),
        ),
        child: _text(
          text,
          size: 17,
          color: onPressed == null ? Colors.white38 : Colors.white,
        ),
      );

  Widget _text(
    String text, {
    Key? key,
    double size = 16,
    Color color = Colors.white,
  }) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Text(
      text,
      key: key,
      textAlign: TextAlign.center,
      style: TextStyle(
        color: color,
        fontSize: size,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _paragraph(
    String text, {
    required double width,
    double size = 18,
    Color color = Colors.white,
    Key? key,
  }) => Center(
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: width,
        child: Text(
          text,
          key: key,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: color,
            fontSize: size,
            height: 1.25,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    ),
  );

  Widget _panel({
    required Widget child,
    Key? key,
    EdgeInsetsGeometry padding = const EdgeInsets.all(10),
  }) => Container(
    key: key,
    padding: padding,
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xF007377C), Color(0xEE041A50)],
      ),
      border: Border.all(color: const Color(0xFF04BEF4), width: 1.5),
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [BoxShadow(color: Color(0x6600BFFF), blurRadius: 6)],
    ),
    child: child,
  );
}
