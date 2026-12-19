import 'dart:convert';

import 'package:bcrypt/bcrypt.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import 'database/database_helper.dart';

class StudentAccount {
  const StudentAccount(this.username, this.name, this.age, this.legacyName);
  final String username;
  final String name;
  final String age;
  final String? legacyName;
}

class AccountError implements Exception {
  const AccountError(this.message);
  final String message;
}

String _hashPassword(String password) =>
    BCrypt.hashpw(password, BCrypt.gensalt(logRounds: 12));

bool _matchesPassword((String, String) input) =>
    BCrypt.checkpw(input.$1, input.$2);

class LocalAccounts {
  static String normalize(String username) => username.trim().toLowerCase();
  static bool validUsername(String username) =>
      RegExp(r'^[a-z0-9_.-]{3,32}$').hasMatch(normalize(username));

  static Future<bool> _unclaimed(DatabaseExecutor db, String legacy) async {
    final rows = await db.rawQuery(
      'SELECT 1 FROM student_progress WHERE profile = ? AND NOT EXISTS '
      '(SELECT 1 FROM student_accounts WHERE legacyName = ?)',
      ['studentProgress.v1.$legacy', legacy],
    );
    return rows.isNotEmpty;
  }

  static Future<bool> hasLegacyProgress(String name) async =>
      _unclaimed(await StudentDatabase.database, normalize(name));

  static Future<StudentAccount> register({
    required String username,
    required String password,
    required String name,
    required String age,
    required bool keepLegacyProgress,
  }) async {
    final id = normalize(username);
    if (!validUsername(id)) {
      throw const AccountError(
        'Use 3–32 letters, numbers, dots, dashes or underscores.',
      );
    }
    if (password.length < 8 || utf8.encode(password).length > 72) {
      throw const AccountError(
        'Use at least 8 characters and at most 72 bytes for the password.',
      );
    }
    final db = await StudentDatabase.database;
    final hash = await compute(_hashPassword, password);
    final legacy = keepLegacyProgress ? normalize(name) : null;
    await db.transaction((txn) async {
      final existing = await txn.query(
        'student_accounts',
        columns: ['username'],
        where: 'username = ?',
        whereArgs: [id],
      );
      if (existing.isNotEmpty) {
        throw const AccountError(
          'That username is already registered on this device.',
        );
      }
      if (legacy != null && !await _unclaimed(txn, legacy)) {
        throw const AccountError(
          'That earlier profile has already been linked.',
        );
      }
      await txn.insert('student_accounts', {
        'username': id,
        'name': name,
        'age': age,
        'passwordHash': hash,
        'legacyName': legacy,
      });
    });
    return StudentAccount(id, name, age, legacy);
  }

  static Future<StudentAccount> login(String username, String password) async {
    final id = normalize(username);
    final db = await StudentDatabase.database;
    final rows = await db.query(
      'student_accounts',
      where: 'username = ?',
      whereArgs: [id],
    );
    if (rows.isEmpty || utf8.encode(password).length > 72) {
      throw const AccountError('Incorrect username or password.');
    }
    final record = rows.single;
    if (!await compute(_matchesPassword, (
      password,
      record['passwordHash'] as String,
    ))) {
      throw const AccountError('Incorrect username or password.');
    }
    return StudentAccount(
      id,
      record['name'] as String,
      record['age'] as String,
      record['legacyName'] as String?,
    );
  }
}
