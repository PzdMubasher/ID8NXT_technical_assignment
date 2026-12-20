import 'package:connectivity_plus/connectivity_plus.dart';

import '../../domain/repositories/network_status_gateway.dart';

class ConnectivityNetworkStatus implements NetworkStatusGateway {
  ConnectivityNetworkStatus([Connectivity? connectivity])
      : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> get isAvailable async {
    try {
      return _hasNetwork(await _connectivity.checkConnectivity());
    } catch (_) {
      // A missing platform implementation should leave offline logging usable.
      return false;
    }
  }

  @override
  Stream<bool> get changes => _connectivity.onConnectivityChanged
      .map(_hasNetwork)
      .distinct()
      .handleError((Object _) {});

  bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}
