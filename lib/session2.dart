import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'audio_balance.dart';
import 'package:flutter/material.dart';

import 'student_profile.dart';

import 'session2_model.dart';

const _assets = 'assets/session2/';
const _cyan = Color(0xFF0DE5FF);
const _green = Color(0xFF43FF96);
const _purple = Color(0xFFDA83FF);
const _gold = Color(0xFFFFC53D);
const _chromeAssets = 'assets/session3/';
const _particleColors = [Color(0xFFFF4789), _cyan, Color(0xFFFFCB36)];

class Session2Screen extends StatefulWidget {
  const Session2Screen({super.key, this.soundPlayer, this.random});
  @visibleForTesting
  final Future<void> Function(String file)? soundPlayer;
  @visibleForTesting
  final math.Random? random;

  @override
  State<Session2Screen> createState() => _Session2ScreenState();
}

class _Session2ScreenState extends State<Session2Screen>
    with SessionTracking<Session2Screen> {
  @override
  Iterable<int> get startedActivities => [_activity.index];

  @override
  Map<String, dynamic> captureCheckpoint() => {
    'activity': _activity.name,
    'activities': {
      for (final entry in _activities.entries)
        entry.key.name: entry.value.captureCheckpoint(),
    },
  };

  @override
  void restoreCheckpoint(Map<String, dynamic> data) {
    _activity = Session2Activity.values.byName(data['activity']);
    for (final entry in _activities.entries) {
      entry.value.restoreCheckpoint(data['activities'][entry.key.name]);
    }
  }

  @override
  int get sessionNumber => 2;

  @override
  List<double> get activityProgress => [
    _activities[Session2Activity.learn]!.completed.length / session2Lessons.length,
    _activity == Session2Activity.explore ? _state.completed.length / session2Atoms.length : 0,
    _activities[Session2Activity.simulate]!.completed.length / session2Atoms.length,
    _activities[Session2Activity.play]!.answers.length / session2Questions.length,
  ];

  final _activities = {
    for (final activity in Session2Activity.values)
      activity: Session2State(activity: activity),
  };
  Session2Activity _activity = Session2Activity.simulate;
  Session2State get _state => _activities[_activity]!;
  ForegroundAudioPlayer? _audio;
  double _scale = 1;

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
      // Visual feedback and controls stay available without an audio device.
    }
  }

  void _changeParticle(AtomParticle particle, int delta) {
    setState(() => _state.change(particle, delta));
  }

  void _drop(AtomParticle particle) => _changeParticle(particle, 1);

  void _check() {
    if (_state.checked || _state.finished) return;
    late bool correct;
    setState(() => correct = _state.check());
    _sound(correct);
  }

  void _answer(int index) {
    final correct = _state.answer(index);
    if (correct == null) return;
    setState(() {});
    _sound(correct);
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
            '${_chromeAssets}Picture10.png',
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
                  key: const ValueKey('session2-artboard'),
                  width: constraints.maxWidth / _scale,
                  height: constraints.maxHeight / _scale,
                  child: Column(
                    children: [
                      SizedBox(height: 86, child: _header()),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(flex: 30, child: _leftColumn()),
                              const SizedBox(width: 10),
                              Expanded(flex: 38, child: _builderColumn()),
                              const SizedBox(width: 10),
                              Expanded(flex: 32, child: _rightColumn()),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 54,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 7,
                          ),
                          child: _activityButtons(),
                        ),
                      ),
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
              _fit(
                'SESSION 2  /  ATOMIC STRUCTURE',
                color: _cyan,
                size: 15,
                alignment: Alignment.centerLeft,
              ),
              Expanded(
                child: _fit(
                  'Build an Atom',
                  size: 32,
                  italic: true,
                  alignment: Alignment.centerLeft,
                ),
              ),
              _fit(
                'Build it, understand it, master it!',
                size: 14,
                color: const Color(0xFFDAECFF),
                alignment: Alignment.centerLeft,
              ),
            ],
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(
          width: 244,
          height: 46,
          child: _NeonPanel(
            child: Row(
              children: [
                const Icon(Icons.insights, color: _cyan, size: 22),
                const SizedBox(width: 8),
                Expanded(
                  child: _fit(
                    _activity == Session2Activity.play
                        ? 'Score ${_state.score} Â· Progress'
                        : 'Session 2 progress',
                    size: 14,
                    alignment: Alignment.centerLeft,
                  ),
                ),
                const SizedBox(width: 8),
                _fit(
                  '${_step.clamp(1, 5)} / 5',
                  key: const ValueKey('session2-progress'),
                  color: _cyan,
                  size: 19,
                ),
              ],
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

  int get _step => switch (_activity) {
    Session2Activity.learn => _state.lesson + 1,
    Session2Activity.explore => _state.atomIndex + 1,
    Session2Activity.simulate =>
      _state.finished ? 5 : _state.completed.length + (_state.checked ? 0 : 1),
    Session2Activity.play => _state.question + 1,
  };

  Widget _navigation(String label, String asset, VoidCallback onTap) =>
      SizedBox.square(
        dimension: 62,
        child: Semantics(
          button: true,
          label: label,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(40),
            child: Image.asset(
              '$_chromeAssets$asset',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
        ),
      );

  Widget _leftColumn() => Column(
    children: [
      SizedBox(
        height: 180,
        child: _NeonPanel(
          key: const ValueKey('session2-element-explorer'),
          child: Column(
            children: [
              _panelTitle('Element Explorer', Icons.search, _cyan),
              const SizedBox(height: 8),
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      width: 105,
                      child: _NeonPanel(
                        padding: const EdgeInsets.all(5),
                        child: Stack(
                          children: [
                            Align(
                              alignment: Alignment.topLeft,
                              child: _fit(
                                '${_activity == Session2Activity.explore ? _state.particles[0] : _state.atom.number}',
                                size: 21,
                              ),
                            ),
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 13),
                                child: _fit(
                                  _activity == Session2Activity.explore
                                      ? _state.identity.symbol
                                      : _state.atom.symbol,
                                  size: 48,
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: _fit(
                                _activity == Session2Activity.explore
                                    ? _state.identity.name
                                    : _state.atom.name,
                                key: const ValueKey('session2-element-name'),
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _NeonPanel(
                        color: const Color(0xFF0475E9),
                        padding: const EdgeInsets.all(6),
                        child: Column(
                          children: [
                            for (final particle in AtomParticle.values)
                              Expanded(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _fit(
                                        '${particle.plural}:',
                                        size: 18,
                                        alignment: Alignment.centerLeft,
                                      ),
                                    ),
                                    _fit(
                                      '${(_activity == Session2Activity.explore ? _state.particles : _state.atom.particles)[particle.index]}',
                                      size: 21,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 10),
      Expanded(
        child: _NeonPanel(
          key: const ValueKey('session2-atom-lesson'),
          child: Column(
            children: [
              _panelTitle('The Atom', Icons.menu_book, _cyan),
              const SizedBox(height: 8),
              Expanded(
                flex: 3,
                child: Row(
                  children: [
                    const Expanded(
                      flex: 5,
                      child: _AtomPicture(particles: [6, 6, 6]),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 5,
                      child: Column(
                        children: [
                          for (final particle in AtomParticle.values)
                            Expanded(
                              child: Row(
                                children: [
                                  Image.asset(
                                    '$_assets${particle.asset}',
                                    width: 27,
                                    height: 27,
                                  ),
                                  const SizedBox(width: 5),
                                  Expanded(
                                    child: _paragraph(
                                      '${particle.label} (${switch (particle) {
                                        AtomParticle.proton => '+',
                                        AtomParticle.neutron => '0',
                                        AtomParticle.electron => 'âˆ’',
                                      }})\n${particle.description}',
                                      width: 116,
                                      size: 16,
                                      align: TextAlign.left,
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
              const SizedBox(height: 8),
              Expanded(
                flex: 2,
                child: _NeonPanel(
                  child: _paragraph(
                    'Protons and neutrons form the nucleus. Electrons occupy the space around it.',
                    width: 270,
                    size: 19,
                    align: TextAlign.left,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _builderColumn() => Column(
    children: [
      Expanded(
        child: _NeonPanel(
          key: const ValueKey('session2-atom-board'),
          color: _green,
          child: Column(
            children: [
              _panelTitle('Build an Atom', Icons.bubble_chart, _green),
              const SizedBox(height: 8),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final nucleusSide =
                        math.min(constraints.maxWidth, constraints.maxHeight) *
                        .32;
                    final editable =
                        (_activity == Session2Activity.simulate ||
                            _activity == Session2Activity.explore) &&
                        !_state.checked &&
                        !_state.finished;
                    return DragTarget<AtomParticle>(
                      key: const ValueKey('session2-electron-zone'),
                      onWillAcceptWithDetails: (details) =>
                          editable && details.data == AtomParticle.electron,
                      onAcceptWithDetails: (details) => _drop(details.data),
                      builder: (context, candidates, rejected) => Stack(
                        fit: StackFit.expand,
                        children: [
                          Center(
                            child: _AtomPicture(
                              particles: _state.particles,
                              highlighted: candidates.isNotEmpty,
                            ),
                          ),
                          Center(
                            child: SizedBox.square(
                              dimension: nucleusSide,
                              child: DragTarget<AtomParticle>(
                                key: const ValueKey('session2-nucleus-zone'),
                                onWillAcceptWithDetails: (details) => editable,
                                onAcceptWithDetails: (details) {
                                  if (details.data == AtomParticle.electron) {
                                    setState(
                                      () => _state.feedback = 'Electrons belong on the shells, outside the nucleus.',
                                    );
                                  } else {
                                    _drop(details.data);
                                  }
                                },
                                builder: (context, candidates, rejected) =>
                                    DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: candidates.isEmpty
                                            ? Colors.transparent
                                            : const Color(0x4400E9FF),
                                      ),
                                      child:
                                          _state.particles[0] +
                                                  _state.particles[1] ==
                                              0
                                          ? Center(
                                              child: _fit('Nucleus', size: 14),
                                            )
                                          : null,
                                    ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              if (_state.feedback != null)
                SizedBox(
                  height: 42,
                  child: Semantics(
                    liveRegion: true,
                    child: _paragraph(
                      _state.feedback!,
                      key: const ValueKey('session2-feedback'),
                      width: 390,
                      size: 17,
                      color: _state.correct == false
                          ? const Color(0xFFFFA9BA)
                          : const Color(0xFFB6FFB2),
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 16,
                  child: _fit(
                    'Simplified shell model Â· not to scale',
                    size: 11,
                    color: const Color(0xFFADEAFF),
                  ),
                ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 10),
      SizedBox(
        height: 128,
        child: _NeonPanel(
          key: const ValueKey('session2-particle-tray'),
          child: Column(
            children: [
              _panelTitle(
                _activity == Session2Activity.learn
                    ? 'Tap a Particle to Learn'
                    : 'Drag or Tap Particles to Build the Atom',
                Icons.touch_app_outlined,
                _cyan,
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Row(
                  children: [
                    for (final particle in AtomParticle.values) ...[
                      if (particle.index > 0) const SizedBox(width: 12),
                      Expanded(child: _particleCard(particle)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _particleCard(AtomParticle particle) {
    final editable =
        (_activity == Session2Activity.simulate ||
            _activity == Session2Activity.explore) &&
        !_state.checked &&
        !_state.finished;
    Widget card() => _NeonPanel(
      color: _particleColors[particle.index],
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: Image.asset(
              '$_assets${particle.asset}',
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(width: 3),
          Expanded(child: _fit(particle.label, size: 17)),
        ],
      ),
    );
    return Draggable<AtomParticle>(
      key: ValueKey('session2-source-${particle.name}'),
      data: particle,
      maxSimultaneousDrags: editable ? 1 : 0,
      feedback: Material(
        color: Colors.transparent,
        child: Image.asset(
          '$_assets${particle.asset}',
          width: 42 * _scale,
          height: 42 * _scale,
        ),
      ),
      childWhenDragging: Opacity(opacity: .4, child: card()),
      onDragEnd: (details) {
        if (!details.wasAccepted && mounted) {
          setState(
            () => _state.feedback = particle == AtomParticle.electron
                ? 'Drop electrons on the electron shells.'
                : 'Drop protons and neutrons in the nucleus.',
          );
        }
      },
      child: Semantics(
        button: true,
        label: 'Add ${particle.label.toLowerCase()}',
        child: InkWell(
          onTap: _activity == Session2Activity.learn
              ? () => setState(() => _state.lesson = particle.index)
              : editable
              ? () => _drop(particle)
              : null,
          borderRadius: BorderRadius.circular(14),
          child: card(),
        ),
      ),
    );
  }

  Widget _rightColumn() => Column(
    children: [
      Expanded(
        flex: 4,
        child: _NeonPanel(
          key: ValueKey('session2-${_activity.name}-activity'),
          color: _activityColor,
          child: _state.finished
              ? _results()
              : switch (_activity) {
                  Session2Activity.learn => _learn(),
                  Session2Activity.explore => _explore(),
                  Session2Activity.simulate => _simulate(),
                  Session2Activity.play => _play(),
                },
        ),
      ),
      const SizedBox(height: 10),
      Expanded(
        child: Image.asset(
          '${_assets}atom_mascot_with_message.png',
          fit: BoxFit.contain,
          semanticLabel: 'Build it, understand it, master it!',
        ),
      ),
    ],
  );

  Color get _activityColor => [_cyan, _green, _purple, _gold][_activity.index];

  Widget _missionTitle(String title) => _panelTitle(title, switch (_activity) {
    Session2Activity.learn => Icons.menu_book,
    Session2Activity.explore => Icons.search,
    Session2Activity.simulate => Icons.science_outlined,
    Session2Activity.play => Icons.sports_esports_outlined,
  }, _activityColor);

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
        Expanded(
          child: _fit(
            title,
            size: 23,
            italic: true,
            alignment: Alignment.centerLeft,
          ),
        ),
      ],
    ),
  );

  Widget _atomLabel() => SizedBox(
    height: 33,
    child: _NeonPanel(
      padding: const EdgeInsets.all(3),
      child: _fit(
        _activity == Session2Activity.explore
            ? 'Reference: ${_state.atom.isotope}'
            : '${_state.atom.symbol}  Â·  ${_state.atom.isotope}',
        size: 22,
        italic: true,
      ),
    ),
  );

  Widget _countRows({required bool exploring}) => Column(
    children: [
      for (final particle in AtomParticle.values) ...[
        if (particle.index > 0) const SizedBox(height: 5),
        SizedBox(
          height: 32,
          child: _NeonPanel(
            color: _particleColors[particle.index],
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
            child: Row(
              children: [
                Image.asset('$_assets${particle.asset}', width: 27),
                const SizedBox(width: 6),
                Expanded(
                  child: _fit(
                    particle.plural,
                    size: 20,
                    alignment: Alignment.centerLeft,
                  ),
                ),
                _smallButton(
                  'Remove ${particle.label.toLowerCase()}',
                  Icons.remove,
                  _state.particles[particle.index] > 0 && !_state.checked
                      ? () => _changeParticle(particle, -1)
                      : null,
                ),
                SizedBox(
                  width: exploring ? 31 : 60,
                  child: _fit(
                    exploring
                        ? '${_state.particles[particle.index]}'
                        : '${_state.particles[particle.index]} / ${_state.atom.particles[particle.index]}',
                    key: ValueKey('session2-count-${particle.name}'),
                    size: 20,
                  ),
                ),
                if (exploring)
                  _smallButton(
                    'Increase ${particle.label.toLowerCase()}',
                    Icons.add,
                    () => _changeParticle(particle, 1),
                  ),
              ],
            ),
          ),
        ),
      ],
    ],
  );

  Widget _simulate() => Column(
    children: [
      _missionTitle('Mission'),
      Expanded(
        child: _paragraph(
          'Build a neutral ${_state.atom.isotope} atom with the correct numbers of protons, neutrons, and electrons.',
          width: 300,
          size: 21,
        ),
      ),
      _atomLabel(),
      const SizedBox(height: 6),
      _countRows(exploring: false),
      const SizedBox(height: 10),
      SizedBox(
        height: 42,
        child: Row(
          children: [
            Expanded(
              child: _button(
                _state.checked ? 'Next Atom' : 'Check Answer',
                _state.checked
                    ? () => setState(() => _state.nextAtom())
                    : _check,
                color: _green,
                key: const ValueKey('session2-check'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _button(
                'Random Challenge',
                () => setState(
                  () => _state.nextAtom(random: widget.random ?? math.Random()),
                ),
                color: _gold,
                key: const ValueKey('session2-random'),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _learn() {
    final lesson = session2Lessons[_state.lesson];
    return Column(
      children: [
        _missionTitle('Learn Â· The Atom'),
        const SizedBox(height: 10),
        SizedBox(
          height: 37,
          child: _fit(
            lesson.title,
            key: const ValueKey('session2-lesson-title'),
            size: 24,
          ),
        ),
        Expanded(child: _paragraph(lesson.body, width: 300, size: 22)),
        SizedBox(
          height: 40,
          child: Row(
            children: [
              Expanded(
                child: _button(
                  'Previous',
                  _state.lesson == 0
                      ? null
                      : () => setState(() => _state.lesson--),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                flex: 2,
                child: _button(
                  _state.lesson == 4 ? 'Finish Learn' : 'Understood Â· Next',
                  () => setState(() {
                    _state.completed.add(_state.lesson);
                    if (_state.completed.length == 5) {
                      _state.finished = true;
                    } else if (_state.lesson == 4) {
                      _state.lesson = List.generate(5, (index) => index)
                          .firstWhere(
                            (index) => !_state.completed.contains(index),
                          );
                    } else {
                      _state.lesson++;
                    }
                  }),
                  key: const ValueKey('session2-lesson-next'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _explore() => Column(
    children: [
      _missionTitle('Explore Particles'),
      Expanded(
        child: _paragraph(
          'Choose an isotope, then change its particles. Z = protons; A = protons + neutrons.',
          width: 300,
          size: 21,
        ),
      ),
      _atomLabel(),
      const SizedBox(height: 6),
      _countRows(exploring: true),
      const SizedBox(height: 6),
      SizedBox(
        height: 23,
        child: _fit(
          'Z = ${_state.particles[0]}  Â·  A = ${_state.massNumber}  Â·  charge ${_state.charge > 0 ? '+' : ''}${_state.charge}',
          key: const ValueKey('session2-explore-result'),
          size: 18,
          color: _cyan,
        ),
      ),
      const SizedBox(height: 6),
      SizedBox(
        height: 34,
        child: Row(
          children: [
            Expanded(
              child: _button(
                'Previous Atom',
                () => setState(() => _state.exploreAtom(-1)),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _button(
                'Next Atom',
                () => setState(() => _state.exploreAtom(1)),
                key: const ValueKey('session2-next-atom'),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _play() {
    final question = session2Questions[_state.question];
    final answered = _state.answers.length > _state.question;
    return Column(
      children: [
        _missionTitle('Play Â· Atom Quiz'),
        Expanded(
          flex: 2,
          child: _paragraph(
            question.prompt,
            key: const ValueKey('session2-question'),
            width: 300,
            size: 22,
          ),
        ),
        Expanded(
          flex: 3,
          child: Column(
            children: [
              for (var row = 0; row < 2; row++) ...[
                if (row > 0) const SizedBox(height: 7),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var column = 0; column < 2; column++) ...[
                        if (column > 0) const SizedBox(width: 7),
                        Expanded(
                          child: _button(
                            '${String.fromCharCode(65 + row * 2 + column)}. ${question.answers[row * 2 + column]}',
                            answered ? null : () => _answer(row * 2 + column),
                            key: ValueKey(
                              'session2-answer-${row * 2 + column}',
                            ),
                            color:
                                answered && row * 2 + column == question.correct
                                ? _green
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
        const SizedBox(height: 10),
        SizedBox(
          height: 36,
          child: _button(
            _state.question == 4 ? 'See Results' : 'Next Question',
            answered ? () => setState(() => _state.nextQuestion()) : null,
            key: const ValueKey('session2-next-question'),
          ),
        ),
      ],
    );
  }

  Widget _results() => Column(
    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
    children: [
      _fit(
        _activity == Session2Activity.play ? 'Quiz Complete!' : 'Well Done!',
        size: 29,
        color: _cyan,
      ),
      Expanded(
        child: Image.asset(
          'assets/celebrateUI/Golden Trophy Achievement Celebration.png',
          fit: BoxFit.contain,
        ),
      ),
      SizedBox(
        height: 34,
        child: _fit(
          _activity == Session2Activity.play
              ? 'Score: ${_state.score} / 50'
              : '${_state.completed.length} / 5 completed',
          key: const ValueKey('session2-results'),
          size: 26,
        ),
      ),
      SizedBox(
        height: 38,
        child: _button(
          'Try Again',
          () => setState(
            () => _activities[_activity] = Session2State(activity: _activity),
          ),
          key: const ValueKey('session2-replay'),
        ),
      ),
    ],
  );

  Widget _activityButtons() => Row(
    children: [
      for (final activity in Session2Activity.values) ...[
        if (activity.index > 0) const SizedBox(width: 10),
        Expanded(
          child: Semantics(
            selected: _activity == activity,
            child: _button(
              activity.name.toUpperCase(),
              () => setState(() => _activity = activity),
              key: ValueKey('session2-${activity.name}-button'),
              color: [_cyan, _green, _purple, _gold][activity.index],
              active: _activity == activity,
            ),
          ),
        ),
      ],
    ],
  );
}

Widget _smallButton(String label, IconData icon, VoidCallback? onPressed) =>
    SizedBox.square(
      dimension: 25,
      child: IconButton(
        tooltip: label,
        onPressed: onPressed,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        iconSize: 20,
        color: Colors.white,
        disabledColor: Colors.white24,
        icon: Icon(icon),
      ),
    );

Widget _button(
  String text,
  VoidCallback? onTap, {
  Key? key,
  Color color = _cyan,
  bool active = false,
}) => Semantics(
  key: key,
  button: true,
  label: text,
  child: Material(
    color: Colors.transparent,
    child: InkWell(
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
              width: constraints.maxWidth,
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
);

Widget _fit(
  String text, {
  Key? key,
  double size = 20,
  Color color = Colors.white,
  bool italic = false,
  Alignment alignment = Alignment.center,
}) => FittedBox(
  fit: BoxFit.scaleDown,
  alignment: alignment,
  child: Text(
    text,
    key: key,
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
  double width = 280,
  double size = 20,
  Color color = Colors.white,
  TextAlign align = TextAlign.center,
}) => Center(
  child: FittedBox(
    fit: BoxFit.scaleDown,
    child: SizedBox(
      width: width,
      child: Text(
        text,
        key: key,
        textAlign: align,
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

class _NeonPanel extends StatelessWidget {
  const _NeonPanel({
    super.key,
    required this.child,
    this.color = _cyan,
    this.padding = const EdgeInsets.all(11),
  });
  final Widget child;
  final Color color;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color.lerp(const Color(0xFF041144), color, .10)!,
          const Color(0xF5020826),
        ],
      ),
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: color, width: 2),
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

class _AtomPicture extends StatelessWidget {
  const _AtomPicture({required this.particles, this.highlighted = false});
  final List<int> particles;
  final bool highlighted;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final side = math.min(constraints.maxWidth, constraints.maxHeight);
      final total = particles[0] + particles[1];
      final diameter = side * .075;
      Widget dot(AtomParticle particle, double dx, double dy) => Positioned(
        left: side / 2 + dx - diameter / 2,
        top: side / 2 + dy - diameter / 2,
        width: diameter,
        height: diameter,
        child: Image.asset(
          '$_assets${particle.asset}',
          excludeFromSemantics: true,
        ),
      );
      return Center(
        child: SizedBox.square(
          dimension: side,
          child: CustomPaint(
            painter: _ShellPainter(highlighted),
            child: Stack(
              children: [
                for (var i = 0; i < total; i++)
                  dot(
                    i < particles[0]
                        ? AtomParticle.proton
                        : AtomParticle.neutron,
                    math.cos(i * 2.4) *
                        math.sqrt((i + .5) / math.max(1, total)) *
                        side *
                        .12,
                    math.sin(i * 2.4) *
                        math.sqrt((i + .5) / math.max(1, total)) *
                        side *
                        .12,
                  ),
                for (var i = 0; i < particles[2]; i++)
                  dot(
                    AtomParticle.electron,
                    math.cos(
                          -math.pi / 2 +
                              (i < 2
                                  ? i * math.pi
                                  : (i - 2) *
                                        2 *
                                        math.pi /
                                        math.max(1, particles[2] - 2)),
                        ) *
                        side *
                        (i < 2 ? .30 : .46),
                    math.sin(
                          -math.pi / 2 +
                              (i < 2
                                  ? i * math.pi
                                  : (i - 2) *
                                        2 *
                                        math.pi /
                                        math.max(1, particles[2] - 2)),
                        ) *
                        side *
                        (i < 2 ? .30 : .46),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _ShellPainter extends CustomPainter {
  const _ShellPainter(this.highlighted);
  final bool highlighted;
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final side = size.shortestSide;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1, side * .012);
    for (final radius in [.30, .46]) {
      paint
        ..color = highlighted ? Colors.white : _cyan
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5);
      canvas.drawCircle(center, side * radius, paint);
      paint
        ..color = const Color(0xFFE6FDFF)
        ..maskFilter = null;
      canvas.drawCircle(center, side * radius, paint);
    }
    paint
      ..color = const Color(0xFFAFC4FF)
      ..strokeWidth = math.max(1, side * .004);
    final rect = Rect.fromCircle(center: center, radius: side * .15);
    for (var i = 0; i < 20; i++) {
      canvas.drawArc(rect, i * math.pi / 10, math.pi / 15, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _ShellPainter oldDelegate) =>
      oldDelegate.highlighted != highlighted;
}
