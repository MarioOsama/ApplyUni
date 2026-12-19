import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';

/// Keeps what the student typed in the application form beside the
/// selection, so moving between the form, Review and the sheets loses
/// nothing (spec 006 Edge Cases, data-model §2.3). With no selection it
/// keeps nothing.
class SaveApplicationDraftUseCase {
  /// Creates the use case.
  SaveApplicationDraftUseCase(this._selection);

  final SelectionRepository _selection;

  /// Keeps [draft].
  void call(ApplicationDraft draft) => _selection.saveDraft(draft);
}
