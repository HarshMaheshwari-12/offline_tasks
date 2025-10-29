import '../repositories/task_repository.dart';

/// Use case for manually syncing local data with Firestore.
/// Typically triggered by the user (pull-to-refresh).
class ManualSync {
  final TaskRepository repository;

  ManualSync(this.repository);

  Future<void> call(String uid) async {
    await repository.manualSync(uid);
  }
}
