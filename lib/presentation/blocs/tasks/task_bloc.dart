import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_tasks/presentation/blocs/tasks/task_event.dart';
import 'package:offline_tasks/presentation/blocs/tasks/task_state.dart';
import '../../../domain/repositories/task_repository.dart';
import '../../../domain/entities/task.dart';

class TasksBloc extends Bloc<TasksEvent, TasksState> {
  final TaskRepository repository;

  TasksBloc({required this.repository}) : super(TasksInitial()) {
    on<LoadLocalTasks>((e, emit) async {
      emit(TasksLoadInProgress());
      try {
        final tasks = await repository.getLocalTasks();
        emit(TasksLoadSuccess(tasks));
      } catch (ex) {
        emit(TasksFailure(ex.toString()));
      }
    });

    on<AddOrUpdateTaskEvent>((e, emit) async {
      if (state is TasksLoadSuccess) {
        await repository.addOrUpdateLocalTask(e.task);
        final tasks = await repository.getLocalTasks();
        emit(TasksLoadSuccess(tasks));
      }
    });

    on<DeleteTaskEvent>((e, emit) async {
      if (state is TasksLoadSuccess) {
        await repository.deleteLocalTask(e.id);
        final tasks = await repository.getLocalTasks();
        emit(TasksLoadSuccess(tasks));
      }
    });
  }
}
