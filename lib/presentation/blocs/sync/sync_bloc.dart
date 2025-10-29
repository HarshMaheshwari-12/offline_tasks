import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/repositories/task_repository.dart';
import 'sync_event.dart';
import 'sync_state.dart';

class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final TaskRepository repository;

  SyncBloc({required this.repository}) : super(SyncIdle()) {
    on<ConnectivityChanged>((e, emit) async {
      if (e.isConnected) {
        // nothing here because to sync we need uid - listen elsewhere and dispatch ManualSyncRequested with uid
      }
    });

    on<ManualSyncRequested>((e, emit) async {
      emit(SyncInProgress());
      try {
        await repository.manualSync(e.uid);
        emit(SyncSuccess(DateTime.now().toUtc()));
      } catch (ex) {
        emit(SyncFailure(ex.toString()));
      }
    });
  }
}
