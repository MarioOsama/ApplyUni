import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_cubit.dart';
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

/// The full-screen preview of one stored file (D.15 – D.19; spec 007 US6).
///
/// A top bar (close, name over type, delete), the content by state, and a
/// footer with the type, the details and Replace (the passport only):
/// - D.15: an image on the ink backdrop, pinch to zoom;
/// - D.16: a PDF's pages on the Line colour with the "1 / 2" pill;
/// - D.17: shown while the file is fetched, and while a PDF opens (no
///   footer button yet);
/// - D.18: could not open, with Try again unless the file is of a kind the
///   app can't show; D.19: offline, with Try again. Neither has a footer.
///
/// It reads the [DocumentPreviewCubit], which finds the file by its id and
/// keeps it as `document`: the bar and the footer name its type and file, so
/// every preview has them, whether it was pushed from My documents or opened
/// from a link. Until the file is found (a link, while the list is read) the
/// bar says "My documents" and the footer waits. Screen privacy belongs to
/// the preview cubit, not to this page. While the phone records or mirrors
/// the screen the content is replaced by a plain cover (FR-022a).
///
/// Closing, Replace and a file that is not on the list are the route's:
/// [onClose], [onReplace] and [onNotFound] (which sends the student back to
/// My documents). Only the passport has Replace: an attachment adds files
/// and replaces none. A null [onReplace] draws no Replace button.
///
/// Delete is the page's own flow, run through the cubit (spec 007 US7): the
/// trash is drawn in every state, as the frames draw it (D.15 – D.19), for
/// every file. A tap while the phone is offline says so in a snackbar and
/// opens nothing; otherwise D.8 names the file, and on Delete the cubit sends
/// the request. Success calls [onDeleted], which closes the preview; a
/// failure shows a snackbar and the preview stays. The trash, and Replace,
/// are disabled while the request runs, and the passport's also while
/// [passportReplacing] (a replacement is on its way). A student who closed
/// the preview meanwhile sees nothing more. [pdfBuilder] is the seam for the
/// PDF viewer.
class DocumentPreviewPage extends StatelessWidget {
  /// Creates the page.
  const DocumentPreviewPage({
    required this.onClose,
    required this.onDeleted,
    this.onReplace,
    this.onNotFound,
    this.passportReplacing = false,
    this.pdfBuilder = pdfxPreviewBuilder,
    super.key,
  });

  /// Closes the preview.
  final VoidCallback onClose;

  /// Starts replacing the passport; null draws no Replace button. Never
  /// drawn for an attachment.
  final VoidCallback? onReplace;

  /// Closes the preview once the file is deleted.
  final VoidCallback onDeleted;

  /// Called once when the file is not on the student's list any more: the
  /// route sends the student back to My documents. Null leaves the page on
  /// D.18's "can't show" message.
  final VoidCallback? onNotFound;

  /// Whether a passport replacement is uploading: the passport's Replace is
  /// left out and its trash is disabled. Attachments ignore it.
  final bool passportReplacing;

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
        onDeleted();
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
    return BlocConsumer<DocumentPreviewCubit, DocumentPreviewState>(
      listenWhen: (previous, current) =>
          current is DocumentPreviewNotFound &&
          previous is! DocumentPreviewNotFound,
      listener: (_, _) => onNotFound?.call(),
      builder: (context, state) {
        // Set before the content state arrives, so read at each build.
        final document = context.read<DocumentPreviewCubit>().document;
        final passport = document?.type == DocumentType.passport;
        // The file's type; "My documents" stands in while a link's file is
        // being found.
        final typeLabel = switch (document?.type) {
          DocumentType.passport => l10n.documentsPassport,
          DocumentType.attachment => l10n.documentsAttachment,
          null => l10n.documentsTitle,
        };
        final meta = document == null ? null : documentMeta(context, document);
        final hasFooter =
            document != null &&
            (state is DocumentPreviewOpening ||
                state is DocumentPreviewImage ||
                state is DocumentPreviewPdf);
        // A PDF is "opening" until the viewer reports its pages.
        final replaceable =
            state is DocumentPreviewImage ||
            (state is DocumentPreviewPdf && state.pages > 0);
        // A passport going up replaces this one: no Replace, no trash.
        final replacing = passport && passportReplacing;
        return Scaffold(
          backgroundColor: AppColors.ghost,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DocumentPreviewBar(
                typeLabel: typeLabel,
                name: document?.fileName,
                onClose: onClose,
                onDelete: () => unawaited(
                  _delete(context, document?.fileName ?? typeLabel),
                ),
                // Nothing to delete until the file is found.
                canDelete: document != null && !replacing && !state.deleting,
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
                  onReplace: passport && !replacing && replaceable
                      ? onReplace
                      : null,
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
      // A file that is not on the list sends the student back to My
      // documents (`onNotFound`); D.18 without Try again stands in until the
      // route has moved.
      DocumentPreviewCannotShow() ||
      DocumentPreviewNotFound() => const DocumentPreviewMessage.cannotShow(),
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
