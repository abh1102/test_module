import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'app/app.dart';
import 'core/services/connectivity_service.dart';
import 'data/datasources/local/hive_visit_data_source.dart';
import 'data/datasources/remote/dio_visit_remote_data_source.dart';
import 'data/datasources/remote/mock_visit_remote_data_source.dart';
import 'data/models/visit.dart';
import 'data/repositories/visit_repository_impl.dart';
import 'data/services/sync_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(VisitAdapter());
    }
    final box = await Hive.openBox<Visit>('visits');
    final repository = VisitRepositoryImpl(HiveVisitDataSource(box));
    await repository.recoverInterruptedSyncs();

    final connectivity = ConnectivityService();
    await connectivity.initialize();

    Get.put<VisitRepositoryImpl>(repository, permanent: true);
    Get.put<ConnectivityService>(connectivity, permanent: true);
    Get.put<MockVisitRemoteDataSource>(
      MockVisitRemoteDataSource(),
      permanent: true,
    );
    Get.put<DioVisitRemoteDataSource>(
      DioVisitRemoteDataSource(),
      permanent: true,
    );
    Get.put<SyncService>(
      SyncService(
        repository,
        Get.find<MockVisitRemoteDataSource>(),
        connectivity,
      ),
      permanent: true,
    );

    runApp(const WorksWithoutSignalApp());
  } catch (error) {
    runApp(StartupFailureApp(error: error));
  }
}
