import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'network_info.dart';

/// Emits `true` when online, `false` when offline (real or simulated).
class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit(this._network) : super(_network.isOnline) {
    _sub = _network.changes.listen(emit);
  }

  final NetworkInfo _network;
  late final StreamSubscription<bool> _sub;

  @override
  Future<void> close() {
    _sub.cancel();
    return super.close();
  }
}
