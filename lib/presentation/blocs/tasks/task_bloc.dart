import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/add_or_update_task.dart';
import '../../../domain/usecases/delete_task.dart';
import '../../../domain/usecases/get_tasks.dart';
import '../../../domain/usecases/manual_sync.dart';
import 'task_event.dart';
import 'task_state.dart';

/// TaskBloc manages task CRUD + sync operations using domain use cases.
/// It connects the UI layer to the domain layer without exposing implementation details.
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final AddOrUpdateTask addOrUpdateTask;
  final GetTasks getTasks;
  final DeleteTask deleteTask;
  final ManualSync manualSync;

  TaskBloc({
    required this.addOrUpdateTask,
    required this.getTasks,
    required this.deleteTask,
    required this.manualSync,
  }) : super(TaskInitial()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddOrUpdateTaskEvent>(_onAddOrUpdateTask);
    on<DeleteTaskEvent>(_onDeleteTask);
    on<ManualSyncEvent>(_onManualSync);
  }

  /// Loads tasks from local database.
  Future<void> _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    try {
      final tasks = await getTasks();
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError('Failed to load tasks: $e'));
    }
  }

  /// Adds or updates a task and reloads list.
  Future<void> _onAddOrUpdateTask(
    AddOrUpdateTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await addOrUpdateTask(event.task);
      final tasks = await getTasks();
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError('Failed to save task: $e'));
    }
  }

  /// Deletes a task and reloads list.
  Future<void> _onDeleteTask(
    DeleteTaskEvent event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await deleteTask(event.id);
      final tasks = await getTasks();
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError('Failed to delete task: $e'));
    }
  }

  /// Performs manual sync and reloads list.
  Future<void> _onManualSync(
    ManualSyncEvent event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    try {
      await manualSync(event.uid);
      final tasks = await getTasks();
      emit(TaskSynced('Sync completed successfully.'));
      emit(TaskLoaded(tasks));
    } catch (e) {
      emit(TaskError('Sync failed: $e'));
    }
  }
}
