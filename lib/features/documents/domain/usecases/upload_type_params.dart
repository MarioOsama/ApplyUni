import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:equatable/equatable.dart';

/// Names the slot whose upload a use case acts on.
class UploadTypeParams extends Equatable {
  /// Creates the params for [type].
  const UploadTypeParams(this.type);

  /// The slot.
  final DocumentType type;

  @override
  List<Object?> get props => [type];
}
