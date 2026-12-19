import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart';

/// The copy `requireAccount` puts in the account sheet (spec 005 FR-026,
/// data-model §1): what the guest is asked and why an account is needed.
///
/// Each caller builds its own from its strings. For Apply, "Sign in to
/// apply" and a message naming the programme and the university. It lives
/// in memory only and is never stored, so closing the app forgets a
/// pending action (spec Edge Cases).
///
/// Spec 006's F.9 adds three optional parts (the heart sheet): [icon],
/// [emphasis] and [stayLabel]. Without them the sheet is G.3's.
class AccountPrompt extends Equatable {
  /// Creates the sheet's [title] and [message].
  const AccountPrompt({
    required this.title,
    required this.message,
    this.icon,
    this.emphasis,
    this.stayLabel,
  });

  /// The sheet's question, such as "Sign in to apply".
  final String title;

  /// Why an account is needed.
  final String message;

  /// The glyph in the bubble, or null for the sign-in glyph.
  final IconData? icon;

  /// A part of [message] set in bold, such as a programme's name, or null
  /// for none.
  final String? emphasis;

  /// The last button's label, or null for "Stay as a guest".
  final String? stayLabel;

  @override
  List<Object?> get props => [title, message, icon, emphasis, stayLabel];
}
