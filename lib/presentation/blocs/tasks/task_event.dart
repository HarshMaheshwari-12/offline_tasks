import '../../../domain/entities/task.dart';

abstract class TasksEvent {}

class LoadLocalTasks extends TasksEvent {}

class AddOrUpdateTaskEvent extends TasksEvent {
  final Task task;

  AddOrUpdateTaskEvent(this.task);
}

class DeleteTaskEvent extends TasksEvent {
  final String id;

  DeleteTaskEvent(this.id);
}
