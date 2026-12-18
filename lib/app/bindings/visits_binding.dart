import 'package:get/get.dart';

import '../../core/services/connectivity_service.dart';
import '../../data/repositories/visit_repository_impl.dart';
import '../../data/services/sync_service.dart';
import '../../presentation/controllers/todays_visits_controller.dart';

class VisitsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(
      () => TodaysVisitsController(
        Get.find<VisitRepositoryImpl>(),
        Get.find<SyncService>(),
        Get.find<ConnectivityService>(),
      ),
    );
  }
}
