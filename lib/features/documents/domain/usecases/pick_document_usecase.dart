import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_picker.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What [PickDocumentUseCase] is asked.
class PickDocumentParams extends Equatable {
  /// Creates the params: pick a file from [source] for the [type] slot.
  ///
  /// [currentName] is the name of the file now in that slot, if any.
  const PickDocumentParams(this.source, this.type, {this.currentName});

  /// Where to pick from.
  final PickSource source;

  /// The slot being filled.
  final DocumentType type;

  /// The name of the file now in the slot; a camera photo never gets it.
  final String? currentName;

  @override
  List<Object?> get props => [source, type, currentName];

  // The file name is the student's personal data (FR-030).
  @override
  String toString() =>
      'PickDocumentParams(source: ${source.name}, type: ${type.name})';
}

/// Lets the student pick a document and makes it ready to send (spec 007,
/// FR-013..FR-016).
///
/// Always `Right`: refusals, a denied permission and a cancel are
/// [PickResult] cases, not failures.
class PickDocumentUseCase implements UseCase<PickResult, PickDocumentParams> {
  /// Creates the use case.
  const PickDocumentUseCase(this._picker);

  final DocumentPicker _picker;

  @override
  Future<Either<Failure, PickResult>> call(PickDocumentParams params) async =>
      Right(
        await _picker.pick(
          params.source,
          params.type,
          currentName: params.currentName,
        ),
      );
}
