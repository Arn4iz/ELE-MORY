import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;

Future<(DatabaseFactory, String)> studentDatabaseLocation() async {
  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    final directory = await getApplicationSupportDirectory();
    return (databaseFactoryFfi, p.join(directory.path, 'elemory.db'));
  }
  return (databaseFactory, p.join(await getDatabasesPath(), 'elemory.db'));
}
