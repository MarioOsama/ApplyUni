import 'dart:async';

import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';

/// [SelectionRepository] over the in-memory [SelectionStore] (spec 006,
/// research R4).
class SelectionRepositoryImpl implements SelectionRepository {
  /// Creates the repository over the app's one [SelectionStore].
  SelectionRepositoryImpl(this._store);

  final SelectionStore _store;

  @override
  Stream<Selection?> watch() {
    // The current value and the changes are taken in the same synchronous
    // step on listen, so no change can fall between them.
    StreamSubscription<Selection?>? changes;
    late final StreamController<Selection?> controller;
    controller = StreamController<Selection?>(
      onListen: () {
        controller.add(_store.selection);
        changes = _store.changes.listen(controller.add);
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  @override
  Selection? get current => _store.selection;

  @override
  void start(Selection selection) => _store.setSelection(selection);

  @override
  ToggleOutcome toggle(Offering offering) {
    final selection = _store.selection;
    if (selection == null) return ToggleOutcome.ignored;
    if (selection.contains(offering.universityId)) {
      final rest = [
        for (final o in selection.universities)
          if (o.universityId != offering.universityId) o,
      ];
      _store.setSelection(
        rest.isEmpty ? null : selection.withUniversities(rest),
      );
      return rest.isEmpty ? ToggleOutcome.cleared : ToggleOutcome.removed;
    }
    if (selection.isFull) return ToggleOutcome.limitReached;
    _store.setSelection(
      selection.withUniversities([...selection.universities, offering]),
    );
    return ToggleOutcome.added;
  }

  @override
  void remove(int universityId) {
    final selection = _store.selection;
    if (selection == null || !selection.contains(universityId)) return;
    final rest = [
      for (final o in selection.universities)
        if (o.universityId != universityId) o,
    ];
    _store.setSelection(rest.isEmpty ? null : selection.withUniversities(rest));
  }

  @override
  void replace(Selection selection) => _store.setSelection(selection);

  @override
  void clear() => _store.setSelection(null);

  @override
  void saveDraft(ApplicationDraft draft) {
    // A draft only makes sense beside a selection (data-model §2.3).
    if (_store.selection != null) _store.draft = draft;
  }

  @override
  ApplicationDraft? get draft => _store.draft;
}
