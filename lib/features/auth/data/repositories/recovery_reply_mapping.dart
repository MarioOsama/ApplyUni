/// How the password-recovery and change-password 400 replies map to
/// outcomes (spec 004 research R2, contracts/recovery-api.md §2).
///
/// Every business error of these endpoints is a 400 wrapper told apart only
/// by its message. Messages are matched lower-cased and by substring, so
/// small wording changes still map. Each function returns `null` for a
/// reply it doesn't recognise, and the repository then maps the exception
/// as usual. The server's text is never shown to the student.
library;

import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/auth/domain/entities/change_password_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/request_code_outcome.dart';
import 'package:apply_uni_app/features/auth/domain/entities/verify_code_outcome.dart';

/// The `fieldErrors` key of a new password the server refused, the one its
/// validation replies use (`reset_validation_400.json`).
const String newPasswordField = 'NewPassword';

/// The wait before a new code when no number can be read: the server's
/// limit (research R1).
const int defaultResendSeconds = 60;

/// "Please wait N seconds before requesting a new code." →
/// `ResendTooSoon(N)`, or 60 when the number is missing.
ResendTooSoon? resendTooSoonOf(ServerException e) {
  if (e.statusCode != 400) return null;
  final text = _lower(e);
  if (!text.contains('wait') || !text.contains('seconds')) return null;
  final number = RegExp(r'\d+').firstMatch(text)?.group(0);
  return ResendTooSoon(int.tryParse(number ?? '') ?? defaultResendSeconds);
}

/// The rejection a code check or a reset 400 stands for.
///
/// "Too many …" → [CodeAttemptsExceeded]; "… expired …" without "invalid"
/// → [CodeExpired]; any other 400, such as "Invalid or expired code", →
/// [CodeInvalid] (FR-008's fallback). Never [CodeAccepted].
VerifyCodeOutcome? codeRejectionOf(ServerException e) {
  if (e.statusCode != 400) return null;
  final text = _lower(e);
  if (text.contains('too many')) return const CodeAttemptsExceeded();
  // "Invalid or expired code" also says "expired".
  if (text.contains('expired') && !text.contains('invalid')) {
    return const CodeExpired();
  }
  return const CodeInvalid();
}

/// A 400 about the password rules ("Passwords must …", joined with ` | `)
/// → a validation failure on [newPasswordField], so the form marks that
/// field (FR-015, FR-025).
Failure? newPasswordRefusalOf(ServerException e) {
  if (e.statusCode != 400 || !_lower(e).contains('password')) return null;
  return Failure.validation(
    fieldErrors: {
      newPasswordField: [?e.message],
    },
  );
}

/// "Incorrect password." → [WrongCurrentPassword] (FR-024, FR-031).
ChangePasswordOutcome? wrongCurrentPasswordOf(ServerException e) {
  if (e.statusCode != 400) return null;
  return _lower(e).contains('incorrect password')
      ? const WrongCurrentPassword()
      : null;
}

String _lower(ServerException e) => e.message?.toLowerCase() ?? '';
