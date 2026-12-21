import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Real connectivity + a "simulate offline" switch used for demonstrations.
class NetworkInfo {
  NetworkInfo({Connectivity? connectivity}) : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _sub;

  bool _real = true;
  bool _simulated = false;

  bool get isOnline => _real && !_simulated;
  bool get isSimulatedOffline => _simulated;
  Stream<bool> get changes => _controller.stream;

  Future<void> init() async {
    try {
      _real = _hasNetwork(await _connectivity.checkConnectivity());
      _sub = _connectivity.onConnectivityChanged.listen((results) {
        _real = _hasNetwork(results);
        _controller.add(isOnline);
      });
    } catch (_) {
      _real = true; // never block the app because the plugin is unavailable
    }
  }

  void setSimulatedOffline(bool value) {
    if (_simulated == value) return;
    _simulated = value;
    _controller.add(isOnline);
  }

  static bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  void dispose() {
    _sub?.cancel();
    _controller.close();
  }
}
