import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/task.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../blocs/tasks/task_bloc.dart';
import '../blocs/tasks/task_event.dart';

class AddEditTaskScreen extends StatefulWidget {
  final Task? existing;
  final String uid;

  AddEditTaskScreen({this.existing, required this.uid});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _title = TextEditingController();
  final _desc = TextEditingController();
  DateTime? _due;

  @override
  void initState() {
    super.initState();
    if (widget.existing != null) {
      _title.text = widget.existing!.title;
      _desc.text = widget.existing!.description;
      if (widget.existing!.dueDateIso != null)
        _due = DateTime.parse(widget.existing!.dueDateIso!);
    }
  }

  void _save() {
    final id = widget.existing?.id ?? Uuid().v4();
    final t = Task(
      id: id,
      title: _title.text,
      description: _desc.text,
      dueDateIso: _due?.toUtc().toIso8601String(),
      completed: widget.existing?.completed ?? false,
      attachmentPath: widget.existing?.attachmentPath,
      updatedAt: DateTime.now().toUtc().toIso8601String(),
      deleted: false,
    );
    context.read<TasksBloc>().add(AddOrUpdateTaskEvent(t));
    context.read<TasksBloc>().add(LoadLocalTasks());
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Task' : 'Edit Task'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _title,
              decoration: InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: _desc,
              decoration: InputDecoration(labelText: 'Description'),
            ),
            Row(
              children: [
                Text(_due == null ? 'No due date' : 'Due: ${_due!.toLocal()}'),
                Spacer(),
                TextButton(
                  child: Text('Pick'),
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      initialDate: _due ?? DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (d != null)
                      setState(() {
                        _due = d;
                      });
                  },
                ),
              ],
            ),
            Spacer(),
            ElevatedButton(onPressed: _save, child: Text('Save')),
          ],
        ),
      ),
    );
  }
}
