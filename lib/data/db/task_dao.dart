import 'package:flutter_todo_app/data/db/app_database.dart';
import 'package:flutter_todo_app/data/model/task.dart';
import 'package:sqflite/sqlite_api.dart';

class TaskDao {
  Database get _db {
    if (!AppDatabase().isInitialized) {
      throw StateError('Database not initialized. Cannot perform operations.');
    }
    return AppDatabase().db;
  }

  Future<int> insertTask(Task task) async {
    final id = await _db.insert('tasks', task.toMap());
    task.id = id;
    return id;
  }

  Future<List<Task>> findAll({String? search}) async {
    String whereClause = '';
    List<dynamic> whereArgs = [];

    if (search != null && search.isNotEmpty) {
      whereClause = 'title LIKE ? OR description LIKE ?';
      String queryParam = '%$search%';
      whereArgs = [queryParam, queryParam];
    }

    final List<Map<String, dynamic>> maps = await _db.query(
      'tasks',
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'id DESC',
    );

    return List.generate(maps.length, (i) {
      return Task.fromMap(maps[i]);
    });
  }

  Future<Task?> getTaskById(int id) async {
    final List<Map<String, dynamic>> maps = await _db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Task.fromMap(maps.first);
    }
    return null;
  }

  Future<int> updateTask(Task task) async {
    if (task.id == null) {
      throw ArgumentError('Task id cannot be null for update operation');
    }
    return await _db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    return await _db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }
}
