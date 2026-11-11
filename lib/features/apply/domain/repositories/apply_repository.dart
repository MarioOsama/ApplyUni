import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:fpdart/fpdart.dart';

/// The student's applications on the server (spec 006, contracts/
/// apply-saved-api.md §2). It never throws.
// A contract the data layer implements and tests mock; US5 adds the read of
// past applications (T055).
// ignore: one_member_abstracts
abstract interface class ApplyRepository {
  /// Sends one application.
  ///
  /// Right [ApplicationSent] when accepted, or [UniversitiesGone] when the
  /// server says some of the universities don't exist. Left
  /// `ValidationFailure` with the keys `fullName`, `phone` and
  /// `universityIds` for the fields the server rejected; any other failure
  /// as the data layer maps it (a 401 is an expiry).
  Future<Either<Failure, ApplyOutcome>> submit(ApplyParams params);
}
