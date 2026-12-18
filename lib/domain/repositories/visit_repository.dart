import '../entities/visit.dart';

abstract interface class VisitRepository {
  Future<void> saveVisit(Visit visit);
  Future<List<Visit>> getTodayVisits();
  Future<List<Visit>> getAllVisits();
  Future<void> updateSyncStatus(
    String id,
    SyncStatus status, {
    int? retryCount,
    DateTime? lastSyncAttempt,
  });
  Future<List<Visit>> getPendingVisits();
  Future<List<Visit>> getFailedVisits();
  Future<Visit?> getVisitById(String id);
}
