import 'package:freezed_annotation/freezed_annotation.dart';

part 'pre_prompt_state.freezed.dart';

/// Where the pre-prompt (N.6) is, for the screen that opens it (spec 008
/// US4, data-model §3).
@freezed
sealed class PrePromptState with _$PrePromptState {
  /// Nothing is happening: the sheet is closed.
  const factory PrePromptState.idle() = PrePromptIdle;

  /// The sheet is open (and recorded as shown).
  const factory PrePromptState.open() = PrePromptOpen;

  /// The student chose "Turn on notifications" and the system's question (or
  /// Settings) is up.
  const factory PrePromptState.asking() = PrePromptAsking;
}
