import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Service to check internet connectivity
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  StreamController<bool>? _connectionController;
  StreamSubscription<ConnectivityResult>? _connectivitySubscription;

  ConnectivityService() {
    _connectionController = StreamController<bool>.broadcast();
    _init();
  }

  void _init() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (ConnectivityResult result) {
        final isConnected = _hasConnection(result);
        _connectionController?.add(isConnected);
      },
    );
  }

  bool _hasConnection(ConnectivityResult result) {
    return result == ConnectivityResult.mobile ||
        result == ConnectivityResult.wifi ||
        result == ConnectivityResult.ethernet;
  }

  /// Check if device is currently connected
  Future<bool> isConnected() async {
    final result = await _connectivity.checkConnectivity();
    return _hasConnection(result);
  }

  /// Stream of connectivity status
  Stream<bool> get connectionStream => _connectionController!.stream;

  void dispose() {
    _connectivitySubscription?.cancel();
    _connectionController?.close();
  }
}
