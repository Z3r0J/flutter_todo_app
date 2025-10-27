import 'package:flutter/foundation.dart';
import 'package:flutter_todo_app/data/db/task_repository.dart';
import 'package:flutter_todo_app/data/model/task.dart';

class TaskController extends ChangeNotifier {
  final TaskRepository _taskRepository;
  TaskController(this._taskRepository);

  List<Task> _tasks = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;

  Future<void> loadTasks({String? search}) async {
    _isLoading = true;
    notifyListeners();

    _searchQuery = search ?? '';

    try {
      _tasks = await _taskRepository.getTasks(search: _searchQuery);
    } catch (e) {
      if (kDebugMode) {
        print('Error loading tasks: $e');
      }
      _tasks = [];
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<Task?> getTaskById(int id) async {
    try {
      return await _taskRepository.getById(id);
    } catch (e) {
      if (kDebugMode) {
        print('Error getting task by id: $e');
      }
      return null;
    }
  }

  Future<void> addTask(Task task) async {
    try {
      await _taskRepository.add(task);
      await loadTasks(search: _searchQuery);
    } catch (e) {
      if (kDebugMode) {
        print('Error adding task: $e');
      }
    }
  }

  Future<void> updateTask(Task task) async {
    try {
      await _taskRepository.edit(task);
      await loadTasks(search: _searchQuery);
    } catch (e) {
      if (kDebugMode) {
        print('Error updating task: $e');
      }
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      await _taskRepository.delete(id);
      await loadTasks(search: _searchQuery);
    } catch (e) {
      if (kDebugMode) {
        print('Error deleting task: $e');
      }
    }
  }

  Future<void> toggleTaskCompletion(Task task) async {
    try {
      task.completed = !task.completed;
      await _taskRepository.edit(task);
      await loadTasks(search: _searchQuery);
    } catch (e) {
      if (kDebugMode) {
        print('Error toggling task completion: $e');
      }
      task.completed = !task.completed;
    }
  }
}
