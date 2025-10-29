import 'package:flutter/material.dart';
import '../../domain/entities/task.dart';

Future<String?> showConflictDialog(
  BuildContext context,
  Task local,
  Task cloud,
) {
  return showDialog<String>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text('Conflict detected'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Local (updated ${local.updatedAt.toString()}):\n${local.title}\n${local.description}',
            ),
            Divider(),
            Text(
              'Cloud (updated ${cloud.updatedAt.toString()}):\n${cloud.title}\n${cloud.description}',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'cloud'),
            child: Text('Keep Cloud'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, 'local'),
            child: Text('Keep Local'),
          ),
        ],
      );
    },
  );
}
