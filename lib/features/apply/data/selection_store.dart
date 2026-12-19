import 'dart:async';

import 'package:apply_uni_app/core/storage/user_data_cleaner.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';

/// Holds the selection and the form draft in memory for the life of the
/// app (spec 006, research R4), and tells listeners about each change.
///
/// The draft belongs to the selection: whenever the selection goes, so does
/// the draft (data-model §2.3).
///
/// As a [UserDataScope] it drops both on sign-out, and keeps both when the
/// session expires: the same student signs in again and carries on (spec
/// US6 #5). A different student never sees the draft: the form compares its
/// owner with the signed-in student (research R5).
class SelectionStore implements UserDataScope {
  final StreamController<Selection?> _changes =
      StreamController<Selection?>.broadcast(sync: true);

  Selection? _selection;

  /// The form draft, or null. Set it only beside a selection.
  ApplicationDraft? draft;

  /// The selection, or null.
  Selection? get selection => _selection;

  /// Every later change of the selection (not of the draft).
  Stream<Selection?> get changes => _changes.stream;

  /// Sets the selection to [selection]; null drops the draft too.
  void setSelection(Selection? selection) {
    if (selection == null) draft = null;
    if (selection == _selection) return;
    _selection = selection;
    _changes.add(selection);
  }

  @override
  Future<void> onSignedOut() async => setSelection(null);

  @override
  Future<void> onSessionExpired() async {}
}
