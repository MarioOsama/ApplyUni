import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/entities/sent_application.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_state.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'review_state.freezed.dart';

/// Where Review is in sending (AP.9 – AP.12).
enum ReviewStatus {
  /// Ready to send (AP.9).
  ready,

  /// Sending: everything is locked (AP.10, FR-014).
  sending,

  /// The send failed; everything is kept and Try again sends again (AP.11).
  failed,

  /// The phone was offline: nothing was sent (AP.12).
  offline,

  /// The server accepted it (AP.13 opens).
  sent,
}

/// "{n} universities are no longer available and were removed" (FR-034).
///
/// Compared by identity, so the same count twice still shows twice.
class UniversitiesRemovedNotice {
  /// Creates the notice for [count] removed universities.
  UniversitiesRemovedNotice(this.count);

  /// How many were removed.
  final int count;
}

/// Review (AP.9 – AP.12; spec 006 US4, FR-013 – FR-016).
@Freezed(toStringOverride: false)
abstract class ReviewState with _$ReviewState {
  /// Creates a [ReviewState].
  ///
  /// [selection] follows the selection; null once it is gone. [draft] is
  /// the form's draft, or null when it isn't the signed-in student's (the
  /// page then goes back to the form). [sent] is set with
  /// [ReviewStatus.sent]. [backToForm] holds the fields the server
  /// rejected: the page returns them to the form (FR-016). [notice] is the
  /// last "removed" notice to show.
  const factory ReviewState({
    Selection? selection,
    ApplicationDraft? draft,
    @Default(ProgrammeLabels.none) ProgrammeLabels labels,
    @Default(ReviewStatus.ready) ReviewStatus status,
    SentApplication? sent,
    Set<ApplyField>? backToForm,
    UniversitiesRemovedNotice? notice,
  }) = _ReviewState;

  const ReviewState._();

  /// Whether Send, Edit, back and close are locked (FR-014).
  bool get isLocked =>
      status == ReviewStatus.sending || status == ReviewStatus.sent;

  // The draft holds the name and the phone (FR-033).
  @override
  String toString() =>
      'ReviewState(status: $status, universities: ${selection?.count}, '
      'hasDraft: ${draft != null})';
}
