import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:apply_uni_app/features/applications/presentation/bloc/applications_effect.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'applications_state.freezed.dart';

/// The Applications tab (MA.1, MA.3 – MA.6; spec 007 US1).
///
/// The generated `toString` prints the items and labels through their own
/// `toString`s, which hold ids and counts only.
@freezed
sealed class ApplicationsState with _$ApplicationsState {
  /// The first load is running (MA.4).
  const factory ApplicationsState.loading() = ApplicationsLoading;

  /// The list has applications, newest first (MA.1).
  ///
  /// [labels] holds each application's field and level by application id;
  /// an application with no entry yet shows without them. [refreshing] is
  /// true while a pull runs over the cards. [effect] is the last message to
  /// show once.
  const factory ApplicationsState.loaded({
    required List<ApplicationSummary> items,
    @Default(<int, ApplicationLabels>{}) Map<int, ApplicationLabels> labels,
    @Default(false) bool refreshing,
    ApplicationsEffect? effect,
  }) = ApplicationsLoaded;

  /// The student has sent no application (MA.3).
  const factory ApplicationsState.empty() = ApplicationsEmpty;

  /// The load failed for another reason than the connection (MA.5).
  const factory ApplicationsState.failure(Failure failure) =
      ApplicationsFailure;

  /// The load failed with no connection (MA.6).
  const factory ApplicationsState.offline() = ApplicationsOffline;
}
