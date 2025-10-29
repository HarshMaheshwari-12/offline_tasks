import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:offline_tasks/presentation/blocs/tasks/task_bloc.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/tasks_list_screen.dart';
import 'presentation/blocs/auth/auth_bloc.dart';
import 'presentation/blocs/auth/auth_event.dart';
import 'presentation/blocs/auth/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'data/datasources/local_db.dart';
import 'data/datasources/firestore_service.dart';
import 'data/repositories/task_repository_impl.dart';
import 'presentation/blocs/tasks/task_bloc.dart';
import 'presentation/blocs/sync/sync_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  final localDb = LocalDb();
  final firestore = FirestoreService();
  final repository = TaskRepositoryImpl(localDb: localDb, firestore: firestore);

  runApp(MyApp(repository: repository));
}

class MyApp extends StatelessWidget {
  final TaskRepositoryImpl repository;
  const MyApp({required this.repository, super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => AuthBloc()..add(AppStarted())),
        BlocProvider(create: (_) => TasksBloc(repository: repository)),
        BlocProvider(create: (_) => SyncBloc(repository: repository)),
      ],
      child: MaterialApp(
        title: 'Offline Tasks',
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Colors.blue,
        ),
        home: AppEntry(),
      ),
    );
  }
}

class AppEntry extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is Authenticated) {
          // show tasks
          return TasksListScreen(uid: state.uid);
        } else if (state is Unauthenticated) {
          return LoginScreen();
        } else {
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        }
      },
    );
  }
}
