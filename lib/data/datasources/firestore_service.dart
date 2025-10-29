import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/task.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference userCollection(String uid) =>
      _firestore.collection('users').doc(uid).collection('tasks');

  Future<void> uploadOrUpdateTask(String uid, Task t) async {
    final docRef = userCollection(uid).doc(t.id);
    await docRef.set({
      'id': t.id,
      'title': t.title,
      'description': t.description,
      'dueDateIso': t.dueDateIso,
      'completed': t.completed,
      'attachmentPath': t.attachmentPath,
      'updatedAt': t.updatedAt,
      'deleted': t.deleted,
    }, SetOptions(merge: true));
  }

  Future<void> deleteTask(String uid, String taskId) async {
    final docRef = userCollection(uid).doc(taskId);
    await docRef.delete();
  }

  Future<List<Task>> fetchAllTasks(String uid) async {
    final snap = await userCollection(uid).get();
    return snap.docs.map((d) {
      final data = d.data() as Map<String, dynamic>;
      return Task(
        id: data['id'],
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        dueDateIso: data['dueDateIso'],
        completed: data['completed'] ?? false,
        attachmentPath: data['attachmentPath'],
        updatedAt:
            data['updatedAt'] ?? DateTime.now().toUtc().toIso8601String(),
        deleted: data['deleted'] ?? false,
      );
    }).toList();
  }

  Future<Task?> fetchTaskById(String uid, String id) async {
    final doc = await userCollection(uid).doc(id).get();
    if (!doc.exists) return null;
    final data = doc.data() as Map<String, dynamic>;
    return Task(
      id: data['id'],
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      dueDateIso: data['dueDateIso'],
      completed: data['completed'] ?? false,
      attachmentPath: data['attachmentPath'],
      updatedAt: data['updatedAt'] ?? DateTime.now().toUtc().toIso8601String(),
      deleted: data['deleted'] ?? false,
    );
  }
}
