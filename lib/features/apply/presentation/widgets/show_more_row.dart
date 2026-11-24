import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// "Show {n} more" at the end of Pick universities' first rows (AP.3; spec
/// 006 US1 #2): a Raspberry action row with a down chevron.
abstract final class ShowMoreRow {
  /// The row adding [count] rows; [onTap] shows them.
  static AppListRow of(
    BuildContext context, {
    required int count,
    required VoidCallback onTap,
    Key? key,
  }) => AppListRow(
    key: key,
    // The plural interpolates the int itself: Western digits in both
    // languages (tasks rule 6).
    title: context.l10n.applyShowMore(count),
    leading: const AppRowLeading.icon(AppIcons.chevronDown),
    trailing: AppRowTrailing.none,
    accent: true,
    onTap: onTap,
  );
}
