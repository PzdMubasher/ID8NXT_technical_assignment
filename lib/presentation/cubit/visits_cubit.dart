import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/visit.dart';
import '../../domain/repositories/network_status_gateway.dart';
import '../../domain/repositories/visit_repository.dart';
import '../../domain/repositories/visit_sync_gateway.dart';
import '../../domain/usecases/log_visit.dart';
import '../../domain/usecases/sync_pending_visits.dart';
import '../../domain/usecases/watch_today_visits.dart';
import 'visits_state.dart';

class VisitsCubit extends Cubit<VisitsState> {
  VisitsCubit(VisitRepository repository, VisitSyncGateway gateway,
      NetworkStatusGateway networkStatus)
      : _watchToday = WatchTodayVisits(repository),
        _logVisit = LogVisit(repository),
        _syncPendingVisits = SyncPendingVisits(repository, gateway),
        _networkStatus = networkStatus,
        super(const VisitsState());

  final WatchTodayVisits _watchToday;
  final LogVisit _logVisit;
  final SyncPendingVisits _syncPendingVisits;
  final NetworkStatusGateway _networkStatus;
  StreamSubscription<List<Visit>>? _subscription;
  StreamSubscription<bool>? _networkSubscription;
  bool _syncing = false;

  void watchToday() {
    _subscription?.cancel();
    _networkSubscription?.cancel();
    _networkSubscription = _networkStatus.changes.listen((online) {
      if (online) unawaited(syncPending());
    });
    _subscription = _watchToday().listen((visits) {
      emit(state.copyWith(visits: visits));
      unawaited(syncPending());
    });
    unawaited(_syncAtStartupIfOnline());
  }

  Future<void> _syncAtStartupIfOnline() async {
    if (await _networkStatus.isAvailable) await syncPending();
  }

  Future<void> addVisit(
      {required String shopName,
      required VisitOutcome outcome,
      required String note,
      String? photoPath}) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _logVisit(
          shopName: shopName,
          outcome: outcome,
          note: note,
          photoPath: photoPath);
      emit(state.copyWith(isSaving: false));
      await syncPending();
    } catch (e) {
      if (kDebugMode) {
        print('Exception $e');
      }
      emit(state.copyWith(
          isSaving: false,
          error: 'Could not save this visit. Please try again.'));
    }
  }

  Future<void> syncPending() async {
    if (_syncing) return;
    _syncing = true;
    try {
      if (!await _networkStatus.isAvailable) return;
      await _syncPendingVisits();
    } finally {
      _syncing = false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await _networkSubscription?.cancel();
    return super.close();
  }
}
