import 'dart:convert';

import 'local_accounts.dart';

import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';

import 'database/database_helper.dart';

const sessionTitles = [
  'Learn the Periodic Table',
  'Atomic Structure of Elements',
  'Periods — The 7 Rows',
  'Discover the 18 Groups',
  'Valence Electrons and Element Arrangement',
  'Element Families and Chemical Properties',
  'Reactivity and Periodic Trends',
  'Connecting Atomic Structure, Groups, Periods, and Reactivity',
];

enum PeriodicTableActivity {
  details('View element details'),
  locate('Locate an element'),
  compare('Compare two elements'),
  challenge('Solve an Explore challenge'),
  place('Place the elements'),
  find('Find the Element'),
  atoms('Atomic Structure game'),
  browse('Explore elements');

  const PeriodicTableActivity(this.label);
  final String label;
}

final profileActivities = [
  [for (final activity in PeriodicTableActivity.values) activity.label],
  [
    'Atomic structure lessons',
    'Explore atoms',
    'Build atoms',
    'Atomic structure quiz',
  ],
  [
    'Period lessons',
    'Compare periods',
    'Place elements by period',
    'Period Finder',
  ],
  [
    'Explore the 18 groups',
    'Read vocabulary',
    'Compare groups',
    'Place elements by group',
    'Guess the Group',
  ],
  [
    'Valence lessons',
    'Compare elements',
    'Build electron shells',
    'Valence Match',
  ],
  ['Family lessons', 'Compare families', 'Sort family cards', 'Family Match'],
  [
    'Reactivity lessons',
    'Compare reactivity',
    'Order elements',
    'React or Not?',
  ],
  [
    'Review lessons',
    'Identify an unknown element',
    'Build an element',
    'Master Challenge',
  ],
];

class StudentHistory {
  StudentHistory(String? name)
    : _key = name == null
          ? null
          : 'studentProgress.v1.${name.trim().toLowerCase()}';

  StudentHistory.forAccount(StudentAccount account)
    : _key = account.legacyName == null
          ? 'studentProgress.account.${account.username}'
          : 'studentProgress.v1.${account.legacyName}';

  final String? _key;
  final _checkpoints = <String, Map<String, dynamic>>{};
  final _best = <String, int>{};
  late final Future<void> ready = _load();
  Future<void> _writes = Future.value();
  Database? _db;
  bool storageUnavailable = false;

  Future<void> _load() async {
    if (_key == null) return;
    try {
      _db = await StudentDatabase.database;
      final rows = await _db!.query(
        'student_progress',
        columns: ['progress'],
        where: 'profile = ?',
        whereArgs: [_key],
      );
      final raw = rows.isEmpty ? null : rows.single['progress'] as String;
      if (raw != null) {
        final values = jsonDecode(raw) as Map<String, dynamic>;
        final saved = values['checkpoints'] as Map<String, dynamic>?;
        if (saved != null) {
          for (final entry in saved.entries) {
            _checkpoints[entry.key] = entry.value as Map<String, dynamic>;
          }
        }
        for (final entry in values.entries) {
          if (entry.value is int) {
            _best[entry.key] = (entry.value as int).clamp(0, 100);
          }
        }
      }
    } catch (_) {
      _db = null;
      storageUnavailable = true;
    }
  }

  int percent(int session, int activity) => _best['$session.$activity'] ?? 0;

  Future<void> recordTableActivity(
    PeriodicTableActivity activity, [
    double fraction = 1,
  ]) => record(1, [fraction], firstActivity: activity.index);

  int completedCount(int session) {
    var count = 0;
    for (var i = 0; i < profileActivities[session - 1].length; i++) {
      if (percent(session, i) == 100) count++;
    }
    return count;
  }

  bool isSessionComplete(int session) =>
      completedCount(session) == profileActivities[session - 1].length;

  bool isSessionUnlocked(int session) =>
      session == 1 ||
      isSessionComplete(session) ||
      List.generate(session - 1, (index) => index + 1)
          .every(isSessionComplete);

  Future<void> record(
    int session,
    List<double> fractions, {
    int firstActivity = 0,
  }) async {
    await ready;
    var changed = false;
    for (var i = 0; i < fractions.length; i++) {
      final value = (fractions[i] * 100).floor().clamp(0, 100);
      final activity = firstActivity + i;
      if (value > percent(session, activity)) {
        _best['$session.$activity'] = value;
        changed = true;
      }
    }
    if (changed) await _persist();
  }

  bool started(int session, int activity) =>
      _best.containsKey('$session.$activity');

