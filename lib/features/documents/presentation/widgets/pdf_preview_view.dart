import 'dart:async';
import 'dart:typed_data';

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/pdf_preview_document.dart';
import 'package:flutter/widgets.dart';
import 'package:pdfx/pdfx.dart';

/// Builds the PDF viewer of the preview (D.16).
///
/// The page takes it as a seam, so widget tests don't need pdfx's platform
/// renderer. [onPageChanged] gets the page in view and the page count (the
/// first call, once the file is open, is page 1); [onUnreadable] says the
/// bytes couldn't be opened or drawn.
typedef PdfPreviewBuilder =
    Widget Function({
      required Uint8List bytes,
      required void Function(int page, int pages) onPageChanged,
      required VoidCallback onUnreadable,
    });

/// The real [PdfPreviewBuilder]: a [PdfPreviewView].
Widget pdfxPreviewBuilder({
  required Uint8List bytes,
  required void Function(int page, int pages) onPageChanged,
  required VoidCallback onUnreadable,
}) => PdfPreviewView(
  bytes: bytes,
  onPageChanged: onPageChanged,
  onUnreadable: onUnreadable,
);

/// A PDF's pages, vertical and pinch to zoom, from pdfx's `PdfViewPinch`
/// (D.16; spec 007 US6).
///
/// It draws the pages on the Line colour and shows nothing while the file
/// opens or if it fails: the page covers it with D.17 until the first
/// [onPageChanged], and answers [onUnreadable] with D.18. The document and
/// the temporary copy it may need are closed with the view
/// ([PdfPreviewDocument]).
class PdfPreviewView extends StatefulWidget {
  /// Creates the viewer for [bytes].
  const PdfPreviewView({
    required this.bytes,
    required this.onPageChanged,
    required this.onUnreadable,
    super.key,
  });

  /// The PDF.
  final Uint8List bytes;

  /// See [PdfPreviewBuilder].
  final void Function(int page, int pages) onPageChanged;

  /// Called once, if the file can't be opened or drawn.
  final VoidCallback onUnreadable;

  @override
  State<PdfPreviewView> createState() => _PdfPreviewViewState();
}

class _PdfPreviewViewState extends State<PdfPreviewView> {
  late final Future<PdfPreviewDocument> _opened;
  late final PdfControllerPinch _controller;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _opened = PdfPreviewDocument.open(widget.bytes);
    _controller = PdfControllerPinch(
      document: _opened.then((opened) => opened.document),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    // Closed after the viewer let go of its pages.
    unawaited(_opened.then((opened) => opened.close(), onError: (_) {}));
    super.dispose();
  }

  void _loaded(PdfDocument document) =>
      widget.onPageChanged(1, document.pagesCount);

  void _paged(int page) {
    final pages = _controller.pagesCount;
    if (pages != null) widget.onPageChanged(page, pages);
  }

  // Reported once, and never while building.
  void _unreadable(Object _) {
    if (_failed) return;
    _failed = true;
    widget.onUnreadable();
  }

  @override
  Widget build(BuildContext context) => PdfViewPinch(
    controller: _controller,
    onDocumentLoaded: _loaded,
    onPageChanged: _paged,
    onDocumentError: _unreadable,
    padding: AppSpacing.s16,
    backgroundDecoration: const BoxDecoration(color: AppColors.white),
    // pdfx's own loader and error text are not ours to show (§6).
    builders: PdfViewPinchBuilders<DefaultBuilderOptions>(
      options: const DefaultBuilderOptions(),
      documentLoaderBuilder: (_) => const SizedBox.shrink(),
      errorBuilder: (_, _) => const SizedBox.shrink(),
    ),
  );
}
