import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:offline_tasks/presentation/screens/tasks_detail_screen.dart';

import '../../core/network_info.dart';
import '../../presentation/widgets/sync_banner.dart';
import '../blocs/sync/sync_bloc.dart';
import '../blocs/sync/sync_event.dart';
import '../blocs/sync/sync_state.dart';
import '../blocs/tasks/task_bloc.dart';
import '../blocs/tasks/task_event.dart';
import '../blocs/tasks/task_state.dart';
import 'add_edit_task_screen.dart';

class TasksListScreen extends StatefulWidget {
  final String uid;

  TasksListScreen({required this.uid});

  @override
  State<TasksListScreen> createState() => _TasksListScreenState();
}

class _TasksListScreenState extends State<TasksListScreen> {
  late NetworkInfo _networkInfo;
  late Stream<bool> _connectivityStream;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    final tasksBloc = context.read<TasksBloc>();
    tasksBloc.add(LoadLocalTasks());
    _networkInfo = NetworkInfo();
    _connectivityStream = _networkInfo.onConnectivityChanged;
    _connectivityStream.listen((isConnected) {
      setState(() {
        _isConnected = isConnected;
      });
      if (isConnected) {
        context.read<SyncBloc>().add(ManualSyncRequested(widget.uid));
      }
    });
  }

  Future<void> _onRefresh() async {
    context.read<SyncBloc>().add(ManualSyncRequested(widget.uid));
    await Future.delayed(Duration(milliseconds: 500));
    context.read<TasksBloc>().add(LoadLocalTasks());
  }

  void _logout() async {
    await FirebaseAuth.instance.signOut();
    // AuthBloc will update
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks'),
        actions: [IconButton(onPressed: _logout, icon: Icon(Icons.logout))],
      ),
      body: Column(
        children: [
          StreamBuilder<SyncState>(
            stream: context.read<SyncBloc>().stream,
            builder: (context, snap) {
              final state = snap.data;
              return SyncBanner(isConnected: _isConnected, syncState: state);
            },
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _onRefresh,
              child: BlocBuilder<TasksBloc, TasksState>(
                builder: (context, state) {
                  if (state is TasksLoadInProgress)
                    return Center(child: CircularProgressIndicator());
                  if (state is TasksLoadSuccess) {
                    final tasks = state.tasks;
                    if (tasks.isEmpty)
                      return ListView(
                        children: [
                          Center(
                            child: Padding(
                              padding: EdgeInsets.all(24.0),
                              child: Text('No tasks available'),
                            ),
                          ),
                        ],
                      );
                    return ListView.builder(
                      itemCount: tasks.length,
                      itemBuilder: (context, index) {
                        final t = tasks[index];
                        return Dismissible(
                          key: ValueKey(t.id),
                          background: Container(
                            color: Colors.red,
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(Icons.delete, color: Colors.white),
                              ),
                            ),
                          ),
                          direction: DismissDirection.startToEnd,
                          onDismissed: (_) {
                            context.read<TasksBloc>().add(
                              DeleteTaskEvent(t.id),
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Deleted locally')),
                            );
                            context.read<SyncBloc>().add(
                              ManualSyncRequested(widget.uid),
                            );
                          },
                          child: ListTile(
                            title: Text(t.title),
                            subtitle: Text(t.description),
                            trailing: Checkbox(
                              value: t.completed,
                              onChanged: (v) {
                                final updated = t.copyWith(
                                  completed: v ?? false,
                                  updatedAt: DateTime.now()
                                      .toUtc()
                                      .toIso8601String(),
                                );
                                context.read<TasksBloc>().add(
                                  AddOrUpdateTaskEvent(updated),
                                );
                                context.read<SyncBloc>().add(
                                  ManualSyncRequested(widget.uid),
                                );
                              },
                            ),
                            onTap: () async {
                              final res = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TaskDetailsScreen(
                                    task: t,
                                    uid: widget.uid,
                                  ),
                                ),
                              );
                              if (res == true) {
                                context.read<TasksBloc>().add(LoadLocalTasks());
                              }
                            },
                          ),
                        );
                      },
                    );
                  }
                  if (state is TasksFailure)
                    return Center(child: Text('Failed: ${state.message}'));
                  return Center(child: Text('Idle'));
                },
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final created = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddEditTaskScreen(uid: widget.uid),
            ),
          );
          if (created == true) context.read<TasksBloc>().add(LoadLocalTasks());
        },
        child: Icon(Icons.add),
      ),
    );
  }

  @override
  void dispose() {
    _networkInfo.dispose();
    super.dispose();
  }
}
