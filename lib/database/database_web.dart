import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:sqflite/sqflite.dart';

Future<(DatabaseFactory, String)> studentDatabaseLocation() async =>
    (databaseFactoryFfiWeb, 'elemory.db');
