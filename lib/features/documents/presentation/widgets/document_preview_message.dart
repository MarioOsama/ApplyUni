import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

enum _MessageKind { failure, cannotShow, offline }

/// What the preview says when it has no file to show (D.18 and D.19; spec
/// 007 US6), as the frames draw them: an icon, a title, a body and, when
/// asking again could help, "Try again".
///
/// - [DocumentPreviewMessage.failure]: D.18, the file couldn't be opened.
/// - [DocumentPreviewMessage.cannotShow]: D.18 for a file the app can't
///   preview; trying again would not help, so there is no button.
/// - [DocumentPreviewMessage.offline]: D.19, under the "You're offline"
///   bar.
///
/// It composes `AppEmptyState` with its own button, as My documents'
/// status view does, because the frames' Try again carries the refresh icon
/// and `AppErrorState` always asks for a retry. It scrolls instead of
/// overflowing at large text sizes.
class DocumentPreviewMessage extends StatelessWidget {
  /// D.18: the document couldn't be opened; [onRetry] opens it again.
  const DocumentPreviewMessage.failure({
    required VoidCallback this.onRetry,
    super.key,
  }) : _kind = _MessageKind.failure;

  /// D.18 without Try again: the file is of a kind the app can't show.
  const DocumentPreviewMessage.cannotShow({super.key})
    : onRetry = null,
      _kind = _MessageKind.cannotShow;

  /// D.19: there is no connection; [onRetry] tries again.
  const DocumentPreviewMessage.offline({
    required VoidCallback this.onRetry,
    super.key,
  }) : _kind = _MessageKind.offline;

  /// Opens the document again; null for the message with no button.
  final VoidCallback? onRetry;

  final _MessageKind _kind;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final onRetry = this.onRetry;
    final (icon, title, body) = switch (_kind) {
      _MessageKind.failure => (
        AppIcons.circleAlert,
        l10n.documentsPreviewErrorTitle,
        l10n.documentsPreviewErrorBody,
      ),
      _MessageKind.cannotShow => (
        AppIcons.file,
        l10n.documentsPreviewCannotShowTitle,
        l10n.documentsPreviewCannotShowBody,
      ),
      _MessageKind.offline => (
        AppIcons.cloudOff,
        l10n.documentsPreviewOfflineTitle,
        l10n.documentsPreviewOfflineBody,
      ),
    };
    return SingleChildScrollView(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.screenMargin,
        end: AppSpacing.screenMargin,
        top: AppSpacing.s8,
        // The message has no footer under it to keep clear of the home
        // indicator.
        bottom: AppSpacing.s8 + MediaQuery.paddingOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_kind == _MessageKind.offline) ...[
            AppBanner.offline(body: l10n.offlineBanner),
            SizedBox(height: AppSpacing.sectionGap),
          ] else
            SizedBox(height: AppSpacing.sectionGap),
          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.s8,
            ),
            child: AppEmptyState(
              icon: icon,
              tone: AppEmptyTone.neutral,
              title: title,
              body: body,
            ),
          ),
          if (onRetry != null) ...[
            // The gap AppEmptyState leaves above its own actions.
            SizedBox(height: AppSpacing.s24),
            AppButton.primary(
              label: l10n.documentsTryAgain,
              icon: AppIcons.refreshCw,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}
