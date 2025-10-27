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
  static const _dbVersion = 2; // bump when you add migrations

  Database? _db;
  Database get db => _db!;

  Future<void> init() async {
    if (_db != null) return;

    try {
      if (kDebugMode) {
        print('Initializing database...');
        print('kIsWeb: $kIsWeb');
        if (!kIsWeb) {
          print('Platform.isWindows: ${Platform.isWindows}');
          print('Platform.isLinux: ${Platform.isLinux}');
          print('Platform.isMacOS: ${Platform.isMacOS}');
        }
      }

      // Initialize database factory for all platforms FIRST
      if (kIsWeb) {
        if (kDebugMode) {
          print('Setting databaseFactory to databaseFactoryFfiWeb for web');
        }
        databaseFactory = databaseFactoryFfiWeb;
      } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        if (kDebugMode) {
          print('Setting databaseFactory to databaseFactoryFfi for desktop');
        }
        databaseFactory = databaseFactoryFfi;
      }

      // Now set the path
      String path;
      if (kIsWeb) {
        // For web, use a simple path
        path = _dbName;
        if (kDebugMode) {
          print('Using web path: $path');
        }
      } else if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
        // For desktop platforms, use a local path
        path = p.join(await getDatabasesPath(), _dbName);
        if (kDebugMode) {
          print('Using desktop path: $path');
        }
      } else {
        // For mobile platforms
        final dir = await getApplicationDocumentsDirectory();
        path = p.join(dir.path, _dbName);
        if (kDebugMode) {
          print('Using mobile path: $path');
        }
      }

      _db = await openDatabase(
        path,
        version: _dbVersion,
        onConfigure: (db) async {
          await db.execute('PRAGMA foreign_keys = ON;');
          await db.execute('PRAGMA journal_mode = WAL;'); // better concurrency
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
          // Example migration from v1 -> v2:
          if (oldV < 2) {
            await db.execute(
              'CREATE INDEX IF NOT EXISTS idx_tasks_title ON tasks(title);',
            );
          }
        },
      );
    } catch (e) {
      if (kDebugMode) {
        print('Database initialization error: $e');
      }
      rethrow;
    }
  }
}
