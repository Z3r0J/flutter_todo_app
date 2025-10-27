import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';
import 'package:flutter/foundation.dart';
import 'dart:io';

class AppDatabase {
  static final AppDatabase _instance = AppDatabase._internal();
  AppDatabase._internal();
  factory AppDatabase() => _instance;

  static const _dbName = 'app.db';
  static const _dbVersion = 2;

  Database? _db;

  Database get db {
    if (_db == null) {
      throw StateError('Database not initialized. Call init() first.');
    }
    return _db!;
  }

  bool get isInitialized => _db != null;

  Future<void> init() async {
    if (_db != null) return;

    try {
      if (kIsWeb) {
        databaseFactory = databaseFactoryFfiWeb;
      } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        databaseFactory = databaseFactoryFfi;
      }

      String path;
      if (kIsWeb) {
        path = _dbName;
      } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        path = p.join(await getDatabasesPath(), _dbName);
      } else {
        final dir = await getApplicationDocumentsDirectory();
        path = p.join(dir.path, _dbName);
      }

      _db = await openDatabase(
        path,
        version: _dbVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON;');
        },
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE tasks (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT NOT NULL,
              description TEXT,
              completed INTEGER NOT NULL DEFAULT 0
            );
          ''');
          await db.execute(
            'CREATE INDEX idx_tasks_completed ON tasks(completed);',
          );
        },
        onUpgrade: (db, oldV, newV) async {
          if (oldV < 2) {
            await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_tasks_title ON tasks(title);',
            );
          }
        },
      );
    } catch (e) {
      rethrow;
    }
  }
}
