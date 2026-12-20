import 'package:equatable/equatable.dart';

enum SyncStatus { pending, synced, failed }

enum VisitOutcome { sale, followUp, noOrder }

const int maxSyncedPhotoBytes = 480 * 1024;

class Visit extends Equatable {
  const Visit({
    required this.id,
    required this.shopName,
    required this.outcome,
    required this.note,
    required this.visitedAt,
    required this.syncStatus,
    this.photoPath,
  });

  final int id;
  final String shopName;
  final VisitOutcome outcome;
  final String note;
  final DateTime visitedAt;
  final SyncStatus syncStatus;
  final String? photoPath;

  @override
  List<Object?> get props =>
      [id, shopName, outcome, note, visitedAt, syncStatus, photoPath];
}
