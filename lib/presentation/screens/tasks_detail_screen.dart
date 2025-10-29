import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/task.dart';
import '../blocs/tasks/task_bloc.dart';
import '../blocs/tasks/task_event.dart';
import 'add_edit_task_screen.dart';

class TaskDetailsScreen extends StatelessWidget {
  final Task task;
  final String uid;

  TaskDetailsScreen({required this.task, required this.uid});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Task Details')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(task.title, style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(task.description),
            const SizedBox(height: 8),
            Text('Due: ${task.dueDateIso ?? "—"}'),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton(
                  onPressed: () async {
                    final res = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AddEditTaskScreen(existing: task, uid: uid),
                      ),
                    );
                    if (res == true) {
                      context.read<TasksBloc>().add(LoadLocalTasks());
                      Navigator.pop(context, true);
                    }
                  },
                  child: Text('Edit'),
                ),
                SizedBox(width: 12),
                ElevatedButton(
                  onPressed: () {
                    context.read<TasksBloc>().add(DeleteTaskEvent(task.id));
                    context.read<TasksBloc>().add(LoadLocalTasks());
                    Navigator.pop(context, true);
                  },
                  child: Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
