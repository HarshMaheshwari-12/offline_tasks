import 'package:uuid/uuid.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/local_db.dart';
import '../datasources/firestore_service.dart';
import '../../core/utils.dart';

class TaskRepositoryImpl implements TaskRepository {
  final LocalDb localDb;
  final FirestoreService firestore;

  TaskRepositoryImpl({required this.localDb, required this.firestore});

  @override
  Future<void> addOrUpdateLocalTask(Task t) async {
    await localDb.insertOrReplaceTask(t);
  }

  @override
  Future<List<Task>> getLocalTasks() => localDb.getAllTasks();

  @override
  Future<void> deleteLocalTask(String id) async {
    await localDb.deleteTask(id, soft: true);
  }

  @override
  Future<void> syncWithCloud(String uid) async {
    // bidirectional sync:
    // 1) fetch cloud tasks
    final cloudTasks = await firestore.fetchAllTasks(uid);
    final localTasks = await localDb.getAllTasks(includeDeleted: true);

    // Convert to maps for quick lookup
    final Map<String, Task> cloudMap = { for (var t in cloudTasks) t.id : t };
    final Map<String, Task> localMap = { for (var t in localTasks) t.id : t };

    // 2) Merge step:
    // - For each local task:
    for (final local in localTasks) {
      final cloud = cloudMap[local.id];
      if (cloud == null) {
        // local only -> push to cloud if not deleted; if deleted: ensure removed
        if (!local.deleted) {
          await firestore.uploadOrUpdateTask(uid, local);
        } else {
          // local deleted and not present in cloud: nothing
        }
      } else {
        // exists both sides -> compare updatedAt timestamps
        final localUp = DateTime.parse(local.updatedAt);
        final cloudUp = DateTime.parse(cloud.updatedAt);
        if (localUp.isAfter(cloudUp)) {
          // local newer -> push to cloud
          await firestore.uploadOrUpdateTask(uid, local);
        } else if (cloudUp.isAfter(localUp)) {
          // cloud newer -> overwrite local
          await localDb.insertOrReplaceTask(cloud);
        } else {
          // equal -> nothing
        }
      }
    }

    // - For each cloud-only task:
    for (final cloud in cloudTasks) {
      if (!localMap.containsKey(cloud.id)) {
        // cloud only
        if (!cloud.deleted) {
          await localDb.insertOrReplaceTask(cloud);
        } else {
          // cloud deleted -> ensure local deletion
          await localDb.deleteTask(cloud.id, soft: false); // remove if present
        }
      }
    }
  }

  @override
  Future<void> manualSync(String uid) async {
    return syncWithCloud(uid);
  }
}
