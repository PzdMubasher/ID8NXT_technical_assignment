import '../entities/visit.dart';
import '../repositories/visit_repository.dart';
import '../repositories/visit_sync_gateway.dart';

class SyncPendingVisits {
  const SyncPendingVisits(this._repository, this._gateway);
  final VisitRepository _repository;
  final VisitSyncGateway _gateway;

  Future<void> call() async {
    final queued = await _repository.unsyncedVisits();
    for (final visit in queued) {
      try {
        final synced = await _gateway.send(visit);
        await _repository.setSyncStatus(
            visit.id, synced ? SyncStatus.synced : SyncStatus.failed);
      } catch (_) {
        await _repository.setSyncStatus(visit.id, SyncStatus.failed);
      }
    }
  }
}
