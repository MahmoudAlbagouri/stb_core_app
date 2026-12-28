import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// هل الجهاز متصل بشبكة؟ يقود شريط "لا يوجد اتصال".
class ConnectivityCubit extends Cubit<bool> {
  ConnectivityCubit(Connectivity connectivity) : super(true) {
    _subscription = connectivity.onConnectivityChanged.listen(_onChanged);
    unawaited(connectivity.checkConnectivity().then(_onChanged));
  }

  late final StreamSubscription<List<ConnectivityResult>> _subscription;

  void _onChanged(List<ConnectivityResult> results) {
    if (!isClosed) emit(!results.every((r) => r == ConnectivityResult.none));
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
