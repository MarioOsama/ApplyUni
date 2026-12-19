import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_empty_state.dart';
import 'package:flutter/widgets.dart';

/// The error-with-retry state of a data screen (C:EmptyState neutral,
/// FR-026): a cloud-off bubble, the caller's title and body, and a
/// localized "Retry" primary action.
///
/// The caller maps its `Failure` to the localized title and body; this
/// widget never shows raw server text (CLAUDE.md §6).
class AppErrorState extends StatelessWidget {
  /// Creates an error state whose primary action calls [onRetry].
  const AppErrorState({
    required this.title,
    required this.body,
    required this.onRetry,
    this.retryLabel,
    this.secondaryLabel,
    this.onSecondary,
    super.key,
  }) : assert(
         (secondaryLabel == null) == (onSecondary == null),
         'secondaryLabel and onSecondary are given together or not at all.',
       );

  /// The headline, for example "We couldn't load programmes".
  final String title;

  /// What went wrong and what to do, in the student's language.
  final String body;

  /// Called by the Retry action.
  final VoidCallback onRetry;

  /// The Retry action's label, when a screen's frames name it differently
  /// (the catalogue's "Try again", spec 005); "Retry" when null.
  final String? retryLabel;

  /// An optional second action's label, for example "Contact us".
  final String? secondaryLabel;

  /// Called by the second action.
  final VoidCallback? onSecondary;

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      icon: AppIcons.cloudOff,
      title: title,
      body: body,
      tone: AppEmptyTone.neutral,
      primaryLabel: retryLabel ?? context.l10n.actionRetry,
      onPrimary: onRetry,
      secondaryLabel: secondaryLabel,
      onSecondary: onSecondary,
    );
  }
}
