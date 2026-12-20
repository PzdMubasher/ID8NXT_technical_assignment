import 'package:floor/floor.dart';

import '../../domain/entities/visit.dart';

@entity
class VisitRecord {
  VisitRecord({
    this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.visitedAtMillis,
    this.syncStatus = 'pending',
    this.photoPath,
  });

  @PrimaryKey(autoGenerate: true)
  final int? id;
  final String shopName;
  final String outcome;
  final String note;
  final int visitedAtMillis;
  final String syncStatus;
  final String? photoPath;

  Visit toDomain() => Visit(
        id: id!,
        shopName: shopName,
        outcome: VisitOutcome.values.byName(outcome),
        note: note,
        visitedAt: DateTime.fromMillisecondsSinceEpoch(visitedAtMillis),
        syncStatus: SyncStatus.values.byName(syncStatus),
        photoPath: photoPath,
      );
}
