import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/services/connectivity_service.dart';
import '../../domain/entities/visit.dart' as domain;
import '../../domain/repositories/visit_repository.dart';
import '../datasources/remote/visit_remote_data_source.dart';
import '../models/visit.dart';

class SyncService {
  SyncService(this._repository, this._remote, this._connectivity);

  final VisitRepository _repository;
  final VisitRemoteDataSource _remote;
  final ConnectivityService _connectivity;
  bool _isSyncing = false;
  bool _syncRequested = false;
  Future<void>? _activeSync;
  final ValueNotifier<int> statusRevision = ValueNotifier<int>(0);

  bool get isSyncing => _isSyncing;

  Future<void> syncEligibleVisits() async {
    if (_isSyncing) {
      _syncRequested = true;
      await _activeSync;
      return;
    }
    if (!_connectivity.isOnline.value) return;
    _isSyncing = true;
    final completer = Completer<void>();
    _activeSync = completer.future;
    try {
      do {
        _syncRequested = false;
        if (!_connectivity.isOnline.value) break;
        final pending = await _repository.getPendingVisits();
        final failed = await _repository.getFailedVisits();
        final eligible = [...pending, ...failed]
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        for (final visit in eligible) {
          final latest = await _repository.getVisitById(visit.id);
          if (latest == null ||
              (latest.syncStatus != domain.SyncStatus.pending &&
                  latest.syncStatus != domain.SyncStatus.failed)) {
            continue;
          }
          await _repository.updateSyncStatus(
            visit.id,
            domain.SyncStatus.syncing,
            lastSyncAttempt: DateTime.now(),
          );
          statusRevision.value++;
          try {
            await _remote.uploadVisit(
              _asModel(latest),
              idempotencyKey: latest.id,
            );
            await _repository.updateSyncStatus(
              visit.id,
              domain.SyncStatus.synced,
            );
            statusRevision.value++;
          } catch (error, stackTrace) {
            debugPrint('Visit sync failed (${visit.id}): $error');
            debugPrintStack(stackTrace: stackTrace);
            await _repository.updateSyncStatus(
              visit.id,
              domain.SyncStatus.failed,
              retryCount: latest.retryCount + 1,
            );
            statusRevision.value++;
          }
        }
      } while (_syncRequested && _connectivity.isOnline.value);
    } finally {
      _isSyncing = false;
      _activeSync = null;
      completer.complete();
    }
  }

  Visit _asModel(domain.Visit visit) => Visit(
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
