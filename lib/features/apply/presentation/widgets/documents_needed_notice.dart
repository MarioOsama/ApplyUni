import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:flutter/widgets.dart';

/// The notice at the top of Review while the student has documents still to
/// upload (spec 007 US10, FR-023a, FR-023b): the warning banner naming what
/// is missing, and "Go to My documents".
///
/// It stands where the send-failed banner would, and Send is unavailable
/// while it shows. It is not an error: the server refusing the send for
/// missing documents shows this too. Drawn from tokens in AP.11's layout,
/// with no Claude Design frame (approved in spec 007's plan).
class DocumentsNeededNotice extends StatelessWidget {
  /// Creates the notice for the [missing] documents (never empty) and the
  /// button's [onOpenDocuments].
  const DocumentsNeededNotice({
    required this.missing,
    required this.onOpenDocuments,
    super.key,
  });

  /// The documents still to upload.
  final Set<DocumentType> missing;

  /// Called by "Go to My documents".
  final VoidCallback onOpenDocuments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final passport = missing.contains(DocumentType.passport);
    final attachment = missing.contains(DocumentType.attachment);
    final message = switch ((passport, attachment)) {
      (true, false) => l10n.applyDocumentsMissingPassport,
      (false, true) => l10n.applyDocumentsMissingAttachment,
      // Both, and the empty set no caller passes.
      _ => l10n.applyDocumentsMissingBoth,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppBanner.warning(body: message),
        SizedBox(height: AppSpacing.s12),
        AppButton.outline(
          label: l10n.applyDocumentsGo,
          onPressed: onOpenDocuments,
        ),
      ],
    );
  }
}
