import 'package:equatable/equatable.dart';

import '../../domain/entities/visit.dart';

class VisitsState extends Equatable {
  const VisitsState(
      {this.visits = const [], this.isSaving = false, this.error});

  final List<Visit> visits;
  final bool isSaving;
  final String? error;

  VisitsState copyWith(
          {List<Visit>? visits,
          bool? isSaving,
          String? error,
          bool clearError = false}) =>
      VisitsState(
        visits: visits ?? this.visits,
        isSaving: isSaving ?? this.isSaving,
        error: clearError ? null : (error ?? this.error),
      );

  int get syncedCount =>
      visits.where((v) => v.syncStatus == SyncStatus.synced).length;
  int get queuedCount =>
      visits.where((v) => v.syncStatus != SyncStatus.synced).length;

  @override
  List<Object?> get props => [visits, isSaving, error];
}
