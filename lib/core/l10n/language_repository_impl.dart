import 'package:apply_uni_app/core/error/exception_to_failure.dart';
import 'package:apply_uni_app/core/error/exceptions.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/language_repository.dart';
import 'package:apply_uni_app/core/storage/preferences_service.dart';
import 'package:fpdart/fpdart.dart';

/// [LanguageRepository] over [PreferencesService].
///
/// The preferences service owns the storage key; this class only converts
/// between [AppLanguage] and its stored code.
class LanguageRepositoryImpl implements LanguageRepository {
  /// Creates the repository over [_preferences].
  const LanguageRepositoryImpl(this._preferences);

  final PreferencesService _preferences;

  @override
  Future<Either<Failure, AppLanguage?>> readSaved() async {
    try {
      final code = await _preferences.readLanguageCode();
      return Right(AppLanguage.tryParse(code));
    } on AppException catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Either<Failure, Unit>> save(AppLanguage language) async {
    try {
      await _preferences.writeLanguageCode(language.name);
      return const Right(unit);
    } on AppException catch (e) {
      return Left(mapExceptionToFailure(e));
    }
  }
}
