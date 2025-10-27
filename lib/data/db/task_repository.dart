import 'package:flutter_todo_app/data/db/task_dao.dart';
import 'package:flutter_todo_app/data/model/task.dart';

class TaskRepository {
  final TaskDao _taskDao;
  TaskRepository(this._taskDao);

  Future<List<Task>> getTasks({String? search}) {
    return _taskDao.findAll(search: search);
  }

  Future<Task?> getById(int id) {
    return _taskDao.getTaskById(id);
  }

  Future<int> add(Task task) {
    return _taskDao.insertTask(task);
  }

  Future<int> edit(Task task) {
    return _taskDao.updateTask(task);
  }

  Future<int> delete(int id) {
    return _taskDao.deleteTask(id);
  }
}
