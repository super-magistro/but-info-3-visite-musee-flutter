import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:visite_musee/utils/connectivity_interface.dart';

class ConnectivityPlusManager implements ConnectivityInterface {
  @override
  Future<bool> isConnected() async {
    final List<ConnectivityResult> connectivityResult =
        await Connectivity().checkConnectivity();

    return !connectivityResult.contains(ConnectivityResult.none);
  }
}
