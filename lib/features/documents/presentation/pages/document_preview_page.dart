import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/delete_document_sheet.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_meta.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_preview_bar.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_preview_footer.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_preview_loading.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_preview_message.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/image_preview_view.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/pdf_page_pill.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/pdf_preview_view.dart';
import 'package:flutter/material.dart' show Scaffold;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The key of the plain cover shown over the content while the screen is
/// recorded or mirrored (FR-022a); the tests look for it.
@visibleForTesting
const Key coverKey = ValueKey('document-preview-cover');

/// The full-screen preview of one document (D.15 – D.19; spec 007 US6).
///
/// PROVISIONAL(R9): the bytes come from a download the backend doesn't have
/// yet; everything here is built and tested against fakes.
///
/// A top bar (close, name over type, delete), the content by state, and a
/// footer with the type, the details and Replace:
/// - D.15: an image on the ink backdrop, pinch to zoom;
/// - D.16: a PDF's pages on the Line colour with the "1 / 2" pill;
/// - D.17: shown while the file is fetched, and while a PDF opens (no
///   footer button yet);
/// - D.18: could not open, with Try again unless the file is of a kind the
///   app can't show; D.19: offline, with Try again. Neither has a footer.
///
/// It reads the [DocumentPreviewCubit] for the file and the
/// [DocumentsSummaryCubit] for the slot's name and date, which the route
/// provides and which work on a link opened cold. Screen privacy belongs to
/// the preview cubit, not to this page. While the phone records or mirrors
/// the screen the content is replaced by a plain cover (FR-022a).
///
/// Closing and Replace are the route's: [onClose] and [onReplace]. A null
/// [onReplace] draws no Replace button.
///
/// Delete is the page's own flow, run through the cubit (spec 007 US7): the
/// trash is drawn in every state, as the frames draw it (D.15 – D.19), when
/// [onDeleted] is given. A tap while the phone is offline says so in a
/// snackbar and opens nothing; otherwise D.8 names the file (the type when
/// the name is not known), and on Delete the cubit sends the request. Success
/// calls [onDeleted], which closes the preview; a failure shows a snackbar and
/// the preview stays. The trash, and Replace, are disabled while the request
/// runs, and the trash also while [canDelete] is false. A student who closed
/// the preview meanwhile sees nothing more. [pdfBuilder] is the seam for the
/// PDF viewer.
class DocumentPreviewPage extends StatelessWidget {
  /// Creates the page for the [type] slot.
  const DocumentPreviewPage({
    required this.type,
    required this.onClose,
    this.onReplace,
    this.onDeleted,
    this.canDelete = true,
    this.pdfBuilder = pdfxPreviewBuilder,
    super.key,
  });

  /// The slot being previewed.
  final DocumentType type;

  /// Closes the preview.
  final VoidCallback onClose;

  /// Starts replacing the document; null draws no Replace button.
  final VoidCallback? onReplace;

  /// Closes the preview once the document is deleted; null draws no trash
  /// button.
  final VoidCallback? onDeleted;

  /// Whether the trash takes taps; false draws it disabled, as while the
  /// slot's replacement is uploading. Ignored without [onDeleted].
  final bool canDelete;

  /// Builds the PDF viewer.
  final PdfPreviewBuilder pdfBuilder;

  // D.8 and the request. Every await may outlive the page, so each step
  // checks `context.mounted` before it touches the context.
  Future<void> _delete(BuildContext context, String name) async {
    final cubit = context.read<DocumentPreviewCubit>();
    final l10n = context.l10n;
    if (await cubit.isOffline()) {
      if (context.mounted) _say(context, l10n.offlineBanner);
      return;
    }
    if (!context.mounted) return;
    final confirmed = await showDeleteDocumentSheet(context, name: name);
    if (confirmed != true || !context.mounted) return;
    final outcome = await cubit.delete();
    if (!context.mounted) return;
    switch (outcome) {
      case DeleteOutcome.deleted:
        onDeleted?.call();
      case DeleteOutcome.failed:
        _say(context, l10n.documentsDeleteFailed, tone: AppSnackbarTone.failed);
      case DeleteOutcome.offline:
        _say(context, l10n.offlineBanner);
      // The session handler owns the 401; a second tap has no effect.
      case DeleteOutcome.signedOut || DeleteOutcome.ignored:
        break;
    }
  }

