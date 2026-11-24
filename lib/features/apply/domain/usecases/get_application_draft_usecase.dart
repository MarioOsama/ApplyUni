import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';

/// The application form's kept draft, or null (spec 006, data-model §2.3).
///
/// Whose it is matters: the caller compares its `ownerUserId` with the
/// signed-in student before using it (research R5).
class GetApplicationDraftUseCase {
  /// Creates the use case.
  GetApplicationDraftUseCase(this._selection);

  final SelectionRepository _selection;

  /// The draft, or null when there is none.
  ApplicationDraft? call() => _selection.draft;
}
