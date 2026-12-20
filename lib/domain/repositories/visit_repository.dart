import '../entities/visit.dart';

abstract interface class VisitRepository {
  Stream<List<Visit>> watchToday();
  Future<int> addVisit(
      {required String shopName,
      required VisitOutcome outcome,
      required String note,
      String? photoPath});
  Future<List<Visit>> unsyncedVisits();
  Future<void> setSyncStatus(int id, SyncStatus status);
}
