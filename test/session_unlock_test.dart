import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/local_accounts.dart';
import 'package:myapp/student_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  const account = StudentAccount('alex.one', 'Alex', '13', null);

  test(
    'every task must reach 100 percent before the next session unlocks',
    () async {
      final history = StudentHistory.forAccount(account);
      await history.ready;
      expect(history.isSessionUnlocked(1), isTrue);
      for (var session = 1; session < 8; session++) {
        final progress = List<double>.filled(
          profileActivities[session - 1].length,
          1,
        );
        progress[progress.length - 1] = 0.99;
        await history.record(session, progress);
        expect(history.isSessionUnlocked(session + 1), isFalse);
        progress[progress.length - 1] = 1;
        await history.record(session, progress);
        expect(history.isSessionUnlocked(session + 1), isTrue);
        if (session < 7) {
          expect(history.isSessionUnlocked(session + 2), isFalse);
        }
      }
    },
  );

  test(
    'unlocks survive reloads and retries and are isolated by account',
    () async {
      final history = StudentHistory.forAccount(account);
      await history.record(1, List.filled(profileActivities[0].length, 1));
      history.saveCheckpoint(
        'session2',
        {'activity': 'learn'},
        2,
        [0],
        List.filled(profileActivities[1].length, 1),
      );
      await history.pendingWrites;
      await history.record(1, List.filled(profileActivities[0].length, 0));

      final returning = StudentHistory.forAccount(account);
      final other = StudentHistory.forAccount(
        const StudentAccount('alex.two', 'Alex', '13', null),
      );
      await Future.wait([returning.ready, other.ready]);
      expect(returning.isSessionUnlocked(2), isTrue);
      expect(returning.isSessionUnlocked(3), isTrue);
      expect(returning.isSessionUnlocked(4), isFalse);
      expect(other.isSessionUnlocked(2), isFalse);
      expect(other.isSessionUnlocked(1), isTrue);
    },
  );

  test(
    'existing completed sessions stay unlocked when older data is loaded',
    () async {
      final history = StudentHistory.forAccount(account);
      await history.record(4, List.filled(profileActivities[3].length, 1));
      final returning = StudentHistory.forAccount(account);
      await returning.ready;
      expect(returning.isSessionUnlocked(4), isTrue);
      expect(returning.isSessionUnlocked(5), isFalse);
    },
  );
}
