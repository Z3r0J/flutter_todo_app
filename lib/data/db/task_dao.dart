import 'package:flutter_todo_app/data/db/app_database.dart';
import 'package:flutter_todo_app/data/model/task.dart';
import 'package:sqflite/sqlite_api.dart';

class TaskDao {
  // This is a placeholder for the actual implementation of TaskDao.

  Database get _db => AppDatabase().db;

  Future<int> insertTask(Task task) async {
    return await _db.insert('tasks', task.toMap());
  }

  Future<List<Task>> findAll({ String? search}) async {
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
