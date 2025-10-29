import '../entities/task.dart';

abstract class TaskRepository {
  Future<List<Task>> getLocalTasks();

  Future<void> addOrUpdateLocalTask(Task t);

  Future<void> deleteLocalTask(String id);

  Future<void> syncWithCloud(String uid); // main sync method
  Future<void> manualSync(String uid);
}
