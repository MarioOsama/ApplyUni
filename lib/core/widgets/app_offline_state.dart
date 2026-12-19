import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_empty_state.dart';
import 'package:flutter/widgets.dart';

/// The full-screen offline state (C:EmptyState neutral with wifi-off,
/// FR-026), for a screen that has nothing cached to show.
///
/// A screen that still has content shows the offline banner instead.
class AppOfflineState extends StatelessWidget {
  /// Creates an offline state. The localized "Retry" action appears only
  /// with an [onRetry]: a screen that reloads by itself when the connection
  /// returns can leave it out.
  const AppOfflineState({
    required this.title,
    required this.body,
    this.onRetry,
    this.retryLabel,
    super.key,
  });

  /// The headline, for example "You're offline".
  final String title;

  /// What the student can do, in their language.
  final String body;

  /// Called by the Retry action, or null for no action.
  final VoidCallback? onRetry;

  /// The Retry action's label, when a screen's frames name it differently
  /// (the catalogue's "Try again", spec 005); "Retry" when null.
  final String? retryLabel;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: AppIcons.wifiOff,
      title: title,
      body: body,
      tone: AppEmptyTone.neutral,
      primaryLabel: onRetry == null
          ? null
          : retryLabel ?? context.l10n.actionRetry,
      onPrimary: onRetry,
    );
  }
}
