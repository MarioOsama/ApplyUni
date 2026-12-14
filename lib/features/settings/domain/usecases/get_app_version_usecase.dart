import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/settings/domain/repositories/app_version_reader.dart';
import 'package:fpdart/fpdart.dart';

/// Reads the app's version and build for About (spec 009 US10, FR-049):
/// `1.0.0 (12)`.
///
/// A phone that can't answer is an [UnknownFailure]; About then shows no
/// value rather than a wrong one.
class GetAppVersionUseCase implements UseCase<String, NoParams> {
  /// Creates the use case over [reader].
  const GetAppVersionUseCase(AppVersionReader reader) : _reader = reader;

  final AppVersionReader _reader;

  @override
  Future<Either<Failure, String>> call(NoParams params) async {
    try {
      return Right(await _reader.read());
    } on Object {
      return const Left(Failure.unknown());
    }
  }
}
