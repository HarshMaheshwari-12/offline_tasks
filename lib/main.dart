import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:offline_tasks/presentation/blocs/auth/auth_bloc.dart';
import 'package:offline_tasks/presentation/blocs/tasks/task_bloc.dart';
import 'package:offline_tasks/presentation/blocs/tasks/task_event.dart';
import 'package:offline_tasks/presentation/screens/tasks_list_screen.dart';

import 'core/network_info.dart';
import 'data/datasources/firestore_service.dart';
import 'data/datasources/local_db.dart';
import 'data/repositories/task_repository_impl.dart';
import 'domain/usecases/add_or_update_task.dart';
import 'domain/usecases/delete_task.dart';
import 'domain/usecases/get_tasks.dart';
import 'domain/usecases/manual_sync.dart';
import 'l10n/app_localizations.dart';
import 'presentation/screens/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  final localDb = LocalDb();
  await localDb.init();
  final firestore = FirestoreService();
  final networkInfo = NetworkInfo(Connectivity());
  final taskRepository = TaskRepositoryImpl(localDb, firestore, networkInfo);

  runApp(MyApp(taskRepository: taskRepository));
}

class MyApp extends StatelessWidget {
  final TaskRepositoryImpl taskRepository;

  const MyApp({Key? key, required this.taskRepository}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(create: (_) => AuthBloc(FirebaseAuth.instance)),
        BlocProvider<TaskBloc>(
          create: (_) => TaskBloc(
            addOrUpdateTask: AddOrUpdateTask(taskRepository),
            getTasks: GetTasks(taskRepository),
            deleteTask: DeleteTask(taskRepository),
            manualSync: ManualSync(taskRepository),
          )..add(LoadTasks()),
        ),
      ],
      child: MaterialApp(
        title: 'Offline Tasks',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en'), Locale('hi')],
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData && snapshot.data != null) {
          final user = snapshot.data!;
          return TasksListScreen(uid: user.uid);
        }
        return const LoginScreen();
      },
    );
  }
}
