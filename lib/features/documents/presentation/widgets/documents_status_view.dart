import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_state.dart';
import 'package:flutter/widgets.dart';

/// D.10, D.12 and D.13: My documents when there is nothing to list, as the
/// frames draw them. Empty invites the student to upload (with the accepted
/// formats under the button); error and offline say what happened and offer
/// Try again.
///
/// The buttons carry the icons the frames draw (upload, refresh), so it
/// composes `AppEmptyState` without actions and adds its own button. It
/// scrolls, even when it fits, so a pull to refresh reaches it, and scrolls
/// instead of overflowing at large text scales. D.6's banner, when given,
/// comes first: a file refused on the empty screen shows it too. It has no
/// side padding but the frames' extra inset: the page's body already insets
/// it by the screen margin. The offline bar is the page's, above this.
class DocumentsStatusView extends StatelessWidget {
  /// Creates the view for [state], which must be an empty [DocumentsLoaded],
  /// a [DocumentsFailure] or a [DocumentsOffline].
  const DocumentsStatusView({
    required this.state,
    required this.onUpload,
    required this.onRetry,
    this.canUpload = true,
    this.banner,
    super.key,
  }) : assert(
         state is DocumentsFailure ||
             state is DocumentsOffline ||
             state is DocumentsLoaded,
         'Only empty, failure and offline have a status view.',
       );

  /// Which state to draw.
  final DocumentsState state;

  /// D.10's "Upload a document".
  final VoidCallback onUpload;

  /// "Try again" on D.12 and D.13.
  final VoidCallback onRetry;

  /// Whether D.10's button works; false while the phone is offline.
  final bool canUpload;

  /// D.6's rejection banner, drawn above D.10's content; null draws none.
  final Widget? banner;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = switch (state) {
      DocumentsOffline() => _Message(
        icon: AppIcons.cloudOff,
        tone: AppEmptyTone.neutral,
        title: l10n.documentsOfflineTitle,
        body: l10n.documentsOfflineBody,
        buttonLabel: l10n.documentsTryAgain,
        buttonIcon: AppIcons.refreshCw,
        onButton: onRetry,
      ),
      DocumentsFailure() => _Message(
        icon: AppIcons.circleAlert,
        tone: AppEmptyTone.neutral,
        title: l10n.documentsErrorTitle,
        body: l10n.documentsErrorBody,
        buttonLabel: l10n.documentsTryAgain,
        buttonIcon: AppIcons.refreshCw,
        onButton: onRetry,
      ),
      DocumentsLoaded() => _Message(
        // The frame draws an open folder; the icon set has only the closed
        // one.
        icon: AppIcons.folder,
        tone: AppEmptyTone.blush,
        title: l10n.documentsEmptyTitle,
        body: l10n.documentsEmptyBody,
        buttonLabel: l10n.documentsUpload,
        buttonIcon: AppIcons.upload,
        // Offline there is nothing to upload to.
        onButton: canUpload ? onUpload : null,
        hint: l10n.documentsFormatsHint,
      ),
      _ => const SizedBox.shrink(),
    };
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ConstrainedBox(
          // At least the visible height, so a pull on a short body works.
          constraints: BoxConstraints(
            minWidth: constraints.maxWidth,
            minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0,
          ),
          child: Align(
            alignment: AlignmentDirectional.topCenter,
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                vertical: AppSpacing.sectionGap,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The banner is as wide as the list's; the message has
                  // the frames' extra inset.
                  if (banner case final banner?) ...[
                    banner,
                    SizedBox(height: AppSpacing.sectionGap),
                  ],
                  Padding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: AppSpacing.s8,
                    ),
                    child: content,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.tone,
    required this.title,
    required this.body,
    required this.buttonLabel,
    required this.buttonIcon,
    required this.onButton,
    this.hint,
  });

  final IconData icon;
  final AppEmptyTone tone;
  final String title;
  final String body;
  final String buttonLabel;
  final IconData buttonIcon;
  final VoidCallback? onButton;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final hint = this.hint;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppEmptyState(icon: icon, tone: tone, title: title, body: body),
        // The gap AppEmptyState leaves above its own actions.
        SizedBox(height: AppSpacing.s24),
        AppButton.primary(
          label: buttonLabel,
          icon: buttonIcon,
          onPressed: onButton,
        ),
        if (hint != null) ...[
          SizedBox(height: AppSpacing.s16),
          Text(
            hint,
            style: context.appText.caption.copyWith(
              color: context.appColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
