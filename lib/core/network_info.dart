import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkInfo {
  final Connectivity _connectivity = Connectivity();
  StreamController<bool> _controller = StreamController<bool>.broadcast();

  NetworkInfo() {
    _connectivity.onConnectivityChanged.listen((status) {
      _controller.add(_isConnected(status));
    });
    // initial check:
    _connectivity.checkConnectivity().then((status) {
      _controller.add(_isConnected(status));
    });
  }

  bool _isConnected(ConnectivityResult r) {
    return r == ConnectivityResult.mobile || r == ConnectivityResult.wifi;
  }

  Stream<bool> get onConnectivityChanged => _controller.stream;

  void dispose() {
    _controller.close();
  }
}
