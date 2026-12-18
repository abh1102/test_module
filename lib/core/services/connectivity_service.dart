import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get/get.dart';

class ConnectivityService extends GetxService {
  ConnectivityService({Connectivity? connectivity, bool initialOnline = false})
    : _connectivity = connectivity ?? Connectivity(),
      isOnline = initialOnline.obs;

  final Connectivity _connectivity;
  final RxBool isOnline;
  final RxnString error = RxnString();
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  Future<void> initialize() async {
    try {
      _subscription = _connectivity.onConnectivityChanged.listen(
        _setResults,
        onError: (Object exception) {
          error.value = exception.toString();
        },
      );
    } catch (exception) {
      error.value = exception.toString();
      isOnline.value = false;
    }
    try {
      _setResults(await _connectivity.checkConnectivity());
    } catch (exception) {
      error.value = exception.toString();
      isOnline.value = false;
    }
  }

  void _setResults(List<ConnectivityResult> results) {
    error.value = null;
    isOnline.value = results.any((result) => result != ConnectivityResult.none);
  }

  @override
  void onClose() {
    unawaited(_subscription?.cancel());
    super.onClose();
  }
}
