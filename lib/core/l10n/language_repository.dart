import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:fpdart/fpdart.dart';

/// Stores the user's explicit language choice.
///
/// Like every repository, it never throws: storage errors come back as a
/// [Failure] on the left.
abstract interface class LanguageRepository {
  /// The language the user chose earlier, or `null` when nothing valid was
  /// saved.
  ///
  /// A missing or unsupported stored value is `Right(null)`, not a failure.
  Future<Either<Failure, AppLanguage?>> readSaved();

  /// Saves [language] as the user's explicit choice.
  Future<Either<Failure, Unit>> save(AppLanguage language);
}