  void _say(
    BuildContext context,
    String message, {
    AppSnackbarTone tone = AppSnackbarTone.neutral,
  }) => showAppSnackbar(context, message: message, tone: tone);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final document = context.select<DocumentsSummaryCubit, StoredDocument?>(
      (cubit) => switch (cubit.state) {
        DocumentsSummaryKnown(:final status) => status.of(type),
        DocumentsSummaryUnknown() => null,
      },
    );
    final typeLabel = switch (type) {
      DocumentType.passport => l10n.documentsPassport,
      DocumentType.attachment => l10n.documentsAttachment,
    };
    return BlocBuilder<DocumentPreviewCubit, DocumentPreviewState>(
      builder: (context, state) {
        final meta = document == null ? null : documentMeta(context, document);
        final hasFooter =
            state is DocumentPreviewOpening ||
            state is DocumentPreviewImage ||
            state is DocumentPreviewPdf;
        // A PDF is "opening" until the viewer reports its pages.
        final replaceable =
            state is DocumentPreviewImage ||
            (state is DocumentPreviewPdf && state.pages > 0);
        return Scaffold(
          backgroundColor: AppColors.ghost,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DocumentPreviewBar(
                typeLabel: typeLabel,
                name: document?.fileName,
                onClose: onClose,
                onDelete: onDeleted == null
                    ? null
                    : () => unawaited(
                        _delete(context, document?.fileName ?? typeLabel),
                      ),
                canDelete: canDelete && !state.deleting,
              ),
              Expanded(
                // The bar pads the top inset and the footer the bottom one;
                // the content must not add them again (pdfx's viewer wraps its
                // pages in a SafeArea). With no footer the content keeps the
                // bottom inset, which the messages pad themselves.
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: hasFooter,
                  child: _Content(
                    state: state,
                    label: l10n.documentsPreviewImageLabel(
                      document?.fileName ?? typeLabel,
                    ),
                    pdfBuilder: pdfBuilder,
                  ),
                ),
              ),
              if (hasFooter)
                DocumentPreviewFooter(
                  text: meta == null
                      ? typeLabel
                      : l10n.documentsPreviewFooter(typeLabel, meta),
                  onReplace: replaceable ? onReplace : null,
                  replaceEnabled: !state.deleting,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.state,
    required this.label,
    required this.pdfBuilder,
  });

  final DocumentPreviewState state;
  final String label;
  final PdfPreviewBuilder pdfBuilder;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DocumentPreviewCubit>();
    return switch (state) {
      DocumentPreviewOpening() => const DocumentPreviewLoading(),
      DocumentPreviewImage(:final bytes, :final captured) => _covered(
        captured: captured,
        child: ImagePreviewView(
          bytes: bytes,
          label: label,
          onUnreadable: cubit.contentUnreadable,
        ),
      ),
      DocumentPreviewPdf(
        :final bytes,
        :final page,
        :final pages,
        :final captured,
      ) =>
        _covered(
          captured: captured,
          child: ColoredBox(
            color: AppColors.line,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Kept mounted all along, so its pages and the zoom survive a
                // recording starting.
                pdfBuilder(
                  bytes: bytes,
                  onPageChanged: cubit.pageChanged,
                  onUnreadable: cubit.contentUnreadable,
                ),
                if (pages == 0)
                  const DocumentPreviewLoading()
                else
                  PositionedDirectional(
                    start: 0,
                    end: 0,
                    bottom: AppSpacing.s16,
                    child: Center(
                      child: PdfPagePill(page: page, pages: pages),
                    ),
                  ),
              ],
            ),
          ),
        ),
      DocumentPreviewCannotShow() => const DocumentPreviewMessage.cannotShow(),
      DocumentPreviewFailure(:final retryable) =>
        retryable
            ? DocumentPreviewMessage.failure(onRetry: cubit.retry)
            : const DocumentPreviewMessage.cannotShow(),
      DocumentPreviewOffline() => DocumentPreviewMessage.offline(
        onRetry: cubit.retry,
      ),
    };
  }

  // While the screen is recorded or mirrored, an opaque cover goes over the
  // content, which stays mounted under it.
  Widget _covered({required bool captured, required Widget child}) => Stack(
    fit: StackFit.expand,
    children: [
      ExcludeSemantics(excluding: captured, child: child),
      if (captured) const ColoredBox(key: coverKey, color: AppColors.ink),
    ],
  );
}
