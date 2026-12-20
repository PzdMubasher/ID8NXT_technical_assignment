import 'dart:math';

import '../../domain/entities/visit.dart';
import '../../domain/repositories/visit_sync_gateway.dart';

/// A local stand-in for a remote endpoint. It occasionally simulates a lost signal.
class SyncService implements VisitSyncGateway {
  const SyncService();

  @override
  Future<bool> send(Visit visit) async {
    await Future<void>.delayed(const Duration(milliseconds: 650));
    return Random().nextInt(100) >= 22;
  }
}
