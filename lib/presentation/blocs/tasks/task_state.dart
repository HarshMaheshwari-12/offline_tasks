import '../../../domain/entities/task.dart';

abstract class TasksState {}

class TasksInitial extends TasksState {}

class TasksLoadInProgress extends TasksState {}

class TasksLoadSuccess extends TasksState {
  final List<Task> tasks;

  TasksLoadSuccess(this.tasks);
}

class TasksFailure extends TasksState {
  final String message;

  TasksFailure(this.message);
}
