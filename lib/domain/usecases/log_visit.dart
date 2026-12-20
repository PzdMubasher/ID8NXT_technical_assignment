import '../entities/visit.dart';
import '../repositories/visit_repository.dart';

class LogVisit {
  const LogVisit(this._repository);
  final VisitRepository _repository;

  Future<int> call(
          {required String shopName,
          required VisitOutcome outcome,
          required String note,
          String? photoPath}) =>
      _repository.addVisit(
          shopName: shopName,
          outcome: outcome,
          note: note,
          photoPath: photoPath);
}
