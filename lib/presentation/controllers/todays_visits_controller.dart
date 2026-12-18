import 'dart:async';

import 'package:get/get.dart';

import '../../core/services/connectivity_service.dart';
import '../../domain/entities/visit.dart';
import '../../domain/repositories/visit_repository.dart';
import '../../data/services/sync_service.dart';

class TodaysVisitsController extends GetxController {
  TodaysVisitsController(
    this._repository,
    this._syncService,
    this.connectivity,
  );

  final VisitRepository _repository;
  final SyncService _syncService;
  final ConnectivityService connectivity;
  final RxList<Visit> visits = <Visit>[].obs;
  final RxBool isLoading = true.obs;
  final RxBool isRetrying = false.obs;

  @override
  void onInit() {
    super.onInit();
    ever<bool>(connectivity.isOnline, (online) {
      if (online) unawaited(_syncAndRefresh());
    });
    _syncService.statusRevision.addListener(_onSyncStatusChanged);
    unawaited(refreshVisits());
    unawaited(_syncAndRefresh());
  }

  void recordLocallySaved(Visit visit) {
    final now = DateTime.now();
    if (visit.createdAt.year == now.year &&
        visit.createdAt.month == now.month &&
        visit.createdAt.day == now.day) {
      visits.removeWhere((existing) => existing.id == visit.id);
      visits.insert(0, visit);
      isLoading.value = false;
    }
  }

  Future<void> refreshVisits() async {
    try {
      visits.assignAll(await _repository.getTodayVisits());
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> retrySync() async {
    if (isRetrying.value) return;
    isRetrying.value = true;
    try {
      await _syncService.syncEligibleVisits();
      await refreshVisits();
    } finally {
      isRetrying.value = false;
    }
  }

  Future<void> _syncAndRefresh() async {
    await _syncService.syncEligibleVisits();
    await refreshVisits();
  }

  void _onSyncStatusChanged() => unawaited(refreshVisits());

  int countFor(SyncStatus status) =>
      visits.where((visit) => visit.syncStatus == status).length;

  @override
  void onClose() {
    _syncService.statusRevision.removeListener(_onSyncStatusChanged);
    super.onClose();
  }
}
