abstract class SyncEvent {}

class ConnectivityChanged extends SyncEvent {
  final bool isConnected;

  ConnectivityChanged(this.isConnected);
}

class ManualSyncRequested extends SyncEvent {
  final String uid;

  ManualSyncRequested(this.uid);
}
