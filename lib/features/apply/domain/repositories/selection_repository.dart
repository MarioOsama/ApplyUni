import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';

/// What [SelectionRepository.toggle] did.
enum ToggleOutcome {
  /// The university was picked.
  added,

  /// The university was unpicked; others are still picked.
  removed,

  /// The university was the last one: the selection is gone (FR-009).
  cleared,

  /// [Selection.max] are already picked: nothing changed (FR-004).
  limitReached,

  /// There is no selection of this programme to change: nothing changed.
  ignored,
}

/// The student's selection and form draft, kept on the phone for the life
/// of the app (spec 006, research R4; FR-009).
///
/// Every change is synchronous and goes out on [watch] at once. It never
/// fails: there is nothing to read or write but memory.
abstract interface class SelectionRepository {
  /// The selection now and after every change; null when there is none.
  /// A new listener gets the current value first.
  Stream<Selection?> watch();

  /// The selection now, or null.
  Selection? get current;

  /// Makes [selection] the selection, replacing any other.
  void start(Selection selection);

  /// Picks [offering] when it isn't picked and there is room, unpicks it
  /// when it is. Unpicking the last one clears the selection. With no
  /// selection it changes nothing and says [ToggleOutcome.ignored].
  ToggleOutcome toggle(Offering offering);

  /// Unpicks the university with [universityId]; the last one clears the
  /// selection.
  void remove(int universityId);

  /// Replaces the selection with [selection] (a refresh of its offerings,
  /// or a switch to another programme).
  void replace(Selection selection);

  /// Drops the selection and the form draft.
  void clear();

  /// Keeps [draft] beside the selection.
  void saveDraft(ApplicationDraft draft);

  /// The form draft, or null.
  ApplicationDraft? get draft;
}
