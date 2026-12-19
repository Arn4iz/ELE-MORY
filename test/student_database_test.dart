import 'dart:convert';
import 'dart:io';

import 'package:bcrypt/bcrypt.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/database/database_helper.dart';
import 'package:myapp/local_accounts.dart';
import 'package:myapp/student_profile.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  test(
    'existing accounts and checkpoints survive migration and reopening',
    () async {
      final directory = await Directory.systemTemp.createTemp('elemory_test_');
      final previous = StudentDatabase.locate;
      StudentDatabase.locate = () async =>
          (databaseFactoryFfiNoIsolate, p.join(directory.path, 'elemory.db'));
      addTearDown(() async {
        await StudentDatabase.close();
        StudentDatabase.locate = previous;
        await directory.delete(recursive: true);
      });
      SharedPreferences.setMockInitialValues({
        'studentAccount.v1.alex': jsonEncode({
          'name': 'Alex',
          'age': '13',
          'legacyName': null,
          'passwordHash': BCrypt.hashpw(
            'school-password',
            BCrypt.gensalt(logRounds: 4),
          ),
        }),
        'studentProgress.account.alex':
            '{"2.0":75,"checkpoints":{"session2":{"lesson":3}}}',
      });
      final account = await LocalAccounts.login('Alex', 'school-password');
      final history = StudentHistory.forAccount(account);
      await history.ready;
      expect(history.percent(2, 0), 75);
      expect(history.checkpoint('session2'), {'lesson': 3});
      await history.record(2, [1]);
      await StudentDatabase.close();
      SharedPreferences.setMockInitialValues({});
      final reopened = StudentHistory.forAccount(
        await LocalAccounts.login('alex', 'school-password'),
      );
      await reopened.ready;
      expect(reopened.percent(2, 0), 100);
      expect(reopened.checkpoint('session2'), {'lesson': 3});
    },
  );
}
