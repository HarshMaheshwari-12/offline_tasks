import '../repositories/task_repository.dart';

/// Use case for deleting a task locally and remotely if online.
class DeleteTask {
  final TaskRepository repository;

  DeleteTask(this.repository);

  Future<void> call(String id) async {
    await repository.deleteLocalTask(id);
  }
}
