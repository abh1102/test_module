enum SyncStatus { pending, syncing, synced, failed }

class Visit {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.createdAt,
    required this.syncStatus,
    required this.retryCount,
    this.lastSyncAttempt,
  });

  final String id;
  final String shopName;
  final String outcome;
  final String note;
  final DateTime createdAt;
  final SyncStatus syncStatus;
  final int retryCount;
  final DateTime? lastSyncAttempt;

  Visit copyWith({
    SyncStatus? syncStatus,
    int? retryCount,
    DateTime? lastSyncAttempt,
    bool clearLastSyncAttempt = false,
  }) => Visit(
    id: id,
    shopName: shopName,
    outcome: outcome,
    note: note,
    createdAt: createdAt,
    syncStatus: syncStatus ?? this.syncStatus,
    retryCount: retryCount ?? this.retryCount,
    lastSyncAttempt: clearLastSyncAttempt
        ? null
        : lastSyncAttempt ?? this.lastSyncAttempt,
  );
}
