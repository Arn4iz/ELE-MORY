enum PlacementResult { rejected, pending, advanced, restarted, complete }

/// Tracks four-card rounds while keeping completed rounds on the table.
class SimulationSession {
  SimulationSession(Iterable<int> atomicNumbers) {
    final sorted = atomicNumbers.toList()..sort();
    assert(sorted.length == sorted.toSet().length);
    const firstRound = [11, 17, 26, 79];
    _sequence = [
      ...firstRound.where(sorted.contains),
      ...sorted.where((number) => !firstRound.contains(number)),
    ];
  }

  late final List<int> _sequence;
  final Map<int, int> lockedPlacements = <int, int>{};
  final Map<int, int> currentPlacements = <int, int>{};
  int roundIndex = 0;

  Map<String, dynamic> captureCheckpoint() => {
    'roundIndex': roundIndex,
    'lockedPlacements': [
      for (final entry in lockedPlacements.entries) [entry.key, entry.value],
    ],
    'currentPlacements': [
      for (final entry in currentPlacements.entries) [entry.key, entry.value],
    ],
  };

  void restoreCheckpoint(Map<String, dynamic> data) {
    roundIndex = data['roundIndex'];
    lockedPlacements
      ..clear()
      ..addEntries([
        for (final pair in data['lockedPlacements'])
          MapEntry(pair[0] as int, pair[1] as int),
      ]);
    currentPlacements
      ..clear()
      ..addEntries([
        for (final pair in data['currentPlacements'])
          MapEntry(pair[0] as int, pair[1] as int),
      ]);
  }

  int get totalElements => _sequence.length;
  int get totalRounds => (_sequence.length + 3) ~/ 4;
  int get lockedCount => lockedPlacements.length;
  bool get isComplete => roundIndex >= totalRounds;

  List<int> get currentNumbers {
    if (isComplete) return const [];
    final start = roundIndex * 4;
    final end = start + 4 < _sequence.length ? start + 4 : _sequence.length;
    return _sequence.sublist(start, end);
  }

  PlacementResult place(int elementNumber, int targetNumber) {
    if (isComplete ||
        !currentNumbers.contains(elementNumber) ||
        !currentNumbers.contains(targetNumber) ||
        currentPlacements.containsKey(targetNumber) ||
        currentPlacements.containsValue(elementNumber)) {
      return PlacementResult.rejected;
    }
    // Any current-round element may be placed in any current-round slot.

    currentPlacements[targetNumber] = elementNumber;
    if (currentPlacements.length < currentNumbers.length) {
      return PlacementResult.pending;
    }

    if (currentPlacements.entries.any((entry) => entry.key != entry.value)) {
      currentPlacements.clear();
      return PlacementResult.restarted;
    }

    lockedPlacements.addAll(currentPlacements);
    currentPlacements.clear();
    roundIndex++;
    return isComplete ? PlacementResult.complete : PlacementResult.advanced;
  }

  void reset() {
    lockedPlacements.clear();
    currentPlacements.clear();
    roundIndex = 0;
  }
}
