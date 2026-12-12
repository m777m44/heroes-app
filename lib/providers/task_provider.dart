import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

import '../models/task.dart';

enum TaskFilter { all, upcoming, done }

class TaskProvider extends ChangeNotifier {
  TaskProvider(this._box);

  final Box<Task> _box;

  TaskFilter _filter = TaskFilter.all;
  TaskFilter get filter => _filter;

  String _query = '';
  String get query => _query;

  List<Task> get allTasks {
    final list = _box.values.toList();
    list.sort((a, b) {
      if (a.isDone != b.isDone) return a.isDone ? 1 : -1;
      return a.dueDate.compareTo(b.dueDate);
    });
    return list;
  }

  List<Task> get filteredTasks {
    var result = allTasks;
    if (_filter == TaskFilter.upcoming) {
      result = result.where((t) => !t.isDone).toList();
    } else if (_filter == TaskFilter.done) {
      result = result.where((t) => t.isDone).toList();
    }
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      result = result
          .where((t) =>
              t.title.toLowerCase().contains(q) ||
              t.description.toLowerCase().contains(q))
          .toList();
    }
    return result;
  }

  int get totalCount => _box.length;
  int get doneCount => _box.values.where((t) => t.isDone).length;
  int get upcomingCount => totalCount - doneCount;

  Task? getById(String id) => _box.get(id);

  void setFilter(TaskFilter value) {
    _filter = value;
    notifyListeners();
  }

  void setQuery(String value) {
    _query = value;
    notifyListeners();
  }

  Future<void> addTask({
    required String title,
    required String description,
    required DateTime dueDate,
  }) async {
    final now = DateTime.now();
    final task = Task(
      id: now.microsecondsSinceEpoch.toString(),
      title: title.trim(),
      description: description.trim(),
      dueDate: dueDate,
      createdAt: now,
    );
    await _box.put(task.id, task);
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await _box.put(task.id, task);
    notifyListeners();
  }

  Future<void> restoreTask(Task task) async {
    await _box.put(task.id, task);
    notifyListeners();
  }

  Future<void> toggleTask(String id) async {
    final task = _box.get(id);
    if (task == null) return;
    task.isDone = !task.isDone;
    await _box.put(id, task);
    notifyListeners();
  }

  Future<void> deleteTask(String id) async {
    await _box.delete(id);
    notifyListeners();
  }

  Future<void> clearCompleted() async {
    final ids =
        _box.values.where((t) => t.isDone).map((t) => t.id).toList();
    await _box.deleteAll(ids);
    notifyListeners();
  }

  Future<void> deleteAll() async {
    await _box.clear();
    notifyListeners();
  }
}