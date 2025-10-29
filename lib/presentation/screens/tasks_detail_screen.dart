import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/task.dart';
import '../blocs/tasks/task_bloc.dart';
import '../blocs/tasks/task_event.dart';
import 'add_edit_task_screen.dart';

class TaskDetailScreen extends StatelessWidget {
  final Task task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(task.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              final updatedTask = await Navigator.push<Task?>(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditTaskScreen(task: task),
                ),
              );

              if (updatedTask != null) {
                context
                    .read<TaskBloc>()
                    .add(AddOrUpdateTaskEvent(updatedTask));
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () {
              context.read<TaskBloc>().add(DeleteTaskEvent(task.id));
              Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: ListView(
          children: [
            Text(
              task.title,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text(task.description),
            const SizedBox(height: 20),
            Row(
              children: [
                const Icon(Icons.date_range, size: 20),
                const SizedBox(width: 6),
                Text("Due: ${DateTime.parse(task.dueDateIso!!).toLocal()}"),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Checkbox(
                  value: task.completed,
                  onChanged: (value) {
                    final updated = task.copyWith(
                      completed: value ?? false,
                      updatedAt: DateTime.now().toIso8601String(),
                    );
                    context
                        .read<TaskBloc>()
                        .add(AddOrUpdateTaskEvent(updated));
                  },
                ),
                const Text('Mark as complete'),
              ],
            ),
            const SizedBox(height: 20),
            if (task.attachmentPath != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Attachment:"),
                  const SizedBox(height: 8),
                  Text(task.attachmentPath!),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
