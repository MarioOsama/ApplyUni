import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/saved/domain/entities/save_outcome.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_programme.dart';
import 'package:apply_uni_app/features/saved/domain/entities/saved_state.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/load_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/remove_saved_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/save_programme_usecase.dart';
import 'package:apply_uni_app/features/saved/domain/usecases/watch_saved_usecase.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/heart_state.dart';
import 'package:flutter/foundation.dart' show VoidCallback;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

export 'heart_state.dart';

/// The heart on one programme's details (P.1; spec 006 US7, FR-019 –
/// FR-024).
///
/// It follows the shared Saved list for the programme [_programmeId], and
/// asks for that list once ([init]); concurrent asks share one request. It
/// is only made for a signed-in student: `Wishlist` answers 401 without a
/// session, which would run the session-expiry flow, so a guest's heart
/// never gets one (the app layer decides).
///
/// A tap saves or removes at once (optimistic, in the store). Saving shows
/// F.7 as soon as the heart fills, without waiting for the server, and
/// never when offline: nothing changes then. A failure undoes the change
/// and shows F.8 with a Retry that repeats it. Removing shows nothing on
/// success; F.1's Undo is the Saved list's.
///
/// Every effect goes through the state, compared by identity (see
/// [HeartEffect]). Nothing is emitted once the cubit is closed; a Retry
/// from a message that outlives the page still makes its change, only
/// without a message of its own.
class HeartCubit extends Cubit<HeartState> {
  /// Creates the cubit for programme [programmeId] and starts following the
  /// list.
  HeartCubit({
    required int programmeId,
    required LoadSavedUseCase loadSaved,
    required WatchSavedUseCase watchSaved,
    required SaveProgrammeUseCase saveProgramme,
    required RemoveSavedProgrammeUseCase removeSaved,
  }) : _programmeId = programmeId,
       _loadSaved = loadSaved,
       _watchSaved = watchSaved,
       _saveProgramme = saveProgramme,
       _removeSaved = removeSaved,
       super(_stateOf(watchSaved.current, programmeId)) {
    _changes = watchSaved(const NoParams()).listen(_onSaved);
  }

  final int _programmeId;
  final LoadSavedUseCase _loadSaved;
  final WatchSavedUseCase _watchSaved;
  final SaveProgrammeUseCase _saveProgramme;
  final RemoveSavedProgrammeUseCase _removeSaved;

  late final StreamSubscription<SavedState> _changes;

  // A change of this programme is under way, from the tap to the reply: a
  // second tap in the same frame is ignored (the store's pending mark comes
  // only after the connectivity check).
  bool _busy = false;

  // A save is in flight and its F.7 has not shown yet.
  bool _announcing = false;

  /// Asks for the Saved list, unless it is loaded or loading. The heart
  /// follows the answer through the list's changes, so a failure is not
  /// reported here: the heart stays enabled and its next tap asks again.
  Future<void> init() async {
    await _loadSaved(const LoadSavedParams());
  }

  /// A tap on the heart: saves [programme] if it is not saved, removes it
  /// if it is. Ignored while disabled.
  ///
  /// [programme] is taken now because the new row is built from it.
  Future<void> toggle(Programme programme) async {
    if (_busy || !state.enabled) return;
    _busy = true;
    try {
      if (!await _loaded(retry: () => toggle(programme))) {
        return;
      }
      if (_isSaved(_watchSaved.current)) {
        await _remove();
      } else {
        await _save(programme);
      }
    } finally {
      _busy = false;
    }
  }

  /// Saves [programme], waiting for the list first: the pending save of a
  /// guest who signed in from F.9 (US7 #4). Shows F.7 also when the list
  /// already had it. Ignored while a change is under way.
  Future<void> save(Programme programme) async {
    if (_busy) return;
    _busy = true;
    try {
      if (!await _loaded(retry: () => save(programme))) {
        return;
      }
      if (_isSaved(_watchSaved.current)) {
        _announce(HeartSaved());
      } else {
        await _save(programme);
      }
    } finally {
      _busy = false;
    }
  }

  /// Takes the programme out of the list, for F.8's Retry of a removal.
  Future<void> remove() async {
    if (_busy) return;
    _busy = true;
    try {
      await _remove();
    } finally {
      _busy = false;
    }
  }

  // True once the list is loaded. A failed load shows its own message and
  // is false; the heart stays enabled so the next tap asks again. [retry]
  // is that message's Retry.
  Future<bool> _loaded({required Future<void> Function() retry}) async {
    if (_watchSaved.current is SavedLoaded) return true;
    final result = await _loadSaved(const LoadSavedParams());
    if (isClosed) return false;
    return result.fold((failure) {
      _failed(failure, removing: false, retry: () => unawaited(retry()));
      return false;
    }, (_) => true);
  }

  Future<void> _save(Programme programme) async {
    _announcing = true;
    final result = await _saveProgramme(
      SaveProgrammeParams(SavedProgramme.fromProgramme(programme)),
    );
    _announcing = false;
    if (isClosed) return;
    switch (result) {
      case Left(value: final failure):
        _failed(
          failure,
          removing: false,
          retry: () => unawaited(save(programme)),
        );
      // The heart's own change showed F.7 already.
      case Right(value: SaveOutcome.saved):
        break;
      case Right(value: SaveOutcome.programmeGone):
        _announce(HeartProgrammeGone(programme.name));
    }
  }

  Future<void> _remove() async {
    final result = await _removeSaved(_programmeId);
    if (isClosed) return;
    result.fold(
      (failure) => _failed(
        failure,
        removing: true,
        retry: () => unawaited(remove()),
      ),
      (_) {},
    );
  }

  void _failed(
    Failure failure, {
    required bool removing,
    required VoidCallback retry,
  }) {
    if (isClosed) return;
    switch (failure) {
      case NetworkFailure():
        _announce(HeartOffline());
      // The session ended: the router opens Sign in, and a message on top
      // of it would only be noise.
      case UnauthorizedFailure():
        break;
      case TimeoutFailure() ||
          ServerFailure() ||
          ValidationFailure() ||
          CacheFailure() ||
          UnknownFailure():
        _announce(HeartFailed(removing: removing, retry: retry));
    }
  }

  void _announce(HeartEffect effect) {
    if (!isClosed) emit(state.withEffect(effect));
  }

  void _onSaved(SavedState saved) {
    if (isClosed) return;
    final next = _stateOf(saved, _programmeId);
    // F.7 the moment the heart fills, which is before the server answers.
    // Offline, nothing is inserted, so it never shows.
    final announce = _announcing && next.saved && !state.saved;
    if (announce) _announcing = false;
    emit(
      HeartState(
        saved: next.saved,
        enabled: next.enabled,
        effect: announce ? HeartSaved() : state.effect,
      ),
    );
  }

  bool _isSaved(SavedState saved) =>
      saved is SavedLoaded && saved.contains(_programmeId);

  // What the heart shows for [saved]: filled when listed; enabled once the
  // list is loaded (or its load failed, so a tap can ask again) and no
  // change to it is in flight.
  static HeartState _stateOf(SavedState saved, int programmeId) =>
      switch (saved) {
        SavedLoaded() => HeartState(
          saved: saved.contains(programmeId),
          enabled: !saved.isPending(programmeId),
        ),
        SavedFailed() => const HeartState(enabled: true),
        SavedIdle() || SavedLoading() => const HeartState(),
      };

  @override
  Future<void> close() async {
    await _changes.cancel();
    return super.close();
  }
}
