import '../entities/task.dart';
import '../repositories/task_repository.dart';

class AddOrUpdateTask {
  final TaskRepository repository;

  AddOrUpdateTask(this.repository);

  Future<void> call(Task task) async {
    await repository.addOrUpdateLocalTask(task);
  }
}
