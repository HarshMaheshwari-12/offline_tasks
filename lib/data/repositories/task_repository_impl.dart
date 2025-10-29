import '../../core/network_info.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/firestore_service.dart';
import '../datasources/local_db.dart';

/// Concrete implementation of [TaskRepository].
/// Handles data operations using both SQLite (offline) and Firestore (cloud).
class TaskRepositoryImpl implements TaskRepository {
  final LocalDb localDb;
  final FirestoreService firestore;
  final NetworkInfo networkInfo;

  TaskRepositoryImpl(this.localDb, this.firestore, this.networkInfo);

  /// Add or update task in local DB and sync to Firestore if online.
  @override
  Future<void> addOrUpdateLocalTask(Task task) async {
    await localDb.insertOrReplaceTask(task);

    if (await networkInfo.isConnected) {
      await firestore.uploadTask(task);
    }
  }

  /// Delete a task locally and remotely (if connected).
  @override
  Future<void> deleteLocalTask(String id) async {
    await localDb.markTaskDeleted(id);

    if (await networkInfo.isConnected) {
      await firestore.deleteTask(id);
    }
  }

  /// Fetch all tasks stored locally (offline access).
  @override
  Future<List<Task>> getLocalTasks() async {
    return await localDb.getAllTasks();
  }

  /// Manual sync – pulls new data from Firestore when user triggers it.
  @override
  Future<void> manualSync(String uid) async {
    if (await networkInfo.isConnected) {
      await firestore.syncFromFirestore(uid, localDb);
    }
  }

  /// (Optional) You can also provide a background auto-sync on connectivity.
  Future<void> autoSync(String uid) async {
    final isOnline = await networkInfo.isConnected;
    if (isOnline) {
      await firestore.syncFromFirestore(uid, localDb);
    }
  }

  @override
  Future<void> syncWithCloud(String uid) {
    // TODO: implement syncWithCloud
    throw UnimplementedError();
  }
}
