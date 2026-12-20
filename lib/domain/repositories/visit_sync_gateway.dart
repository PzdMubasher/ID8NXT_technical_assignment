import '../entities/visit.dart';

abstract interface class VisitSyncGateway {
  Future<bool> send(Visit visit);
}
