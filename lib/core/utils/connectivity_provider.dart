import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'connectivity_provider.g.dart';

@Riverpod(keepAlive: true)
class SimulatedOffline extends _$SimulatedOffline {
  @override
  bool build() => false;

  void enableOfflineSimulation() {
    state = true;
  }

  void disableOfflineSimulation() {
    state = false;
  }

  void toggle() {
    state = !state;
  }
}

@Riverpod(keepAlive: true)
Stream<bool> networkHardwareOnline(Ref ref) async* {
  final connectivity = Connectivity();
  try {
    final initial = await connectivity.checkConnectivity();
    yield initial.any((r) => r != ConnectivityResult.none);
  } on Object {
    yield true;
  }

  yield* connectivity.onConnectivityChanged.map(
    (results) => results.any((r) => r != ConnectivityResult.none),
  );
}

@Riverpod(keepAlive: true)
Stream<bool> isOnline(Ref ref) async* {
  final simulatedOffline = ref.watch(simulatedOfflineProvider);
  if (simulatedOffline) {
    yield false;
    return;
  }
  final hwAsync = ref.watch(networkHardwareOnlineProvider);
  yield hwAsync.value ?? true;
}
