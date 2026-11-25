import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_details.dart';
import 'package:apply_uni_app/features/applications/domain/entities/application_labels.dart';
import 'package:apply_uni_app/features/applications/domain/entities/university_row_info.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'application_details_state.freezed.dart';

/// One application's page (MA.2, MA.7 and the states around them; spec 007
/// US2).
///
/// The generated `toString` prints the details, labels and rows through
/// their own `toString`s, which hold ids, counts and flags only.
@freezed
sealed class ApplicationDetailsState with _$ApplicationDetailsState {
  /// The application is being read (the MA.2 placeholders).
  const factory ApplicationDetailsState.loading() = ApplicationDetailsLoading;

  /// The application was read (MA.2).
  ///
  /// [labels] (field and level) and [rows] (each university's name, fee and
  /// whether it opens) come from the catalogue after the application, so
  /// each is null until it arrives.
  const factory ApplicationDetailsState.loaded({
    required ApplicationDetails details,
    ApplicationLabels? labels,
    List<UniversityRowInfo>? rows,
  }) = ApplicationDetailsLoaded;

  /// The id is not a valid one, or the server has no such application for
  /// this student (MA.7).
  const factory ApplicationDetailsState.notFound() = ApplicationDetailsNotFound;

  /// The read failed for another reason than the connection.
  const factory ApplicationDetailsState.failure(Failure failure) =
      ApplicationDetailsFailure;

  /// The read failed with no connection.
  const factory ApplicationDetailsState.offline() = ApplicationDetailsOffline;
}
