import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'documents_summary_state.freezed.dart';

/// What the Profile row knows about the student's documents (D.14, spec
/// 007 data-model §2.4).
///
/// The generated `toString` prints the status through its own `toString`s,
/// which hold the slot types and kinds only, never a file name.
@freezed
sealed class DocumentsSummaryState with _$DocumentsSummaryState {
  /// Nothing read yet, or the last read failed: the row has no summary line.
  const factory DocumentsSummaryState.unknown() = DocumentsSummaryUnknown;

  /// The status is known: the row says which documents are uploaded.
  const factory DocumentsSummaryState.known(DocumentsStatus status) =
      DocumentsSummaryKnown;
}

/// What the Profile row says about a known status (D.14).
extension DocumentsSummaryKnownX on DocumentsSummaryKnown {
  /// Whether a passport is listed.
  bool get hasPassport => status.passport != null;

  /// How many attachments are listed.
  int get attachmentCount => status.attachments.length;
}
