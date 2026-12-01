import 'dart:async';
import 'dart:typed_data';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// A JPEG or PNG on the ink backdrop, fitted inside the view, with pinch to
/// zoom and a "Pinch to zoom" hint (D.15; spec 007 US6).
///
/// The picture is decoded from [bytes] only. The image cache would keep the
/// decoded passport after the preview closes, so the view evicts its image
/// when it goes (FR-022). A file the engine can't decode calls
/// [onUnreadable] once, after the frame, which the page answers with D.18.
///
/// [label] is what a screen reader announces for the picture.
class ImagePreviewView extends StatefulWidget {
  /// Creates the view for [bytes].
  const ImagePreviewView({
    required this.bytes,
    required this.label,
    required this.onUnreadable,
    super.key,
  });

  /// The image file's content.
  final Uint8List bytes;

  /// The picture's screen-reader label.
  final String label;

  /// Called once if [bytes] can't be decoded.
  final VoidCallback onUnreadable;

  @override
  State<ImagePreviewView> createState() => _ImagePreviewViewState();
}

class _ImagePreviewViewState extends State<ImagePreviewView> {
  // One provider for the life of the view, so there is one cache entry to
  // evict.
  late final MemoryImage _image = MemoryImage(widget.bytes);
  bool _reported = false;

  @override
  void dispose() {
    unawaited(_image.evict());
    super.dispose();
  }

  // The error builder runs while building: the cubit is told after the
  // frame, once.
  void _unreadable() {
    if (_reported) return;
    _reported = true;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onUnreadable();
    });
  }

  @override
  Widget build(BuildContext context) {
    final hint = Text(
      context.l10n.documentsPreviewZoomHint,
      style: context.appText.caption.copyWith(color: AppColors.control),
      textAlign: TextAlign.center,
    );
    return ColoredBox(
      color: AppColors.ink,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Semantics(
            image: true,
            label: widget.label,
            child: InteractiveViewer(
              maxScale: _maxScale,
              child: Center(
                child: Image(
                  image: _image,
                  width: double.infinity,
                  fit: BoxFit.contain,
                  excludeFromSemantics: true,
                  errorBuilder: (_, _, _) {
                    _unreadable();
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
          ),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: AppSpacing.s16,
            child: IgnorePointer(child: ExcludeSemantics(child: hint)),
          ),
        ],
      ),
    );
  }
}

// How far a student can zoom in on a photo of a document: enough to read
// the machine-readable lines of a passport.
const double _maxScale = 5;
