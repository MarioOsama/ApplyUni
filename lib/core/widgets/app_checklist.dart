import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/widgets.dart';

/// One point of an [AppChecklist]: its text and whether it is met.
class AppChecklistItem {
  /// Creates an item reading [label].
  const AppChecklistItem({required this.label, required this.met});

  /// What the point asks for, such as "A number (0–9)".
  final String label;

  /// Whether the point is met.
  final bool met;
}

/// The points a value must meet, each ticked as it is met: the password
/// rules under Create account's password field (spec 003, A.14).
///
/// A met point is a Success check and Success text; an open one is a Slate
/// circle and Slate text. The points flow side by side and wrap, so the
/// list stays short above the keyboard.
///
/// A screen reader reads each point with its state ("A number (0–9),
/// done"), and announces a point when its state changes, not on every
/// keystroke.
///
/// No Claude Design frame: drawn from the design tokens, with Maro's
/// approval, and reviewed by him (CLAUDE.md §8).
class AppChecklist extends StatelessWidget {
  /// Creates a checklist of [items], in order.
  const AppChecklist({required this.items, super.key});

  /// The points, in reading order.
  final List<AppChecklistItem> items;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s12,
      runSpacing: AppSpacing.s4,
      children: [for (final item in items) _Point(item: item)],
    );
  }
}

class _Point extends StatelessWidget {
  const _Point({required this.item});

  final AppChecklistItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = item.met
        ? AppColors.success
        : context.appColors.textSecondary;
    return Semantics(
      container: true,
      liveRegion: true,
      label:
          '${item.label}, '
          '${item.met ? l10n.checklistItemMet : l10n.checklistItemNotMet}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.s4,
        children: [
          Icon(
            item.met ? AppIcons.circleCheck : AppIcons.circle,
            size: AppIconSizes.inlineSmall,
            color: color,
          ),
          Flexible(
            child: Text(
              item.label,
              style: context.appText.caption.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
