import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_message.dart';
import 'package:apply_uni_app/features/contact/domain/entities/contact_outcome.dart';
import 'package:fpdart/fpdart.dart';

/// Sends the Contact us form (spec 009 US7, research R11).
// ignore: one_member_abstracts
abstract interface class ContactRepository {
  /// Sends [message], as the signed-in student when there is a session and
  /// without one for a guest.
  ///
  /// A guest the server refuses is [ContactOutcome.needsAccount], not a
  /// failure. A signed-in student's 401 is an `UnauthorizedFailure`: the
  /// session-expired flow takes over (003).
  Future<Either<Failure, ContactOutcome>> send(ContactMessage message);
}
