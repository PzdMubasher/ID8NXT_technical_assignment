import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/visit.dart';
import '../../domain/repositories/visit_repository.dart';
import '../../domain/repositories/visit_sync_gateway.dart';
import '../../domain/usecases/log_visit.dart';
import '../../domain/usecases/sync_pending_visits.dart';
import '../../domain/usecases/watch_today_visits.dart';
import 'visits_state.dart';

class VisitsCubit extends Cubit<VisitsState> {
  VisitsCubit(VisitRepository repository, VisitSyncGateway gateway)
      : _watchToday = WatchTodayVisits(repository),
        _logVisit = LogVisit(repository),
        _syncPendingVisits = SyncPendingVisits(repository, gateway),
        super(const VisitsState());

  final WatchTodayVisits _watchToday;
  final LogVisit _logVisit;
  final SyncPendingVisits _syncPendingVisits;
  StreamSubscription<List<Visit>>? _subscription;
  bool _syncing = false;

  void watchToday() {
    _subscription?.cancel();
    _subscription = _watchToday().listen((visits) {
      emit(state.copyWith(visits: visits));
      unawaited(syncPending());
    });
  }

  Future<void> addVisit(
      {required String shopName,
      required VisitOutcome outcome,
      required String note}) async {
    emit(state.copyWith(isSaving: true, clearError: true));
    try {
      await _logVisit(shopName: shopName, outcome: outcome, note: note);
      emit(state.copyWith(isSaving: false));
      await syncPending();
    } catch (_) {
      emit(state.copyWith(
          isSaving: false,
          error: 'Could not save this visit. Please try again.'));
    }
  }

  Future<void> syncPending() async {
    if (_syncing) return;
    _syncing = true;
    try {
      await _syncPendingVisits();
    } finally {
      _syncing = false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
