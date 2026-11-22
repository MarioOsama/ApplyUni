import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_outcome.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:fpdart/fpdart.dart';

/// The student's applications on the server (spec 006, contracts/
/// apply-saved-api.md §2). It never throws.
abstract interface class ApplyRepository {
  /// Sends one application.
  ///
  /// Right [ApplicationSent] when accepted, or [UniversitiesGone] when the
  /// server says a university or programme in the send isn't there. Left
  /// `ValidationFailure` with the keys `fullName` and `universities` for
  /// what the server rejected (and the problem+json keys, kept); any other
  /// failure as the data layer maps it (a 401 is an expiry). Contracts
  /// §2.1.
  Future<Either<Failure, ApplyOutcome>> submit(ApplyParams params);

  /// The applications the student already sent, in the server's order; an
  /// empty list when there are none (contracts §2.2; research R16). Left as
  /// the data layer maps failures.
  Future<Either<Failure, List<PastApplication>>> getPastApplications();
}
