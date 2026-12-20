import 'package:floor/floor.dart';

import '../models/visit_record.dart';

@dao
abstract class VisitDao {
  @Query(
      "SELECT * FROM VisitRecord WHERE date(visitedAtMillis / 1000, 'unixepoch', 'localtime') = date('now', 'localtime') ORDER BY visitedAtMillis DESC")
  Stream<List<VisitRecord>> watchToday();

  @Query(
      "SELECT * FROM VisitRecord WHERE syncStatus != 'synced' ORDER BY visitedAtMillis ASC")
  Future<List<VisitRecord>> getUnsynced();

  @insert
  Future<int> insertVisit(VisitRecord record);

  @Query('UPDATE VisitRecord SET syncStatus = :status WHERE id = :id')
  Future<void> updateStatus(int id, String status);
}
