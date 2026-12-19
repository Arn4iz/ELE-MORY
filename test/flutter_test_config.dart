import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:myapp/database/database_helper.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  sqfliteFfiInit();
  StudentDatabase.locate = () async =>
      (databaseFactoryFfiNoIsolate, inMemoryDatabasePath);
  tearDown(StudentDatabase.close);
  await testMain();
}
