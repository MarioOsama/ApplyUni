import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/duplicate_check.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/entities/sent_application.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_state.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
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

/// A notice Review shows once, when something the application named has
/// left the catalogue (FR-034).
///
/// Compared by identity, so the same notice twice still shows twice.
sealed class ReviewNotice {
  const ReviewNotice();
}

/// Universities left the catalogue and were removed (FR-034).
///
/// One removed university is named; several are only counted (Maro,
/// 2026-11-12: name one, count many).
final class UniversitiesRemovedNotice extends ReviewNotice {
  /// Creates the notice for the universities called [names].
  UniversitiesRemovedNotice(this.names);

  /// The removed universities' names, as the selection spelled them.
  final List<String> names;

  /// How many were removed.
  int get count => names.length;
}

/// "{name} is no longer in the catalogue": the selection ends with it
/// (FR-034).
final class ProgrammeLeftNotice extends ReviewNotice {
  /// Creates the notice for the programme called [name].
  ProgrammeLeftNotice(this.name);

  /// The programme's name, as the catalogue spelled it.
  final String name;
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
  /// last notice to show. [duplicates] is what the duplicate
  /// check found (FR-017); use [alreadyApplied] to read the marks.
  /// [countryNames] is the app's catalogue, for the Country row; null until
  /// it loads. [documentsMissing] holds the documents the student still has
  /// to upload, only when the server said so (the documents check, or the
  /// refusal of a send); null when they are complete or it isn't known
  /// (spec 007 US10, FR-023a).
  const factory ReviewState({
    Selection? selection,
    ApplicationDraft? draft,
    @Default(ProgrammeLabels.none) ProgrammeLabels labels,
    @Default(ReviewStatus.ready) ReviewStatus status,
    SentApplication? sent,
    Set<ApplyField>? backToForm,
    ReviewNotice? notice,
    @Default(DuplicateCheck.unchecked) DuplicateCheck duplicates,
    CountryCatalog? countryNames,
    Set<DocumentType>? documentsMissing,
  }) = _ReviewState;

  const ReviewState._();

  /// Whether Send, Edit, back and close are locked (FR-014).
  bool get isLocked =>
      status == ReviewStatus.sending || status == ReviewStatus.sent;

  /// Whether the documents notice shows and Send is unavailable (FR-023a).
  bool get needsDocuments => documentsMissing?.isNotEmpty ?? false;

  /// The selected universities marked "Already applied" (FR-017).
  ///
  /// The check's marks (every university of the matching past applications)
  /// intersected with the current selection, so removing a marked
  /// university clears its mark, and the notice once none are left, and a
  /// university added later from Edit is marked too, with no second check.
  Set<int> get alreadyApplied {
    final selected = selection;
    if (selected == null || duplicates.alreadyApplied.isEmpty) return const {};
    return {
      for (final offering in selected.universities)
        if (duplicates.alreadyApplied.contains(offering.universityId))
          offering.universityId,
    };
  }

  // The draft holds the name and the phone (FR-033).
  @override
  String toString() =>
      'ReviewState(status: $status, universities: ${selection?.count}, '
      'hasDraft: ${draft != null}, '
      'alreadyApplied: ${alreadyApplied.length})';
}
