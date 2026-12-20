import '../entities/visit.dart';
import '../repositories/visit_repository.dart';

class WatchTodayVisits {
  const WatchTodayVisits(this._repository);
  final VisitRepository _repository;

  Stream<List<Visit>> call() => _repository.watchToday();
}
