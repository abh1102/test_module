import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:test_module/core/services/connectivity_service.dart';
import 'package:test_module/data/datasources/local/hive_visit_data_source.dart';
import 'package:test_module/data/datasources/remote/mock_visit_remote_data_source.dart';
import 'package:test_module/data/models/visit.dart' as model;
import 'package:test_module/data/repositories/visit_repository_impl.dart';
import 'package:test_module/data/services/sync_service.dart';
import 'package:test_module/domain/entities/visit.dart';

void main() {
  late Directory directory;
  late Box<model.Visit> box;
  late VisitRepositoryImpl repository;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('fieldnotes_test_');
    Hive.init(directory.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(model.VisitAdapter());
    }
    box = await Hive.openBox<model.Visit>('visits');
    repository = VisitRepositoryImpl(HiveVisitDataSource(box));
  });

  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  Visit makeVisit({
    String id = 'visit-1',
    SyncStatus status = SyncStatus.pending,
    int retryCount = 0,
  }) => Visit(
    id: id,
    shopName: 'Northside Market',
    outcome: 'Interested',
    note: 'Asked for a product list',
    createdAt: DateTime.now(),
    syncStatus: status,
    retryCount: retryCount,
  );

  Future<SyncService> syncWith(MockVisitRemoteDataSource remote) async {
    final connectivity = ConnectivityService(initialOnline: true);
    return SyncService(repository, remote, connectivity);
  }

  test('local persistence survives repository reload', () async {
    await repository.saveVisit(makeVisit());
    await box.close();
    box = await Hive.openBox<model.Visit>('visits');
    repository = VisitRepositoryImpl(HiveVisitDataSource(box));

    final reloaded = await repository.getVisitById('visit-1');
    expect(reloaded?.shopName, 'Northside Market');
    expect(reloaded?.syncStatus, SyncStatus.pending);
  });

  test('successful sync marks visit synced and retains it locally', () async {
    await repository.saveVisit(makeVisit());
    final remote = MockVisitRemoteDataSource(delay: Duration.zero);

    await (await syncWith(remote)).syncEligibleVisits();

    expect(
      (await repository.getVisitById('visit-1'))?.syncStatus,
      SyncStatus.synced,
    );
    expect(remote.receivedIds, contains('visit-1'));
    expect((await repository.getAllVisits()), hasLength(1));
  });

  test('failed sync marks visit failed and preserves local record', () async {
    await repository.saveVisit(makeVisit());
    final remote = MockVisitRemoteDataSource(delay: Duration.zero)
      ..shouldFail.value = true;

    await (await syncWith(remote)).syncEligibleVisits();

    final failed = await repository.getVisitById('visit-1');
    expect(failed?.syncStatus, SyncStatus.failed);
    expect(failed?.retryCount, 1);
    expect(await repository.getFailedVisits(), hasLength(1));
  });

  test('retry synchronizes a previously failed visit', () async {
    await repository.saveVisit(makeVisit());
    final remote = MockVisitRemoteDataSource(delay: Duration.zero)
      ..shouldFail.value = true;
    final syncService = await syncWith(remote);

    await syncService.syncEligibleVisits();
    remote.shouldFail.value = false;
    await syncService.syncEligibleVisits();

    final synced = await repository.getVisitById('visit-1');
    expect(synced?.syncStatus, SyncStatus.synced);
    expect(synced?.retryCount, 1);
  });

  test(
    'overlapping sync requests do not upload the same visit twice',
    () async {
      await repository.saveVisit(makeVisit());
      final remote = MockVisitRemoteDataSource(
        delay: const Duration(milliseconds: 20),
      );
      final syncService = await syncWith(remote);

      await Future.wait([
        syncService.syncEligibleVisits(),
        syncService.syncEligibleVisits(),
      ]);

      expect(remote.attemptedIds, ['visit-1']);
      expect(
        (await repository.getVisitById('visit-1'))?.syncStatus,
        SyncStatus.synced,
      );
    },
  );

  test(
    'interrupted syncing status recovers to pending after restart',
    () async {
      await repository.saveVisit(makeVisit(status: SyncStatus.syncing));
      await box.close();
      box = await Hive.openBox<model.Visit>('visits');
      repository = VisitRepositoryImpl(HiveVisitDataSource(box));

      await repository.recoverInterruptedSyncs();

      expect(
        (await repository.getVisitById('visit-1'))?.syncStatus,
        SyncStatus.pending,
      );
    },
  );
}
