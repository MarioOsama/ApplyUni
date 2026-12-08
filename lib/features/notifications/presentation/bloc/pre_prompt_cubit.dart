import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/mark_pre_prompt_shown_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/should_show_pre_prompt_usecase.dart';
import 'package:apply_uni_app/features/notifications/domain/usecases/turn_on_notifications_usecase.dart';
import 'package:apply_uni_app/features/notifications/presentation/bloc/pre_prompt_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

export 'pre_prompt_state.dart';

/// The pre-prompt's logic (N.6; spec 008 US4, FR-017 – FR-019): whether the
/// sheet is due, recording that it was shown, and what "Turn on
/// notifications" does.
///
/// The cubit knows nothing of screens: the host (`NotificationsPrePromptHost`)
/// owns where the student is and opens the sheet, and tells the cubit when it
/// did. It exists only while a student is signed in (the app layer builds it
/// then), so it asks the use case with `signedIn: true`.
///
/// The sheet is recorded as shown the moment it opens ([sheetOpened]), not
/// when it is answered: a back, a swipe down, a banner tap that closes root
/// sheets and a kill of the app all then count the same (FR-019). The
/// answer is the only thing that follows the close.
class PrePromptCubit extends Cubit<PrePromptState> {
  /// Creates the cubit.
  PrePromptCubit({
    required ShouldShowPrePromptUseCase shouldShow,
    required MarkPrePromptShownUseCase markShown,
    required TurnOnNotificationsUseCase turnOn,
  }) : _shouldShow = shouldShow,
       _markShown = markShown,
       _turnOn = turnOn,
       super(const PrePromptState.idle());

  final ShouldShowPrePromptUseCase _shouldShow;
  final MarkPrePromptShownUseCase _markShown;
  final TurnOnNotificationsUseCase _turnOn;

  bool _checking = false;

  // Once the sheet was shown, nothing is read again.
  bool _done = false;

  /// Whether the sheet is due: the flag unset and notifications not already
  /// allowed. False while a check is running, while the sheet is open or
  /// asking, and once it has been shown.
  ///
  /// The permission is read from the phone, which is slow enough for the
  /// student to leave Explore meanwhile: the caller checks again where they
  /// are before it opens the sheet.
  Future<bool> check() async {
    if (_done || _checking || state is! PrePromptIdle) return false;
    _checking = true;
    try {
      final result = await _shouldShow(
        const ShouldShowPrePromptParams(signedIn: true),
      );
      // The use case never fails; a failure would mean "not due".
      return !isClosed && result.getOrElse((_) => false);
    } finally {
      _checking = false;
    }
  }

  /// The sheet opened: records it as shown, for good.
  Future<void> sheetOpened() async {
    if (isClosed) return;
    _done = true;
    emit(const PrePromptState.open());
    await _markShown(const NoParams());
  }

  /// The sheet closed without "Turn on notifications": "Not now", a swipe
  /// down, back, the barrier. No question follows (FR-019).
  void sheetDismissed() {
    if (!isClosed) emit(const PrePromptState.idle());
  }

  /// "Turn on notifications": the system's question shows, or Settings opens
  /// when the phone won't ask (R15). Whatever the answer, the student stays
  /// where they are (FR-021): nothing else changes.
  Future<void> turnOn() async {
    if (isClosed) return;
    emit(const PrePromptState.asking());
    await _turnOn(const NoParams());
    if (!isClosed) emit(const PrePromptState.idle());
  }
}
