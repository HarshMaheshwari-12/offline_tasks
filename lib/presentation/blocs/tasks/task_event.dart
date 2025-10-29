import '../../../domain/entities/task.dart';

/// Events that trigger changes in the TaskBloc.
abstract class TaskEvent {}

/// Load all tasks (from local DB)
class LoadTasks extends TaskEvent {}

/// Add or update a task locally (and sync if online)
class AddOrUpdateTaskEvent extends TaskEvent {
  final Task task;

  AddOrUpdateTaskEvent(this.task);
}

/// Delete a task locally (and sync if online)
class DeleteTaskEvent extends TaskEvent {
  final String id;

  DeleteTaskEvent(this.id);
}

/// Trigger a manual Firestore → local sync
class ManualSyncEvent extends TaskEvent {
  final String uid;

  ManualSyncEvent(this.uid);
}
