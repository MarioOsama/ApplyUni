import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/language_repository.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:fpdart/fpdart.dart';

/// Saves the language the user explicitly picked.
///
/// Only explicit choices go through here; the auto-detected start language
/// is never saved (research R7), so the device rule keeps applying until the
/// user chooses.
class SetLanguageUseCase implements UseCase<Unit, AppLanguage> {
  /// Creates the use case over [_repository].
  const SetLanguageUseCase(this._repository);

  final LanguageRepository _repository;

  /// Saves [params] and returns the repository's result unchanged.
  @override
  Future<Either<Failure, Unit>> call(AppLanguage params) =>
      _repository.save(params);
}
