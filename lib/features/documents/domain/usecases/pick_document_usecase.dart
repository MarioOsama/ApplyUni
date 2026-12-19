import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_picker.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/document_uploads.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// What [PickDocumentUseCase] is asked.
class PickDocumentParams extends Equatable {
  /// Creates the params: pick a file from [source] to upload as [type].
  ///
  /// [currentName] is the name of the file now in the passport slot, if any.
  const PickDocumentParams(this.source, this.type, {this.currentName});

  /// Where to pick from.
  final PickSource source;

  /// What the file is uploaded as.
  final DocumentType type;

  /// The name of the file now in the slot; a photo never gets it.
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
/// A photo is named so it never equals a document already on the list or an
/// upload still running (FR-015a): the use case reads the names from the
/// session's documents and the uploads, and the picker numbers the photo
/// against them. A list that can't be read adds no names; the student's
/// [PickDocumentParams.currentName] is always avoided.
///
/// Always `Right`: refusals, a denied permission and a cancel are
/// [PickResult] cases, not failures.
class PickDocumentUseCase implements UseCase<PickResult, PickDocumentParams> {
  /// Creates the use case.
  const PickDocumentUseCase({
    required DocumentPicker picker,
    required DocumentsRepository documents,
    required DocumentUploads uploads,
  }) : _picker = picker,
       _documents = documents,
       _uploads = uploads;

  final DocumentPicker _picker;
  final DocumentsRepository _documents;
  final DocumentUploads _uploads;

  @override
  Future<Either<Failure, PickResult>> call(PickDocumentParams params) async =>
      Right(
        await _picker.pick(
          params.source,
          params.type,
          takenNames: await _takenNames(params.currentName),
        ),
      );

  // Every listed document's name and every upload's, as of now.
  Future<Set<String>> _takenNames(String? currentName) async {
    final status = (await _documents.getStatus()).toNullable();
    return {
      ?currentName,
      if (status != null) ...[
        ?status.passport?.fileName,
        for (final attachment in status.attachments) attachment.fileName,
      ],
      for (final job in _uploads.currentJobs) job.fileName,
    };
  }
}
