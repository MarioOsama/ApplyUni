import 'package:equatable/equatable.dart';

/// The copy `requireAccount` puts in the account sheet (spec 005 FR-026,
/// data-model §1): what the guest is asked and why an account is needed.
///
/// Each caller builds its own from its strings. For Apply, "Sign in to
/// apply" and a message naming the programme and the university. It lives
/// in memory only and is never stored, so closing the app forgets a
/// pending action (spec Edge Cases).
class AccountPrompt extends Equatable {
  /// Creates the sheet's [title] and [message].
  const AccountPrompt({required this.title, required this.message});

  /// The sheet's question, such as "Sign in to apply".
  final String title;

  /// Why an account is needed.
  final String message;

  @override
  List<Object?> get props => [title, message];
}
