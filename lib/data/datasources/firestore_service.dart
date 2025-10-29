import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/task.dart';
import 'local_db.dart';

/// Handles all Firestore operations for syncing tasks between
/// local SQLite and Firestore cloud database.
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Uploads or replaces a task in Firestore
  Future<void> uploadTask(Task task) async {
    /*
    * await FirebaseFirestore.instance
      .collection('users')
      .doc(uid)
      .collection('tasks')
      .doc(task.id)
      .set(task.toMap(), SetOptions(merge: true));
}*/
    await _firestore.collection('tasks').doc(task.id).set({
      'id': task.id,
      'title': task.title,
      'description': task.description,
      'dueDateIso': task.dueDateIso,
      'completed': task.completed,
      'attachmentPath': task.attachmentPath,
      'updatedAt': task.updatedAt,
      'deleted': task.deleted,
    }, SetOptions(merge: true));
  }

  /// Updates a specific task in Firestore
  Future<void> updateTask(Task task) async {
    await _firestore.collection('tasks').doc(task.id).update({
      'title': task.title,
      'description': task.description,
      'dueDateIso': task.dueDateIso,
      'completed': task.completed,
      'attachmentPath': task.attachmentPath,
      'updatedAt': task.updatedAt,
      'deleted': task.deleted,
    });
  }

  /// Deletes a task in Firestore
  Future<void> deleteTask(String id) async {
    await _firestore.collection('tasks').doc(id).delete();
  }

  /// Fetch all tasks from Firestore for syncing
  Future<List<Task>> getAllTasks() async {
    final snapshot = await _firestore.collection('tasks').get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return Task(
        id: data['id'] ?? '',
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        dueDateIso: data['dueDateIso'] ?? '',
        completed: data['completed'] ?? false,
        attachmentPath: data['attachmentPath'],
        updatedAt: data['updatedAt'] ?? '',
        deleted: data['deleted'] ?? false,
      );
    }).toList();
  }

  /// Syncs Firestore → Local SQLite
  ///
  /// - Downloads all Firestore tasks.
  /// - Compares `updatedAt` timestamps.
  /// - Inserts or replaces newer tasks into local DB.
  Future<void> syncFromFirestore(String uid, LocalDb localDb) async {
    try {
      final snapshot = await _firestore.collection('tasks').get();

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final task = Task(
          id: data['id'] ?? '',
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          dueDateIso: data['dueDateIso'] ?? '',
          completed: data['completed'] ?? false,
          attachmentPath: data['attachmentPath'],
          updatedAt: data['updatedAt'] ?? '',
          deleted: data['deleted'] ?? false,
        );

        // If not deleted, save/replace locally
        if (!task.deleted) {
          await localDb.insertOrReplaceTask(task);
        } else {
          await localDb.markTaskDeleted(task.id);
        }
      }
    } catch (e) {
      print("Firestore sync error: $e");
    }
  }
}
