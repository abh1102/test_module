import 'package:hive/hive.dart';

import '../../domain/entities/visit.dart' as domain;

typedef SyncStatus = domain.SyncStatus;

class Visit extends domain.Visit {
  const Visit({
    required super.id,
    required super.shopName,
    required super.outcome,
    required super.note,
    required super.createdAt,
    required super.syncStatus,
    required super.retryCount,
    super.lastSyncAttempt,
  });

  @override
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

class VisitAdapter extends TypeAdapter<Visit> {
  @override
  final int typeId = 0;

  @override
  Visit read(BinaryReader reader) {
    final fieldCount = reader.readByte();
    final fields = <int, dynamic>{};
    for (var index = 0; index < fieldCount; index++) {
      fields[reader.readByte()] = reader.read();
    }
    final statusIndex = fields[5] as int;
    final status = statusIndex >= 0 && statusIndex < SyncStatus.values.length
        ? SyncStatus.values[statusIndex]
        : SyncStatus.pending;
    final lastAttempt = fields[7] as int?;
    return Visit(
      id: fields[0] as String,
      shopName: fields[1] as String,
      outcome: fields[2] as String,
      note: fields[3] as String,
      createdAt: DateTime.fromMillisecondsSinceEpoch(fields[4] as int),
      syncStatus: status,
      retryCount: fields[6] as int,
      lastSyncAttempt: lastAttempt == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(lastAttempt),
    );
  }

  @override
  void write(BinaryWriter writer, Visit obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.shopName)
      ..writeByte(2)
      ..write(obj.outcome)
      ..writeByte(3)
      ..write(obj.note)
      ..writeByte(4)
      ..write(obj.createdAt.millisecondsSinceEpoch)
      ..writeByte(5)
      ..write(obj.syncStatus.index)
      ..writeByte(6)
      ..write(obj.retryCount)
      ..writeByte(7)
      ..write(obj.lastSyncAttempt?.millisecondsSinceEpoch);
  }
}
