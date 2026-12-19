import 'dart:convert';

import 'package:audioplayers/audioplayers.dart';
import 'audio_balance.dart';
import 'package:flutter/material.dart';

import 'student_profile.dart';
import 'package:flutter/services.dart';

import 'periodic_table_layout.dart';
import 'simulation_session.dart';

class SimulateScreen extends StatefulWidget {
  const SimulateScreen({super.key, this.elementsJson, this.soundPlayer});

  @visibleForTesting
  final String? elementsJson;

  @visibleForTesting
  final Future<void> Function(String fileName)? soundPlayer;

  @override
  State<SimulateScreen> createState() => _SimulateScreenState();
}

class _SimulateScreenState extends State<SimulateScreen>
    with SingleTickerProviderStateMixin, SessionTracking<SimulateScreen> {
  @override
  int get sessionNumber => 1;
  @override
  String get checkpointKey => 'simulate';
  @override
  Iterable<int> get startedActivities => [PeriodicTableActivity.place.index];

  @override
  Map<String, dynamic> captureCheckpoint() => {
    'selectedNumber': _selectedNumber,
    'feedbackMessage': _feedbackMessage,
    'round': _latestSession?.captureCheckpoint() ?? _savedRound,
  };

  @override
  void restoreCheckpoint(Map<String, dynamic> data) {
    _selectedNumber = data['selectedNumber'];
    _feedbackMessage = data['feedbackMessage'];
    _savedRound = data['round'];
  }

  Map<String, dynamic>? _savedRound;

  static const _assetPath = 'assets/Learn/';
  static const _cardSize = Size.square(70);
  Size _slotSize = const Size.square(16.5);
  double _layoutScale = 1;
  static const _snapMargin = Offset(12, 7);
  final _artboardKey = GlobalKey();
  final _tableViewportKey = GlobalKey();
  final Map<int, GlobalKey> _sourceKeys = {};
  final Map<int, GlobalKey> _targetKeys = {};
  late final AnimationController _flightController = AnimationController(
    vsync: this,
  )..addStatusListener(_finishFlight);
  ForegroundAudioPlayer? _audioPlayer;
  late final Future<_SimulationData> _data = _loadData();
  int? _selectedNumber;
  int? _draggingNumber;
  int? _hoveredNumber;
  int? _hoveredTarget; // which slot the dragged card is hovering over
  Offset? _lastDragCenter;
  _CardFlight? _flight;
  SimulationSession? _latestSession;
  String? _feedbackMessage;

  @override
  void dispose() {
    _flightController.dispose();
    _audioPlayer?.dispose();
    super.dispose();
  }

  Future<void> _playPlacementSound(bool isCorrect) async {
    final fileName = isCorrect ? 'success.MP3' : 'wrong.MP3';
    try {
      final soundPlayer = widget.soundPlayer;
      if (soundPlayer != null) {
        await soundPlayer(fileName);
      } else {
        await (_audioPlayer ??= ForegroundAudioPlayer()).play(
          AssetSource('audio/$fileName'),
        );
      }
    } catch (error, stackTrace) {
      debugPrint('Simulation audio playback failed: $error\n$stackTrace');
    }
  }

  Future<_SimulationData> _loadData() async {
    final source =
        widget.elementsJson ??
        await rootBundle.loadString('${_assetPath}elements.json');
    final records = jsonDecode(source) as List<dynamic>;
    final elements = records
        .map(
          (record) =>
              _SimulationElement.fromJson(record as Map<String, dynamic>),
        )
        .toList(growable: false);
    if (elements.length != 118) {
      throw const FormatException('Expected 118 periodic-table elements.');
    }
    final data = _SimulationData(elements);
    if (_savedRound case final round?) data.session.restoreCheckpoint(round);
    _latestSession = data.session;
    return data;
  }

  void _placeElement(
    SimulationSession session,
    int elementNumber,
    int targetNumber,
  ) {
    final result = session.place(elementNumber, targetNumber);
    if (result == PlacementResult.rejected) return;
    setState(() {
      _selectedNumber = null;
      _feedbackMessage = switch (result) {
        PlacementResult.pending => null,
        PlacementResult.advanced => 'Correct! The next set is ready.',
        PlacementResult.restarted =>
          'One or more answers were incorrect. Try this set again.',
        PlacementResult.complete => 'Excellent! All 118 elements are in place.',
        PlacementResult.rejected => null,
      };
    });
    ProgressScope.of(context)?.recordTableActivity(
      PeriodicTableActivity.place,
      session.lockedCount / session.totalElements,
    );
    // Play a sound only after all boxes in the round are filled.
    if (result == PlacementResult.advanced ||
        result == PlacementResult.complete ||
        result == PlacementResult.restarted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _playPlacementSound(result != PlacementResult.restarted);
      });
    }
  }

  RenderBox? _boxFor(GlobalKey? key) {
    final renderObject = key?.currentContext?.findRenderObject();
    return renderObject is RenderBox && renderObject.hasSize
        ? renderObject
        : null;
  }

  /// Returns the current-round target number whose slot is nearest to
  /// [globalCenter], or null if none is within snap range.
  int? _nearestTarget(SimulationSession session, Offset globalCenter) {
    for (final number in session.currentNumbers) {
      if (session.currentPlacements.containsKey(number)) continue;
      if (_isNearTarget(number, globalCenter)) return number;
    }
    return null;
  }

  bool _isNearTarget(int number, Offset globalCenter) {
    final viewport = _boxFor(_tableViewportKey);
    if (viewport == null ||
        !(Offset.zero & viewport.size).contains(
          viewport.globalToLocal(globalCenter),
        )) {
      return false;
    }
    final target = _boxFor(_targetKeys[number]);
    if (target == null) return false;
    final local = target.globalToLocal(globalCenter);
    final inSnapRange =
        (local.dx - target.size.width / 2).abs() <=
            target.size.width / 2 + _snapMargin.dx &&
        (local.dy - target.size.height / 2).abs() <=
            target.size.height / 2 + _snapMargin.dy;
    if (!inSnapRange) return false;
    for (final entry in _targetKeys.entries) {
      if (entry.key == number) continue;
      final other = _boxFor(entry.value);
      if (other == null) continue;
      final point = other.globalToLocal(globalCenter);
      if (point.dx >= 0 &&
          point.dx <= other.size.width &&
          point.dy >= 0 &&
          point.dy <= other.size.height) {
        return false;
      }
    }
    return true;
  }

  void _onCardDragStarted(int number) {
    setState(() {
      _draggingNumber = number;
      _hoveredNumber = null;
    });
    _lastDragCenter = null;
  }

  void _onCardDragUpdate(int number, DragUpdateDetails details) {
    if (_draggingNumber != number || _flight != null) return;
    _lastDragCenter = details.globalPosition;
    final session = _latestSession;
    final hovered = session != null
        ? _nearestTarget(session, details.globalPosition)
        : null;
    if (hovered != _hoveredTarget) {
      setState(() {
        _hoveredTarget = hovered;
        _hoveredNumber = hovered;
      });
    }
  }

  void _onCardDragEnd(
    _SimulationData data,
    int number,
    DraggableDetails details,
  ) {
    if (_draggingNumber != number || _flight != null) return;
    final artboard = _boxFor(_artboardKey);
    final source = _boxFor(_sourceKeys[number]);
    final session = data.session;
    final globalCenter =
        _lastDragCenter ??
        details.offset + _cardSize.center(Offset.zero) * _layoutScale;
    // Find any available current-round target slot near the drop point.
    final targetNumber =
        (session.currentNumbers.contains(number) &&
            !session.currentPlacements.containsValue(number))
        ? _nearestTarget(session, globalCenter)
        : null;
    final canPlace = targetNumber != null;
    final targetBox = canPlace ? _boxFor(_targetKeys[targetNumber]) : null;
    _draggingNumber = null;
    _lastDragCenter = null;
    _hoveredTarget = null;
    if (artboard == null || source == null) {
      setState(() => _hoveredNumber = null);
      return;
    }
    final destination = (canPlace && targetBox != null) ? targetBox : source;
    final destinationCenter = destination.localToGlobal(
      destination.size.center(Offset.zero),
    );
    setState(() {
      _hoveredNumber = null;
      _flight = _CardFlight(
        number: number,
        targetNumber: targetNumber ?? number,
        session: session,
        from: artboard.globalToLocal(globalCenter),
        to: artboard.globalToLocal(destinationCenter),
        accepted: canPlace,
      );
    });
    _flightController.duration = Duration(milliseconds: canPlace ? 180 : 230);
    _flightController.forward(from: 0);
  }

  void _finishFlight(AnimationStatus status) {
    if (status != AnimationStatus.completed || !mounted) return;
    final flight = _flight;
    if (flight == null) return;
    setState(() => _flight = null);
    if (flight.accepted) {
      _placeElement(flight.session, flight.number, flight.targetNumber);
    }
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
                fit: BoxFit.cover,
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                // Keep text and controls proportional while letting the table
                // fill the remaining space on every landscape aspect ratio.
                final widthScale = constraints.maxWidth / 630;
                final heightScale = constraints.maxHeight / 380;
                _layoutScale = widthScale < heightScale
                    ? widthScale
                    : heightScale;
                return FittedBox(
                  fit: BoxFit.contain,
                  child: SizedBox(
                    key: const ValueKey('simulate-artboard'),
                    width: constraints.maxWidth / _layoutScale,
                    height: constraints.maxHeight / _layoutScale,
                    child: FutureBuilder<_SimulationData>(
                      future: _data,
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Center(
                            child: Text(
                              'Unable to load the elements.',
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
                        final data = snapshot.data!;
                        _latestSession = data.session;
                        return Stack(
                          key: _artboardKey,
                          children: [
                            Positioned(
                              left: 0,
                              right: 0,
                              top: 0,
                              height: 48,
                              child: _buildHeader(context),
                            ),
                            _buildInstruction(data.session),
                            _buildTable(data),
                            _buildCards(data),
                            _buildFooter(data.session),
                            if (_flight != null) _buildFlight(data),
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
                      'SIMULATE',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        height: 1.1,
                      ),
                    ),
                    Text(
                      'Drag and Drop',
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
            '${_assetPath}Picture1_HD.png',
            fit: BoxFit.contain,
            semanticLabel: 'Elemory',
          ),
        ),
        _headerButton(
          left: 8,
          top: 6,
          size: 38,
          image: 'Picture10.png',
          label: 'Back',
          onTap: () => Navigator.of(context).pop(),
        ),
        _headerButton(
          right: 8,
          top: 6,
          size: 38,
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

  Widget _buildInstruction(SimulationSession session) {
    final round = session.isComplete
        ? session.totalRounds
        : session.roundIndex + 1;
    return Positioned(
      left: 16,
      top: 49,
      right: 16,
      height: 25,
      child: Row(
        children: [
          Expanded(
            child: Text(
              _feedbackMessage ?? 'Drag the element cards to their correct position on the periodic table.',
              maxLines: 2,
              style: TextStyle(
                color: _feedbackMessage == null
                    ? Colors.white
                    : const Color(0xFFFFE777),
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            'Round $round/${session.totalRounds}  ·  '
            '${session.lockedCount}/${session.totalElements}',
            key: const ValueKey('simulate-progress'),
            style: const TextStyle(
              color: Color(0xFFB5F1FF),
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCards(_SimulationData data) {
    final session = data.session;
    return Positioned(
      left: 24,
      top: 77,
      right: 24,
      bottom: 40,
      child: session.isComplete
          ? const Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 70,
                child: Text(
                  'All 118 elements completed!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF8AFAE6),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
          : Stack(
              children: [
                for (final (index, number) in session.currentNumbers.indexed)
                  // Skip elements that have already been placed in a box.
                  // Keep a blank slot only while the flight animation runs.
                  if (_flight?.number == number ||
                      !session.currentPlacements.containsValue(number))
                    Builder(
                      builder: (context) {
                        final element = data.byNumber[number]!;
                        return Align(
                          alignment: Alignment(
                            index < 2 ? -1 : 1,
                            index.isEven ? -0.55 : 0.55,
                          ),
                          child: SizedBox(
                            key: _sourceKeys.putIfAbsent(number, GlobalKey.new),
                            width: _cardSize.width,
                            height: _cardSize.height,
                            child: _flight?.number == number
                                ? const SizedBox.shrink()
                                : Draggable<int>(
                                    key: ValueKey('simulate-card-$number'),
                                    data: number,
                                    dragAnchorStrategy: (_, _, _) =>
                                        _cardSize.center(Offset.zero) *
                                        _layoutScale,
                                    maxSimultaneousDrags:
                                        _flight == null &&
                                            _draggingNumber == null
                                        ? 1
                                        : 0,
                                    onDragStarted: () =>
                                        _onCardDragStarted(number),
                                    onDragUpdate: (details) =>
                                        _onCardDragUpdate(number, details),
                                    onDragEnd: (details) =>
                                        _onCardDragEnd(data, number, details),
                                    feedback: Material(
                                      color: Colors.transparent,
                                      child: SizedBox(
                                        width: _cardSize.width * _layoutScale,
                                        height: _cardSize.height * _layoutScale,
                                        child: FittedBox(
                                          child: SizedBox(
                                            width: _cardSize.width,
                                            height: _cardSize.height,
                                            child: _buildElementCard(element),
                                          ),
                                        ),
                                      ),
                                    ),
                                    childWhenDragging: _buildElementCard(
                                      element,
                                    ),
                                    child: GestureDetector(
                                      onTap: () => setState(
                                        () => _selectedNumber = number,
                                      ),
                                      child: _buildElementCard(element),
                                    ),
                                  ),
                          ),
                        );
                      },
                    ),
              ],
            ),
    );
  }

  Widget _buildFlight(_SimulationData data) {
    final flight = _flight!;
    final element = data.byNumber[flight.number]!;
    return AnimatedBuilder(
      animation: _flightController,
      builder: (context, child) {
        final progress = Curves.easeOutCubic.transform(_flightController.value);
        final center = Offset.lerp(flight.from, flight.to, progress)!;
        final size = flight.accepted
            ? Size.lerp(_cardSize, _slotSize, progress)!
            : _cardSize;
        return Positioned(
          key: ValueKey('simulate-flight-${flight.number}'),
          left: center.dx - size.width / 2,
          top: center.dy - size.height / 2,
          width: size.width,
          height: size.height,
          child: IgnorePointer(
            child: FittedBox(
              fit: BoxFit.fill,
              child: SizedBox(
                width: _cardSize.width,
                height: _cardSize.height,
                child: child,
              ),
            ),
          ),
        );
      },
      child: _buildElementCard(element),
    );
  }

  Widget _buildPlacedSource(_SimulationElement element) {
    return Semantics(
      key: ValueKey('simulate-source-placed-${element.number}'),
      label: '${element.name} placed',
      child: _buildElementCard(element),
    );
  }

  Widget _buildElementCard(_SimulationElement element) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: _selectedNumber == element.number
              ? Colors.white
              : element.color.withValues(alpha: 0.95),
          width: _selectedNumber == element.number ? 2.5 : 1.5,
        ),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [element.color, element.color.withValues(alpha: 0.6)],
        ),
        boxShadow: [BoxShadow(color: element.color, blurRadius: 8)],
      ),
      child: Stack(
        children: [
          Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    element.symbol,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      height: 1,
                      fontWeight: FontWeight.w900,
                      shadows: [
                        Shadow(color: Color(0xFF002153), blurRadius: 3),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: _cardSize.width - 8,
                    height: 15,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        element.name,
                        maxLines: 1,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          height: 1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTable(_SimulationData data) {
    return Positioned(
      left: 16,
      top: 77,
      right: 16,
      bottom: 40,
      child: Container(
        key: const ValueKey('simulate-table'),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: const Color(0xFF05B9ED), width: 1.4),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xE6063071), Color(0xEE061C52)],
          ),
          boxShadow: const [BoxShadow(color: Color(0xAA00BFFF), blurRadius: 8)],
        ),
        child: Padding(
          // Reserve the side gutters for two cards on each side, giving the
          // square table cells the full height previously used by the card row.
          padding: const EdgeInsets.symmetric(horizontal: 88, vertical: 6),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const gap = 2.0;
              // Use the largest square cells that keep all nine rows visible.
              final widthPitch = (constraints.maxWidth + gap) / 18;
              final heightPitch = (constraints.maxHeight + gap) / 9.5;
              final pitch = widthPitch < heightPitch ? widthPitch : heightPitch;
              _slotSize = Size.square(pitch - gap);
              return Center(
                key: _tableViewportKey,
                child: SizedBox(
                  width: 18 * pitch - gap,
                  height: 9.5 * pitch - gap,
                  child: Stack(
                    children: [
                      for (var row = 0; row < 9; row++)
                        for (var column = 0; column < 18; column++)
                          if (PeriodicTableLayout.atomicNumberAt(row, column) !=
                              null)
                            Positioned(
                              left: column * pitch,
                              top: (row < 7 ? row : row + 0.5) * pitch,
                              width: _slotSize.width,
                              height: _slotSize.height,
                              child: _buildSlot(data, row, column),
                            ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSlot(_SimulationData data, int row, int column) {
    final session = data.session;
    final targetNumber = PeriodicTableLayout.atomicNumberAt(row, column)!;
    final isCurrentTarget = session.currentNumbers.contains(targetNumber);
    final placedNumber =
        session.currentPlacements[targetNumber] ??
        session.lockedPlacements[targetNumber];
    final placedElement = placedNumber == null
        ? null
        : data.byNumber[placedNumber];
    final showHint = isCurrentTarget && placedElement == null;
    // Tap-to-place: the selected card can go into any available current slot.
    final canTapPlace =
        showHint &&
        _selectedNumber != null &&
        session.currentNumbers.contains(_selectedNumber) &&
        !session.currentPlacements.containsValue(_selectedNumber) &&
        _flight == null;
    return DragTarget<int>(
      key: isCurrentTarget
          ? ValueKey('simulate-target-$targetNumber')
          : ValueKey('simulate-slot-$row-$column'),
      onWillAcceptWithDetails: (details) =>
          showHint &&
          session.currentNumbers.contains(details.data) &&
          !session.currentPlacements.containsValue(details.data),
      onAcceptWithDetails: (_) {},
      builder: (context, candidateData, rejectedData) {
        final isHovering =
            candidateData.isNotEmpty || _hoveredNumber == targetNumber;
        return SizedBox(
          key: _targetKeys.putIfAbsent(targetNumber, GlobalKey.new),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: !canTapPlace
                ? null
                : () => _placeElement(session, _selectedNumber!, targetNumber),
            child: Container(
              key: showHint ? ValueKey('simulate-hint-$targetNumber') : null,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                border: Border.all(
                  color: isHovering
                      ? const Color(0xFFB5F8FF)
                      : showHint
                      ? const Color(0xFF24CEFF)
                      : const Color(0x884D9DCE),
                  width: isHovering || showHint ? 1.4 : 0.7,
                ),
                color: isHovering
                    ? const Color(0x88077EC7)
                    : showHint
                    ? null
                    : const Color(0x220C72B5),
                gradient: showHint && !isHovering
                    ? const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF159AD0), Color(0xFF0869AA)],
                      )
                    : null,
                boxShadow: !showHint
                    ? null
                    : [
                        BoxShadow(
                          color: isHovering
                              ? const Color(0xDD8BEFFF)
                              : const Color(0xD000BFFF),
                          blurRadius: isHovering ? 15 : 9,
                          spreadRadius: isHovering ? 2 : 0.8,
                        ),
                      ],
              ),
              child: placedElement == null
                  ? showHint
                        ? Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                '$targetNumber',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  height: 1,
                                  fontWeight: FontWeight.w800,
                                  shadows: [
                                    Shadow(
                                      color: Color(0xFF003B71),
                                      blurRadius: 3,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : null
                  : Container(
                      key: ValueKey('simulate-placed-${placedElement.number}'),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(3),
                        color: placedElement.color,
                        boxShadow: [
                          BoxShadow(color: placedElement.color, blurRadius: 4),
                        ],
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            placedElement.symbol,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              height: 1,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFooter(SimulationSession session) {
    return Positioned(
      left: 16,
      bottom: 4,
      right: 16,
      height: 32,
      child: Row(
        children: [
          const Icon(
            Icons.lightbulb_outline,
            color: Color(0xFFFFD83D),
            size: 30,
          ),
          const SizedBox(width: 9),
          const Expanded(
            child: Text(
              'Tip: Element symbols are used to show their position in the periodic table.',
              style: TextStyle(color: Colors.white, fontSize: 10, height: 1.25),
            ),
          ),
          Semantics(
            button: true,
            label: 'Reset simulation',
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: const ValueKey('simulate-reset'),
                borderRadius: BorderRadius.circular(20),
                onTap: () => setState(() {
                  _flightController.stop();
                  _flight = null;
                  _draggingNumber = null;
                  _hoveredNumber = null;
                  _lastDragCenter = null;
                  session.reset();
                  _selectedNumber = null;
                  _feedbackMessage = null;
                }),
                child: Container(
                  width: 102,
                  height: 32,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFF18D4FF)),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0059BF), Color(0xFF003B97)],
                    ),
                    boxShadow: const [
                      BoxShadow(color: Color(0x9900AFFF), blurRadius: 7),
                    ],
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.restart_alt, color: Colors.white, size: 18),
                      SizedBox(width: 5),
                      Text(
                        'Reset',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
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
    );
  }
}

class _CardFlight {
  const _CardFlight({
    required this.number,
    required this.targetNumber,
    required this.session,
    required this.from,
    required this.to,
    required this.accepted,
  });

  final int number;
  final int targetNumber;
  final SimulationSession session;
  final Offset from;
  final Offset to;
  final bool accepted;
}

class _SimulationElement {
  const _SimulationElement(this.number, this.symbol, this.name, this.color);

  factory _SimulationElement.fromJson(Map<String, dynamic> json) {
    final number = json['number'] as int;
    final category = (json['category'] as String).toLowerCase();
    return _SimulationElement(
      number,
      json['symbol'] as String,
      json['name'] as String,
      _colorFor(number, category),
    );
  }

  static Color _colorFor(int number, String category) {
    if (number == 11) return const Color(0xFFBD32E9);
    if (number == 17) return const Color(0xFFF5CB30);
    if (number == 26) return const Color(0xFF1EAFF1);
    if (number == 79) return const Color(0xFFF4B920);
    if (number == 1) return const Color(0xFF20BFF2);
    if (number == 8 || number == 16) return const Color(0xFFF5D340);
    if (category.contains('noble gas')) return const Color(0xFFF078B9);
    if (category.contains('halogen')) return const Color(0xFFF9CC40);
    if (category.contains('lanthanide') || category.contains('actinide')) {
      return const Color(0xFFB776EB);
    }
    if (category.contains('alkaline')) return const Color(0xFFF08DC7);
    if (category.contains('alkali')) return const Color(0xFFEC64D5);
    if (category.contains('transition metal') &&
        !category.contains('post-transition')) {
      return const Color(0xFF29B9F2);
    }
    return const Color(0xFF26D3AD);
  }

  final int number;
  final String symbol;
  final String name;
  final Color color;
}

class _SimulationData {
  _SimulationData(this.elements)
    : byNumber = {for (final element in elements) element.number: element},
      session = SimulationSession(elements.map((element) => element.number));

  final List<_SimulationElement> elements;
  final Map<int, _SimulationElement> byNumber;
  final SimulationSession session;
}
