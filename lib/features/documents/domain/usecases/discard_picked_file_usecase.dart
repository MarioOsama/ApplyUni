import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/picked_file.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_picker.dart';
import 'package:fpdart/fpdart.dart';

/// Deletes the temporary copy of a picked file that will not be uploaded
/// (spec 007, FR-020).
///
/// Always `Right`: the picker never throws, and a file already gone is fine.
class DiscardPickedFileUseCase implements UseCase<Unit, PickedFile> {
  /// Creates the use case.
  const DiscardPickedFileUseCase(this._picker);

  final DocumentPicker _picker;

  @override
  Future<Either<Failure, Unit>> call(PickedFile params) async {
    await _picker.discard(params);
    return const Right(unit);
  }
}
