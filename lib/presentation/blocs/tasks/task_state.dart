import '../../../domain/entities/task.dart';

/// Represents different UI states for TaskBloc.
abstract class TaskState {}

/// Initial state
class TaskInitial extends TaskState {}

/// Loading state (when fetching or syncing)
class TaskLoading extends TaskState {}

/// Loaded state (with list of tasks)
class TaskLoaded extends TaskState {
  final List<Task> tasks;

  TaskLoaded(this.tasks);
}

/// Error state
class TaskError extends TaskState {
  final String message;

  TaskError(this.message);
}

/// Sync success or info message
class TaskSynced extends TaskState {
  final String message;

  TaskSynced(this.message);
}
