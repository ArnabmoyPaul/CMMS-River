import 'package:sqflite/sqflite.dart';

import '../../models/task.dart';
import '../database/app_database.dart';

class TaskDao {
  Future<Database> get _db => AppDatabase.instance.database;

  Future<void> insertMajorTask(MajorTask task) async {
    final db = await _db;
    await db.insert('major_tasks', task.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> insertAllMajorTasks(List<MajorTask> tasks) async {
    final db = await _db;
    final batch = db.batch();
    for (final t in tasks) {
      batch.insert('major_tasks', t.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<MajorTask>> getAllMajorTasks() async {
    final db = await _db;
    final rows = await db.query('major_tasks', orderBy: 'display_order');
    return rows.map(MajorTask.fromMap).toList();
  }

  Future<void> clearMajorTasks() async {
    final db = await _db;
    await db.delete('major_tasks'); // cascades to sub_tasks
  }

  Future<void> insertSubTask(SubTask task) async {
    final db = await _db;
    await db.insert('sub_tasks', task.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> insertAllSubTasks(List<SubTask> tasks) async {
    final db = await _db;
    final batch = db.batch();
    for (final t in tasks) {
      batch.insert('sub_tasks', t.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  Future<List<SubTask>> getSubTasksByMajor(int majorTaskId) async {
    final db = await _db;
    final rows = await db.query('sub_tasks',
        where: 'major_task_id = ?',
        whereArgs: [majorTaskId],
        orderBy: 'display_order');
    return rows.map(SubTask.fromMap).toList();
  }

  /// majorTaskId → how many sub-tasks exist. Majors absent from the map
  /// have none.
  Future<Map<int, int>> getSubTaskCounts() async {
    final db = await _db;
    final rows = await db.rawQuery(
        'SELECT major_task_id, COUNT(*) AS n FROM sub_tasks GROUP BY major_task_id');
    return {for (final r in rows) r['major_task_id'] as int: r['n'] as int};
  }

  Future<void> clearSubTasks() async {
    final db = await _db;
    await db.delete('sub_tasks');
  }

  /// Replace the cached task master data after a server refresh.
  Future<void> replaceAll(
      List<MajorTask> majorTasks, List<SubTask> subTasks) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete('major_tasks'); // cascades to sub_tasks
      final batch = txn.batch();
      for (final t in majorTasks) {
        batch.insert('major_tasks', t.toMap());
      }
      for (final t in subTasks) {
        batch.insert('sub_tasks', t.toMap());
      }
      await batch.commit(noResult: true);
    });
  }
}
