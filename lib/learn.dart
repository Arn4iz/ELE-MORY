import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'audio_balance.dart';
import 'package:flutter/material.dart';

import 'student_profile.dart';
import 'package:flutter/services.dart';

import 'element_tile.dart';

class LearnScreen extends StatefulWidget {
  const LearnScreen({super.key});

  @override
  State<LearnScreen> createState() => _LearnScreenState();
}

class _LearnScreenState extends State<LearnScreen>
    with SessionTracking<LearnScreen> {
  @override
  int get sessionNumber => 1;
  @override
  String get checkpointKey => 'learn';
  @override
  Iterable<int> get startedActivities => [PeriodicTableActivity.details.index];

  @override
  Map<String, dynamic> captureCheckpoint() => {
    'selectedNumber': _selectedNumber,
  };

  @override
  void restoreCheckpoint(Map<String, dynamic> data) {
    _selectedNumber = data['selectedNumber'];
  }


  static const _assetPath = 'assets/Learn/';
  double _panelWidth = 220;

  late final Future<List<ElementData>> _elements = _loadElements();
  final ForegroundAudioPlayer _audioPlayer = ForegroundAudioPlayer();
  int _selectedNumber = 8;

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _playElementAudio(ElementData element) async {
    final fileName = switch (element.name) {
      'Hydrogen' => 'hydrogen.mp3',
      'Oxygen' => 'oxygen.mp3',
      _ => '${element.name}.mp3',
    };
    try {
      await _audioPlayer.play(AssetSource('audio/$fileName'));
    } catch (error, stackTrace) {
      debugPrint('Audio playback failed: $error\n$stackTrace');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to play ${element.name} audio.')),
      );
    }
  }

  Future<List<ElementData>> _loadElements() async {
    final source = await rootBundle.loadString('${_assetPath}elements.json');
    final records = jsonDecode(source) as List<dynamic>;
    return records
        .map((record) => ElementData.fromJson(record as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF01072E),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0.15, -0.35),
                  radius: 1.15,
                  colors: [
                    Color(0xFF063C91),
                    Color(0xFF03165F),
                    Color(0xFF010526),
                  ],
                ),
              ),
            ),
            Opacity(
              opacity: 0.72,
              child: Image.asset(
                '${_assetPath}Picture3.png',
                key: const ValueKey('learn-background'),
                fit: BoxFit.cover,
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                final widthScale = constraints.maxWidth / 700;
                final heightScale = constraints.maxHeight / 380;
                final scale = widthScale < heightScale
                    ? widthScale
                    : heightScale;
                final width = constraints.maxWidth / scale;
                _panelWidth = (width * 0.29).clamp(220.0, 280.0);
                return FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    key: const ValueKey('learn-artboard'),
                    width: width,
                    height: constraints.maxHeight / scale,
                    child: FutureBuilder<List<ElementData>>(
                      future: _elements,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Center(
                            child: Text(
                              'Unable to load the periodic table.',
                              style: TextStyle(color: Colors.white),
                            ),
                          );
                        }
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF20D9FF),
                            ),
                          );
                        }

                        final elements = snapshot.data!;
                        return Stack(
                          children: [
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 0,
                              height: 56,
                              child: _buildHeader(context),
                            ),
                            _buildLegend(),
                            _buildPeriodicTable(elements),
                            _buildDetails(elements[_selectedNumber - 1]),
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

  Widget _buildHeader(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 3,
          top: 5,
          right: 3,
          height: 48,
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
          right: 60,
          top: 6,
          width: 76,
          height: 46,
          child: Image.asset(
            '${_assetPath}Picture1_HD.png',
            fit: BoxFit.contain,
            semanticLabel: 'Elemory',
          ),
        ),
        Positioned(
          left: 60,
          top: 6,
          width: 183,
          height: 46,
          child: Image.asset(
            '${_assetPath}Picture11.png',
            fit: BoxFit.contain,
            semanticLabel: 'Learn: Interactive Periodic Table',
          ),
        ),
        _headerButton(
          left: 8,
          top: 8,
          size: 43,
          image: 'Picture10.png',
          label: 'Back',
          onTap: () => Navigator.of(context).pop(),
        ),
        _headerButton(
          right: 8,
          top: 8,
          size: 43,
          image: 'Picture9.png',
          label: 'Home',
          onTap: () => Navigator.of(context).popUntil((route) => route.isFirst),
        ),
      ],
    );
  }

  Widget _headerButton({
    double? left,
    double? right,
    required double top,
    required double size,
    required String image,
    required String label,
    required VoidCallback onTap,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      width: size,
      height: size,
      child: Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Image.asset(
              '$_assetPath$image',
              fit: BoxFit.contain,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLegend() {
    const entries = <(Color, String)>[
      (Color(0xFFFF5CA8), 'Alkali Metals'),
      (Color(0xFF86A978), 'Alkaline Earth Metals'),
      (Color(0xFF21B9EF), 'Transition Metals'),
      (Color(0xFFFFD83D), 'Post-Transition Metals'),
      (Color(0xFF5CCDB9), 'Nonmetals'),
      (Color(0xFFA6DA43), 'Halogens'),
      (Color(0xFF22D6AC), 'Metalloids'),
      (Color(0xFFFF69BE), 'Noble Gases'),
      (Color(0xFFFF8E99), 'Lanthanides'),
      (Color(0xFFA66AF5), 'Actinides'),
    ];

    return Positioned(
      left: 12,
      bottom: 8,
      right: _panelWidth + 24,
      height: 54,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            for (var index = 0; index < entries.length; index++)
              Positioned(
                left: (index % 4) * constraints.maxWidth / 4,
                top: (index ~/ 4) * 18,
                width: constraints.maxWidth / 4 - 4,
                height: 18,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      key: ValueKey('legend-dot-$index'),
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: entries[index].$1,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white70, width: 0.7),
                        boxShadow: [
                          BoxShadow(color: entries[index].$1, blurRadius: 4),
                        ],
                      ),
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(
                          entries[index].$2,
                          key: ValueKey('legend-label-$index'),
                          maxLines: 2,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9.5,
                            height: 1.1,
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
    );
  }

  Widget _buildPeriodicTable(List<ElementData> elements) {
    return Positioned(
      left: 12,
      top: 64,
      right: _panelWidth + 24,
      bottom: 70,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final widthPitch = constraints.maxWidth / 18;
          final heightPitch = (constraints.maxHeight - 16) / 9.5;
          final pitch = widthPitch < heightPitch ? widthPitch : heightPitch;
          final tileSize = pitch - 1.5;
          return Center(
            child: SizedBox(
              width: 18 * pitch,
              height: 16 + 9.5 * pitch,
              child: Stack(
                key: const ValueKey('periodic-table'),
                children: [
                  for (var column = 1; column <= 18; column++)
                    Positioned(
                      left: (column - 1) * pitch,
                      top: 0,
                      width: tileSize,
                      height: 12,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '$column',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  for (final element in elements)
                    _buildElementTile(element, pitch),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildElementTile(ElementData element, double pitch) {
    final position = _tablePosition(element.number);
    final left = position.row >= 8
        ? (position.column + 1) * pitch
        : (position.column - 1) * pitch;
    final top = switch (position.row) {
      8 => 16 + 7.5 * pitch,
      9 => 16 + 8.5 * pitch,
      _ => 16 + (position.row - 1) * pitch,
    };
    final selected = element.number == _selectedNumber;

    return Positioned(
      left: left,
      top: top,
      width: pitch - 1.5,
      height: pitch - 1.5,
      child: Semantics(
        button: true,
        selected: selected,
        label: '${element.name}, atomic number ${element.number}',
        child: InkWell(
          key: ValueKey('element-${element.number}'),
          borderRadius: BorderRadius.circular(4),
          splashFactory: NoSplash.splashFactory,
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          onTap: () {
            setState(() => _selectedNumber = element.number);
            ProgressScope.of(context)?.recordTableActivity(PeriodicTableActivity.details);
          },
          child: ElementTile(
            number: element.number,
            symbol: element.symbol,
            category: element.category,
            selected: selected,
          ),
        ),
      ),
    );
  }

  Widget _buildDetails(ElementData element) {
    final color = _categoryColor(element.category);
    return Positioned(
      right: 12,
      top: 64,
      width: _panelWidth,
      bottom: 12,
      child: FittedBox(
        fit: BoxFit.contain,
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 220,
          height: 338,
          child: DecoratedBox(
            key: const ValueKey('learn-details-card'),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              border: Border.all(color: const Color(0xFF04BEF4), width: 1.5),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFF07377C),
                  Color(0xFF062863),
                  Color(0xFF041A50),
                ],
              ),
              boxShadow: const [
                BoxShadow(color: Color(0xAA00BFFF), blurRadius: 8),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 70,
                    child: Row(
                      children: [
                        Container(
                          width: 64,
                          height: 70,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [color.withValues(alpha: 0.85), color],
                            ),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: const Color(0xFF8DF2FF),
                              width: 1.5,
                            ),
                            boxShadow: [BoxShadow(color: color, blurRadius: 7)],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(5),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  height: 16,
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '${element.number}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Center(
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(
                                        element.symbol,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 38,
                                          height: 1,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _displayName(element.name),
                              key: const ValueKey('element-name'),
                              semanticsLabel: element.name,
                              maxLines: 2,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                height: 1.1,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        SizedBox.square(
                          dimension: 32,
                          child: Semantics(
                            label: 'Play ${element.name} pronunciation',
                            button: true,
                            child: InkWell(
                              key: const ValueKey('element-audio-button'),
                              onTap: () => _playElementAudio(element),
                              borderRadius: BorderRadius.circular(16),
                              child: Image.asset(
                                '${_assetPath}Picture14.png',
                                fit: BoxFit.contain,
                                excludeFromSemantics: true,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 116,
                    width: double.infinity,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: 196,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _detailRow('Symbol:', element.symbol),
                            _detailRow('Atomic number:', '${element.number}'),
                            _detailRow('Atomic mass:', element.mass),
                            _detailRow('Category:', element.category),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const SizedBox(
                    height: 1,
                    width: double.infinity,
                    child: ColoredBox(color: Color(0xFF3194D6)),
                  ),
                  const SizedBox(height: 8),
                  const SizedBox(
                    height: 18,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Fun facts:',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: 196,
                        child: Text(
                          _factFor(element),
                          key: const ValueKey('element-facts'),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Flexible(
            flex: 3,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topLeft,
              child: Text(
                label,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            flex: 2,
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  Color _categoryColor(String category) {
    final normalized = category.toLowerCase();
    if (normalized.contains('noble')) return const Color(0xFFFF4FC3);
    if (normalized.contains('halogen')) return const Color(0xFFA6DA43);
    if (normalized == 'nonmetal') return const Color(0xFF07874A);
    if (normalized.contains('lanthanide')) return const Color(0xFFFF8E99);
    if (normalized.contains('actinide')) return const Color(0xFFA66AF5);
    if (normalized.contains('metalloid')) return const Color(0xFF22D6AC);
    if (normalized.contains('alkaline')) return const Color(0xFF86A978);
    if (normalized.contains('alkali')) return const Color(0xFFFF5CA8);
    if (normalized.contains('post-transition')) {
      return const Color(0xFFFFD83D);
    }
    return const Color(0xFF20B8EF);
  }

  String _factFor(ElementData element) {
    if (element.number == 8) {
      return '• Essential for life.\n• Found in air, water, and rocks.';
    }
    final state = element.state.toLowerCase();
    final stateFact = state.startsWith('expected')
        ? 'Expected ${state.split(' ').last}'
        : 'State: $state';
    return '• ${element.name} is a ${element.category.toLowerCase()}.\n'
        '• $stateFact.';
  }

  String _displayName(String name) {
    return switch (name) {
      'Praseodymium' => 'Praseo\ndymium',
      'Protactinium' => 'Protac\ntinium',
      'Rutherfordium' => 'Ruther\nfordium',
      'Darmstadtium' => 'Darm\nstadtium',
      _ => name,
    };
  }

  TablePosition _tablePosition(int number) {
    const periods = <List<int>>[
      [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2],
      [3, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 5, 6, 7, 8, 9, 10],
      [11, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 13, 14, 15, 16, 17, 18],
      [19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36],
      [37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54],
      [55, 56, 0, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86],
      [
        87,
        88,
        0,
        104,
        105,
        106,
        107,
        108,
        109,
        110,
        111,
        112,
        113,
        114,
        115,
        116,
        117,
        118,
      ],
    ];
    for (var row = 0; row < periods.length; row++) {
      final column = periods[row].indexOf(number);
      if (column >= 0) return TablePosition(row + 1, column + 1);
    }
    if (number <= 71) return TablePosition(8, number - 56);
    return TablePosition(9, number - 88);
  }
}

class ElementData {
  const ElementData({
    required this.number,
    required this.symbol,
    required this.name,
    required this.mass,
    required this.category,
    required this.state,
    required this.discovered,
  });

  factory ElementData.fromJson(Map<String, dynamic> json) => ElementData(
    number: json['number'] as int,
    symbol: json['symbol'] as String,
    name: json['name'] as String,
    mass: json['mass'] as String,
    category: json['category'] as String,
    state: json['state'] as String,
    discovered: json['discovered'] as String,
  );

  final int number;
  final String symbol;
  final String name;
  final String mass;
  final String category;
  final String state;
  final String discovered;
}

class TablePosition {
  const TablePosition(this.row, this.column);

  final int row;
  final int column;
}
