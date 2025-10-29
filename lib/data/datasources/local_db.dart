import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import '../../domain/entities/task.dart';

class LocalDb {
  static final LocalDb _instance = LocalDb._internal();

  factory LocalDb() => _instance;

  LocalDb._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final docs = await getApplicationDocumentsDirectory();
    final path = join(docs.path, 'offline_tasks.db');
    _db = await openDatabase(path, version: 1, onCreate: _onCreate);
    return _db!;
  }

  FutureOr<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks(
        id TEXT PRIMARY KEY,
        title TEXT,
        description TEXT,
        dueDateIso TEXT,
        completed INTEGER,
        attachmentPath TEXT,
        updatedAt TEXT,
        deleted INTEGER
      )
    ''');
  }

  Future<void> insertOrReplaceTask(Task t) async {
    final db = await database;
    await db.insert(
      'tasks',
      t.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Task>> getAllTasks({bool includeDeleted = false}) async {
    final db = await database;
    final maps = await db.query(
      'tasks',
      where: includeDeleted ? null : 'deleted = 0',
      orderBy: 'updatedAt DESC',
    );
    return maps.map((m) => Task.fromMap(m)).toList();
  }

  Future<Task?> getTaskById(String id) async {
    final db = await database;
    final maps = await db.query('tasks', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Task.fromMap(maps.first);
  }

  Future<void> deleteTask(String id, {bool soft = true}) async {
    final db = await database;
    if (soft) {
      await db.update(
        'tasks',
        {'deleted': 1, 'updatedAt': DateTime.now().toUtc().toIso8601String()},
        where: 'id = ?',
        whereArgs: [id],
      );
    } else {
      await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
    }
  }

  Future<List<Task>> getPendingLocalChanges() async {
    // Concept: all tasks updated locally since last sync,
    // For simplicity, we will send all tasks — production: track a separate sync queue
    return getAllTasks(includeDeleted: true);
  }
}
