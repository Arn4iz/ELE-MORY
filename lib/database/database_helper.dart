import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'database_native.dart' if (dart.library.js_interop) 'database_web.dart';

class StudentDatabase {
  static Future<Database>? _opening;
  static Database? _database;
  static Future<Database> get database async =>
      _database ?? await (_opening ??= _open());

  @visibleForTesting
  static Future<(DatabaseFactory, String)> Function() locate =
      studentDatabaseLocation;

  @visibleForTesting
  static Future<void> close() async {
    final db = _database ?? await _opening;
    _database = null;
    _opening = null;
    await db?.close();
  }

  static Future<Database> _open() async {
    try {
      final (factory, path) = await locate();
      return _database = await factory.openDatabase(
        path,
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, _) async {
            await db.execute('''CREATE TABLE student_accounts (
            username TEXT PRIMARY KEY NOT NULL, name TEXT NOT NULL,
            age TEXT NOT NULL, passwordHash TEXT NOT NULL, legacyName TEXT UNIQUE
          )''');
            await db.execute('''CREATE TABLE student_progress (
            profile TEXT PRIMARY KEY NOT NULL, progress TEXT NOT NULL
          )''');
            // sqflite commits the schema and the legacy import in one transaction.
            final prefs = await SharedPreferences.getInstance();
            const accounts = 'studentAccount.v1.';
            for (final key in prefs.getKeys()) {
              if (key.startsWith(accounts)) {
                final account =
                    jsonDecode(prefs.getString(key)!) as Map<String, dynamic>;
                await db.insert('student_accounts', {
                  'username': key.substring(accounts.length),
                  for (final field in [
                    'name',
                    'age',
                    'passwordHash',
                    'legacyName',
                  ])
                    field: account[field],
                });
              } else if (key.startsWith('studentProgress.v1.') ||
                  key.startsWith('studentProgress.account.')) {
                await db.insert('student_progress', {
                  'profile': key,
                  'progress': prefs.getString(key)!,
                });
              }
            }
          },
        ),
      );
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }
}