  Map<String, dynamic>? checkpoint(String key) => _checkpoints[key];

  void saveCheckpoint(
    String key,
    Map<String, dynamic> data,
    int session,
    Iterable<int> startedActivities,
    List<double> progress,
  ) {
    // Freeze mutable answer lists and drafts before the next user interaction.
    final encoded = jsonEncode(data);
    var changed = encoded != jsonEncode(_checkpoints[key]);
    if (changed) {
      _checkpoints[key] = jsonDecode(encoded) as Map<String, dynamic>;
    }
    for (final index in startedActivities) {
      final id = '$session.$index';
      if (!_best.containsKey(id)) {
        _best[id] = 0;
        changed = true;
      }
    }
    for (var i = 0; i < progress.length; i++) {
      final percentDone = (progress[i] * 100).floor().clamp(0, 100);
      if (percentDone > percent(session, i)) {
        _best['$session.$i'] = percentDone;
        changed = true;
      }
    }
    if (changed) _persist();
  }

  Future<void> get pendingWrites => _writes;

  Future<void> _persist() {
    if (_db == null) return Future.value();
    _writes = _writes.then((_) async {
      try {
        await _db!.insert('student_progress', {
          'profile': _key,
          'progress': jsonEncode({..._best, 'checkpoints': _checkpoints}),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        storageUnavailable = false;
      } catch (_) {
        storageUnavailable = true;
      }
    });
    return _writes;
  }
}

// Activity widgets mount only after this student's saved state is available.
class ProgressScope extends StatelessWidget {
  const ProgressScope({super.key, required this.history, required this.child});
  final StudentHistory history;
  final Widget child;
  static StudentHistory? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<_LoadedProgress>()?.history;

  @override
  Widget build(BuildContext context) => FutureBuilder<void>(
    future: history.ready,
    builder: (_, snapshot) => snapshot.connectionState == ConnectionState.done
        ? _LoadedProgress(history: history, child: child)
        : const Center(child: CircularProgressIndicator()),
  );
}

class _LoadedProgress extends InheritedWidget {
  const _LoadedProgress({required this.history, required super.child});
  final StudentHistory history;
  @override
  bool updateShouldNotify(_LoadedProgress oldWidget) =>
      oldWidget.history != history;
}

mixin SessionTracking<T extends StatefulWidget> on State<T> {
  int get sessionNumber;
  String get checkpointKey => 'session$sessionNumber';
  List<double> get activityProgress => const [];
  Iterable<int> get startedActivities;
  Map<String, dynamic> captureCheckpoint();
  void restoreCheckpoint(Map<String, dynamic> data);
  StudentHistory? _history;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final history = ProgressScope.of(context);
    if (history == _history) return;
    _history = history;
    final data = history?.checkpoint(checkpointKey);
    if (data != null) restoreCheckpoint(data);
    saveProgress();
  }

  void saveProgress() => _history?.saveCheckpoint(
    checkpointKey,
    captureCheckpoint(),
    sessionNumber,
    startedActivities,
    activityProgress,
  );

  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    saveProgress();
  }
}

class StudentProfile extends StatelessWidget {
  const StudentProfile({
    super.key,
    required this.name,
    required this.age,
    required this.history,
  });
  final String? name;
  final String? age;
  final StudentHistory history;

  @override
  Widget build(BuildContext context) {
    final total = profileActivities.expand((activities) => activities).length;
    var done = 0;
    for (var s = 1; s <= sessionTitles.length; s++) {
      done += history.completedCount(s);
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Student profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: const Icon(Icons.person),
            title: Text(name ?? 'Guest'),
            subtitle: Text('Age: ${age ?? 'Not provided'}'),
          ),
          Text(
            'Learning progress',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          Text('$done of $total activities completed'),
          if (history.storageUnavailable)
            const Text(
              'Device storage is unavailable. Progress may only be available during this visit.',
            ),
          for (var s = 0; s < sessionTitles.length; s++)
            ExpansionTile(
              title: Text('Session ${s + 1} · ${sessionTitles[s]}'),
              subtitle: Text(
                '${history.completedCount(s + 1)} of ${profileActivities[s].length} completed',
              ),
              children: [
                for (var a = 0; a < profileActivities[s].length; a++)
                  ListTile(
                    title: Text(profileActivities[s][a]),
                    trailing: Text(switch (history.percent(s + 1, a)) {
                      0 =>
                        history.started(s + 1, a)
                            ? 'In progress'
                            : 'Not started',
                      100 => 'Completed',
                      final p => 'In progress · $p%',
                    }),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
