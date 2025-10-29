import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../../domain/entities/task.dart';

/// Handles local SQLite storage for offline tasks.
class LocalDb {
  Database? _db;

  Future<void> init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'offline_tasks.db');

    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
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
      },
    );
  }

  Future<void> insertOrReplaceTask(Task task) async {
    await _db?.insert('tasks', {
      'id': task.id,
      'title': task.title,
      'description': task.description,
      'dueDateIso': task.dueDateIso,
      'completed': task.completed ? 1 : 0,
      'attachmentPath': task.attachmentPath,
      'updatedAt': task.updatedAt,
      'deleted': task.deleted ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateTask(Task task) async {
    await _db?.update(
      'tasks',
      {
        'title': task.title,
        'description': task.description,
        'dueDateIso': task.dueDateIso,
        'completed': task.completed ? 1 : 0,
        'attachmentPath': task.attachmentPath,
        'updatedAt': task.updatedAt,
        'deleted': task.deleted ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<void> markTaskDeleted(String id) async {
    await _db?.update(
      'tasks',
      {'deleted': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Task>> getAllTasks() async {
    final maps = await _db?.query('tasks') ?? [];
    return maps.map((map) {
      return Task(
        id: map['id'] as String,
        title: map['title'] as String,
        description: map['description'] as String,
        dueDateIso: map['dueDateIso'] as String,
        completed: (map['completed'] as int) == 1,
        attachmentPath: map['attachmentPath'] as String?,
        updatedAt: map['updatedAt'] as String,
        deleted: (map['deleted'] as int) == 1,
      );
    }).toList();
  }
}
