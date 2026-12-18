import '../../domain/entities/visit.dart' as domain;
import '../../domain/repositories/visit_repository.dart';
import '../datasources/local/hive_visit_data_source.dart';
import '../models/visit.dart';

class VisitRepositoryImpl implements VisitRepository {
  VisitRepositoryImpl(this._dataSource);

  final HiveVisitDataSource _dataSource;

  @override
  Future<void> saveVisit(domain.Visit visit) async {
    await _dataSource.save(_toModel(visit));
  }

  @override
  Future<List<domain.Visit>> getTodayVisits() async {
    final now = DateTime.now();
    final visits = await getAllVisits();
    return visits
        .where(
          (visit) =>
              visit.createdAt.year == now.year &&
              visit.createdAt.month == now.month &&
              visit.createdAt.day == now.day,
        )
        .toList(growable: false);
  }

  @override
  Future<List<domain.Visit>> getAllVisits() async {
    final visits = _dataSource.getAll().cast<domain.Visit>().toList();
    visits.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return visits;
  }

  @override
  Future<void> updateSyncStatus(
    String id,
    domain.SyncStatus status, {
    int? retryCount,
    DateTime? lastSyncAttempt,
  }) async {
    final visit = await getVisitById(id);
    if (visit == null) {
      throw StateError('Cannot update missing visit: $id');
    }
    await _dataSource.save(
      _toModel(
        visit.copyWith(
          syncStatus: status,
          retryCount: retryCount,
          lastSyncAttempt: lastSyncAttempt,
        ),
      ),
    );
  }

  @override
  Future<List<domain.Visit>> getPendingVisits() async => (await getAllVisits())
      .where((visit) => visit.syncStatus == domain.SyncStatus.pending)
      .toList(growable: false);

  @override
  Future<List<domain.Visit>> getFailedVisits() async => (await getAllVisits())
      .where((visit) => visit.syncStatus == domain.SyncStatus.failed)
      .toList(growable: false);

  @override
  Future<domain.Visit?> getVisitById(String id) async =>
      _dataSource.getById(id);

  Future<void> recoverInterruptedSyncs() async {
    final interrupted = (await getAllVisits()).where(
      (visit) => visit.syncStatus == domain.SyncStatus.syncing,
    );
    for (final visit in interrupted) {
      await updateSyncStatus(
        visit.id,
        domain.SyncStatus.pending,
        lastSyncAttempt: visit.lastSyncAttempt,
      );
    }
  }

  Visit _toModel(domain.Visit visit) => Visit(
    id: visit.id,
    shopName: visit.shopName,
    outcome: visit.outcome,
    note: visit.note,
    createdAt: visit.createdAt,
    syncStatus: visit.syncStatus,
    retryCount: visit.retryCount,
    lastSyncAttempt: visit.lastSyncAttempt,
  );
}
