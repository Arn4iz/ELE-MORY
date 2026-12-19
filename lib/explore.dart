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

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, this.soundPlayer});

  @visibleForTesting
  final Future<void> Function(String fileName)? soundPlayer;

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen>
    with SessionTracking<ExploreScreen> {
  @override
  int get sessionNumber => 1;
  @override
  String get checkpointKey => 'explore';
  @override
  Iterable<int> get startedActivities => [
    PeriodicTableActivity.browse.index,
    if (_comparing) PeriodicTableActivity.compare.index,
    if (_challenge != null) PeriodicTableActivity.challenge.index,
    if (_query.isNotEmpty) PeriodicTableActivity.locate.index,
  ];

  @override
  Map<String, dynamic> captureCheckpoint() => {
    'selected': _selected,
    'located': _located,
    'comparing': _comparing,
    'activeSlot': _activeSlot,
    'challenge': _challenge,
    'solved': _solved,
    'correct': _correct,
    'answerNumber': _answerNumber,
    'message': _message,
    'query': _query,
    'comparison': _comparison,
    'search': _search.text,
  };

  @override
  void restoreCheckpoint(Map<String, dynamic> data) {
    _selected = data['selected'];
    _located = data['located'];
    _comparing = data['comparing'];
    _activeSlot = data['activeSlot'];
    _challenge = data['challenge'];
    _solved = data['solved'];
    _correct = data['correct'];
    _answerNumber = data['answerNumber'];
    _message = data['message'];
    _query = data['query'];
    _comparison.setAll(0, List<int?>.from(data['comparison']));
    _search.text = data['search'];
  }


  static const _assets = 'assets/explore/';
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _random = math.Random();
  late Future<List<ElementData>> _data = _loadData();
  ForegroundAudioPlayer? _player;
  int _selected = 8;
  int? _located;
  bool _comparing = false;
  final List<int?> _comparison = [8, null];
  int _activeSlot = 1;
  int? _challenge;
  bool _solved = false;
  bool? _correct;
  int? _answerNumber;
  String _message = 'Tap any element to discover its properties.';
  String _query = '';

  Future<List<ElementData>> _loadData() async {
    final source = await rootBundle.loadString('assets/Learn/elements.json');
    return (jsonDecode(source) as List<dynamic>)
        .map((record) => ElementData.fromJson(record as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    _player?.dispose();
    super.dispose();
  }

  bool _matches(ElementData element) =>
      _query.isNotEmpty &&
      (element.name.toLowerCase().contains(_query) ||
          element.symbol.toLowerCase().contains(_query));

  ElementData? _searchResult(List<ElementData> elements) {
    final matches = elements.where(_matches).toList();
    if (matches.isEmpty) return null;
    return matches.firstWhere(
      (element) =>
          element.symbol.toLowerCase() == _query ||
          element.name.toLowerCase() == _query,
      orElse: () => matches.first,
    );
  }

  void _choose(ElementData element, {bool answer = true}) {
    _searchFocus.unfocus();
    ProgressScope.of(context)?.recordTableActivity(PeriodicTableActivity.browse);
    setState(() {
      _selected = element.number;
      _located = null;
      if (_comparing) {
        if (_comparison[1 - _activeSlot] == element.number) {
          _message = 'Choose a different element for this comparison.';
          return;
        }
        _comparison[_activeSlot] = element.number;
        if (_comparison.every((number) => number != null)) {
          ProgressScope.of(context)?.recordTableActivity(PeriodicTableActivity.compare);
        }
        _message = 'Tap either comparison card to change its element.';
      } else {
        _message =
            '${element.name} selected. Tap the speaker to hear its name.';
      }
      if (answer && _challenge != null && !_solved) {
        _answerNumber = element.number;
        _correct = element.number == _challenge;
        _solved = _correct!;
        if (_solved) {
          ProgressScope.of(context)?.recordTableActivity(
            PeriodicTableActivity.challenge,
          );
        }
        _message = _solved
            ? 'Correct! You found ${element.name}.'
            : 'Not quite. That is ${element.name}. Try again!';
      }
    });
  }

  void _locate(List<ElementData> elements) {
    final element = _query.isEmpty
        ? elements.firstWhere((element) => element.number == _selected)
        : _searchResult(elements);
    if (element == null) {
      setState(() => _message = 'No elements match your search.');
      return;
    }
    _choose(element, answer: false);
    ProgressScope.of(context)?.recordTableActivity(PeriodicTableActivity.locate);
    setState(() {
      _located = element.number;
      _message = '${element.name} (${element.symbol}) is highlighted in gold.';
    });
  }

  void _toggleCompare() {
    _searchFocus.unfocus();
    setState(() {
      _comparing = !_comparing;
      _challenge = null;
      _correct = null;
      _answerNumber = null;
      _solved = false;
      if (_comparing) {
        _comparison[0] = _selected;
        _comparison[1] = null;
        _activeSlot = 1;
        _message = 'Tap a second element to compare it with the first.';
      } else {
        _message = 'Tap any element to discover its properties.';
      }
    });
  }

  void _challengeAction(List<ElementData> elements) {
    _searchFocus.unfocus();
    setState(() {
      if (_challenge != null && !_solved) {
        _challenge = null;
        _correct = null;
        _answerNumber = null;
        _message = 'Challenge ended. Keep exploring!';
        return;
      }
      final previous = _challenge;
      var next = 8;
      if (previous != null) {
        final candidates = elements.where((e) => e.number != previous).toList();
        next = candidates[_random.nextInt(candidates.length)].number;
      }
      _challenge = next;
      _solved = false;
      _correct = null;
      _answerNumber = null;
      _located = null;
      _comparing = false;
      _search.clear();
      _query = '';
      _message = 'Tap the matching element on the periodic table.';
    });
  }

  Future<void> _speak(ElementData element) async {
    final fileName = switch (element.name) {
      'Hydrogen' => 'hydrogen.mp3',
      'Oxygen' => 'oxygen.mp3',
      _ => '${element.name}.mp3',
    };
    try {
      if (widget.soundPlayer case final play?) {
        await play(fileName);
      } else {
        await (_player ??= ForegroundAudioPlayer()).play(AssetSource('audio/$fileName'));
      }
    } catch (error) {
      if (mounted) {
        setState(
          () => _message = 'Unable to play ${element.name} audio. Try again.',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Keep the fullscreen canvas fixed while the search keyboard overlays it.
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
                  constraints.maxWidth / 780,
                  constraints.maxHeight / 380,
                );
                final width = constraints.maxWidth / scale;
                final height = constraints.maxHeight / scale;
                return FittedBox(
                  child: SizedBox(
                    key: const ValueKey('explore-artboard'),
                    width: width,
                    height: height,
                    child: FutureBuilder<List<ElementData>>(
                      future: _data,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Unable to load the elements.',
                                  style: TextStyle(color: Colors.white),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      setState(() => _data = _loadData()),
                                  child: const Text('Retry'),
                                ),
                              ],
                            ),
                          );
                        }
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }
                        final elements = snapshot.data!;
                        final panelWidth = _comparing
                            ? (width * 0.45).clamp(340.0, 420.0)
                            : (width * 0.3).clamp(240.0, 300.0);
                        return Stack(
                          children: [
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 0,
                              height: 48,
                              child: _header(context),
                            ),
                            Positioned(
                              left: 12,
                              right: 12,
                              top: 58,
                              height: 36,
                              child: _toolbar(elements),
                            ),
                            Positioned(
                              left: 12,
                              right: panelWidth + 24,
                              top: 102,
                              bottom: 38,
                              child: _table(elements),
                            ),
                            Positioned(
                              right: 12,
                              width: panelWidth,
                              top: 102,
                              bottom: 38,
                              child: _information(elements),
                            ),
                            Positioned(
                              left: 12,
                              right: 12,
                              bottom: 6,
                              height: 26,
                              child: _status(elements),
                            ),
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
  }

  Widget _header(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 3,
          top: 3,
          right: 3,
          height: 44,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF0878D7), width: 1.5),
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF061C55),
                  Color(0xFF06317A),
                  Color(0xFF06194B),
                ],
              ),
              boxShadow: const [
                BoxShadow(color: Color(0xAA006DEB), blurRadius: 6),
              ],
            ),
          ),
        ),
        Positioned(
          left: 60,
          top: 6,
          width: 184,
          height: 37,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0262D2),
                  Color(0xFF0170C7),
                  Colors.transparent,
                ],
              ),
              borderRadius: BorderRadius.horizontal(right: Radius.circular(13)),
            ),
            child: const Padding(
              padding: EdgeInsets.only(left: 12, top: 3),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'EXPLORE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'Tap and discover!',
                      style: TextStyle(color: Colors.white, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 62,
          top: 4,
          width: 76,
          height: 42,
          child: Image.asset(
            'assets/Learn/Picture1_HD.png',
            fit: BoxFit.contain,
            semanticLabel: 'Elemory',
          ),
        ),
        Positioned(
          left: 8,
          top: 6,
          child: _assetButton(
            'Back',
            'assets/Learn/Picture10.png',
            () => Navigator.of(context).pop(),
          ),
        ),
        Positioned(
          right: 8,
          top: 6,
          child: _assetButton(
            'Home',
            'assets/Learn/Picture9.png',
            () => Navigator.of(context).popUntil((route) => route.isFirst),
          ),
        ),
      ],
    );
  }

  Widget _toolbar(List<ElementData> elements) => Row(
    children: [
      Expanded(
        child: TextField(
          key: const ValueKey('explore-search'),
          controller: _search,
          focusNode: _searchFocus,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search name or symbol',
            hintStyle: const TextStyle(color: Colors.white70, fontSize: 13),
            prefixIcon: const Icon(
              Icons.search,
              color: Color(0xFF87F1FF),
              size: 20,
            ),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _search.clear();
                      setState(() {
                        _query = '';
                        _located = null;
                        _message =
                            'Tap any element to discover its properties.';
                      });
                    },
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white70,
                      size: 18,
                    ),
                  ),
            filled: true,
            fillColor: const Color(0xDD06265E),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF26BBE9)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF8DF2FF)),
            ),
          ),
          onChanged: (value) => setState(() {
            _query = value.trim().toLowerCase();
            _located = null;
          }),
          onSubmitted: (_) => _locate(elements),
        ),
      ),
      const SizedBox(width: 8),
      _action('Locate', () => _locate(elements)),
      const SizedBox(width: 8),
      _action(
        _comparing ? 'Done comparing' : 'Compare',
        _toggleCompare,
        active: _comparing,
      ),
      const SizedBox(width: 8),
      _action(
        _challenge == null
            ? 'Challenge'
            : _solved
            ? 'Next challenge'
            : 'Stop challenge',
        () => _challengeAction(elements),
        active: _challenge != null,
      ),
    ],
  );

  Widget _table(List<ElementData> elements) => _panel(
    key: const ValueKey('explore-table'),
    child: LayoutBuilder(
      builder: (context, constraints) {
        final pitch = math.min(
          constraints.maxWidth / 18,
          (constraints.maxHeight - 14) / 9.5,
        );
        return Center(
          child: SizedBox(
            width: pitch * 18,
            height: 14 + pitch * 9.5,
            child: Stack(
              children: [
                for (var column = 0; column < 18; column++)
                  Positioned(
                    left: column * pitch,
                    top: 0,
                    width: pitch - 1.5,
                    height: 11,
                    child: FittedBox(
                      child: Text(
                        '${column + 1}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 9,
                        ),
                      ),
                    ),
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
                        child: _tile(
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
  );

  Widget _tile(ElementData element) {
    final selected = _challenge != null && !_solved
        ? _answerNumber == element.number
        : _comparing
        ? _comparison.contains(element.number)
        : _selected == element.number;
    final match = _matches(element);
    final located = _located == element.number;
    final feedback =
        _challenge != null &&
        _correct != null &&
        _answerNumber == element.number;
    final border = located
        ? const Color(0xFFFFDF58)
        : feedback
        ? (_correct! ? const Color(0xFF77FF9D) : const Color(0xFFFF657E))
        : selected
        ? Colors.white
        : match
        ? const Color(0xFF56EFFF)
        : Colors.transparent;
    return Semantics(
      label: '${element.name}, atomic number ${element.number}',
      selected: selected || located || match,
      button: true,
      child: InkWell(
        key: ValueKey('explore-element-${element.number}'),
        onTap: () => _choose(element),
        borderRadius: BorderRadius.circular(4),
        splashFactory: NoSplash.splashFactory,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        child: Opacity(
          opacity: _query.isNotEmpty && !match && !located ? 0.35 : 1,
          child: ElementTile(
            number: element.number,
            symbol: element.symbol,
            category: element.category,
            selected: selected,
            highlightColor: located || feedback || (!selected && match)
                ? border
                : null,
          ),
        ),
      ),
    );
  }

  Widget _information(List<ElementData> elements) => Column(
    children: [
      SizedBox(
        height: 20,
        child: _fitText(
          _comparing ? 'COMPARE ELEMENTS' : 'ELEMENT DETAILS',
          size: 12,
        ),
      ),
      const SizedBox(height: 4),
      Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_comparing) ...[
              Expanded(child: _comparisonCard(elements, 0)),
              const SizedBox(width: 8),
              Expanded(child: _comparisonCard(elements, 1)),
            ] else
              Expanded(
                child: _elementCard(
                  elements.firstWhere((e) => e.number == _selected),
                ),
              ),
          ],
        ),
      ),
    ],
  );

  Widget _comparisonCard(List<ElementData> elements, int slot) {
    final number = _comparison[slot];
    return _panel(
      key: ValueKey('explore-compare-$slot'),
      active: _activeSlot == slot,
      child: InkWell(
        onTap: () => setState(() {
          _activeSlot = slot;
          if (number != null) _selected = number;
          _message = 'Choose an element for comparison ${slot + 1}.';
        }),
        child: number == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: _fitText(
                    'Tap an element\non the table\nto compare',
                    size: 15,
                  ),
                ),
              )
            : _elementCard(
                elements.firstWhere((e) => e.number == number),
                framed: false,
              ),
      ),
    );
  }

  Widget _elementCard(ElementData element, {bool framed = true}) {
    final content = LayoutBuilder(
      builder: (context, constraints) => FittedBox(
        alignment: Alignment.topCenter,
        fit: BoxFit.contain,
        child: SizedBox(
          width: 200,
          height: 286,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 37,
                  child: _fitText(
                    element.symbol,
                    size: 34,
                    color: const Color(0xFF83EFFF),
                  ),
                ),
                SizedBox(
                  height: 24,
                  child: _fitText(
                    element.name,
                    key: ValueKey('explore-name-${element.number}'),
                    size: 18,
                  ),
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.topLeft,
                    child: SizedBox(
                      width: 180,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _property('Atomic number', '${element.number}'),
                          _property('Atomic mass', element.mass),
                          _property('Category', element.category),
                          _property('State', element.state),
                          _property('Discovered', element.discovered),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  height: 32,
                  child: Center(
                    child: _assetButton(
                      'Play ${element.name} pronunciation',
                      '${_assets}speaker_button.png',
                      () => _speak(element),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    return framed
        ? _panel(key: const ValueKey('explore-details'), child: content)
        : content;
  }

  Widget _property(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label: ',
            style: const TextStyle(color: Color(0xFF83EFFF)),
          ),
          TextSpan(text: value),
        ],
      ),
      style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.25),
    ),
  );

  Widget _status(List<ElementData> elements) {
    final prompt = _challenge == null
        ? ''
        : 'Find ${elements.firstWhere((e) => e.number == _challenge).name}. ';
    final matches = _query.isEmpty
        ? ''
        : '${elements.where(_matches).length} matches. ';
    return Semantics(
      liveRegion: true,
      child: Align(
        alignment: Alignment.centerLeft,
        child: _fitText(
          '$prompt$matches$_message',
          key: const ValueKey('explore-feedback'),
          size: 13,
          color: _correct == null
              ? const Color(0xFFB5F1FF)
              : _correct!
              ? const Color(0xFF8DFFB2)
              : const Color(0xFFFFA5AD),
        ),
      ),
    );
  }

  Widget _fitText(
    String text, {
    Key? key,
    double size = 14,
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
        fontWeight: FontWeight.w600,
      ),
    ),
  );

  Widget _action(String label, VoidCallback onTap, {bool active = false}) =>
      SizedBox(
        width: 112,
        height: 36,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            backgroundColor: active
                ? const Color(0xFF0759A5)
                : const Color(0xDD06265E),
            side: const BorderSide(color: Color(0xFF35CEFF)),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: _fitText(label, size: 13),
        ),
      );

  Widget _assetButton(String label, String assetPath, VoidCallback onTap) =>
      SizedBox.square(
        dimension: 38,
        child: Semantics(
          label: label,
          button: true,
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

  Widget _panel({Key? key, required Widget child, bool active = false}) =>
      Container(
        key: key,
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xF007377C), Color(0xEE041A50)],
          ),
          borderRadius: BorderRadius.circular(13),
          border: Border.all(
            color: active ? const Color(0xFFFFDF58) : const Color(0xFF04BEF4),
            width: 1.5,
          ),
          boxShadow: const [BoxShadow(color: Color(0x6600BFFF), blurRadius: 6)],
        ),
        child: child,
      );
}
