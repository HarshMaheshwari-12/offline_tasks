import 'package:connectivity_plus/connectivity_plus.dart';

/// Handles network connectivity status for the app.
class NetworkInfo {
  final Connectivity connectivity;

  NetworkInfo(this.connectivity);

  /// Checks if the device is currently connected to the internet.
  Future<bool> get isConnected async {
    final result = await connectivity.checkConnectivity();
    return result != ConnectivityResult.none;
  }

  /// Stream for monitoring connectivity changes.
  Stream<bool> get onConnectionChange async* {
    await for (final result in connectivity.onConnectivityChanged) {
      yield result != ConnectivityResult.none;
    }
  }
}
