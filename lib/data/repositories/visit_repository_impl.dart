import '../../domain/entities/visit.dart';
import '../../domain/repositories/visit_repository.dart';
import '../datasources/visit_dao.dart';
import '../models/visit_record.dart';

class VisitRepositoryImpl implements VisitRepository {
  VisitRepositoryImpl(this._dao);
  final VisitDao _dao;

  @override
  Stream<List<Visit>> watchToday() => _dao
      .watchToday()
      .map((rows) => rows.map((row) => row.toDomain()).toList());

  @override
  Future<int> addVisit(
          {required String shopName,
          required VisitOutcome outcome,
          required String note,
          String? photoPath}) =>
      _dao.insertVisit(VisitRecord(
        shopName: shopName.trim(),
        outcome: outcome.name,
        note: note.trim(),
        visitedAtMillis: DateTime.now().millisecondsSinceEpoch,
        photoPath: photoPath,
      ));

  @override
  Future<List<Visit>> unsyncedVisits() async =>
      (await _dao.getUnsynced()).map((row) => row.toDomain()).toList();

  @override
  Future<void> setSyncStatus(int id, SyncStatus status) =>
      _dao.updateStatus(id, status.name);
}
