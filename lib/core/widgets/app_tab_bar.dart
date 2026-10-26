import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/src/content_text.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// One destination of an [AppTabBar]: an icon above a short label.
@immutable
class AppTabItem {
  /// Creates a tab item.
  const AppTabItem({required this.icon, required this.label});

  /// The tab's glyph, usually an `AppIcons` constant.
  final IconData icon;

  /// The localized label, shown under the icon and read by screen readers.
  final String label;

  @override
  bool operator ==(Object other) =>
      other is AppTabItem && other.icon == icon && other.label == label;

  @override
  int get hashCode => Object.hash(icon, label);
}

/// The app's bottom tab bar (S:TabBar, FR-029).
///
/// A white bar with a top Line hairline. Each item is
/// [AppSizes.tabItemWidth] wide, an [AppIconSizes.tab] icon above an 11-pt
/// label: Raspberry Deep with `tabActive` for the current tab, Slate with
/// `tab` for the rest. Items are spread like the export's `space-around`,
/// and the row follows the text direction, so in Arabic the first item is
/// the rightmost (US3 #8).
///
/// The bar owns the bottom safe area: it pads the inset inside its white,
/// so the white runs under the home indicator (84 on the design frame).
/// Host it as `Scaffold.bottomNavigationBar` so the body above doesn't add
/// the inset again.
///
/// It is built on `InteractiveSurface` rather than Material's
/// `BottomNavigationBar`, which sizes items to share the width and draws an
/// ink ripple; the design wants fixed-width items and the derived pressed
/// overlay (R13). Tapping the current tab still calls [onTap], so the
/// shell can return that tab to its root.
class AppTabBar extends StatelessWidget {
  /// Creates a tab bar showing [items], with [currentIndex] selected.
  const AppTabBar({
    required this.currentIndex,
    required this.onTap,
    required this.items,
    super.key,
  });

  /// The index in [items] of the selected tab.
  final int currentIndex;

  /// Called with the index of the tapped tab, including the current one.
  final ValueChanged<int> onTap;

  /// The tabs, in start-to-end order.
  final List<AppTabItem> items;

  @override
  Widget build(BuildContext context) {
    assert(items.isNotEmpty, 'AppTabBar needs at least one item');
    assert(
      currentIndex >= 0 && currentIndex < items.length,
      'currentIndex $currentIndex is outside 0..${items.length - 1}',
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border(
          top: BorderSide(color: AppColors.line, width: AppStrokes.hairline),
        ),
      ),
      child: Padding(
        // The border paints over the box's top edge; this keeps the items
        // below it, like the export's border-box. The bottom inset sits
        // inside the white so it runs under the home indicator.
        padding: EdgeInsetsDirectional.only(
          top: AppStrokes.hairline,
          bottom: MediaQuery.paddingOf(context).bottom,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < items.length; i++)
              // Loose flex: each item keeps its design width while it fits,
              // and shrinks instead of overflowing when it doesn't (more
              // items than the export's four).
              Flexible(
                child: _TabItem(
                  item: items[i],
                  selected: i == currentIndex,
                  onTap: () => onTap(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One tab: the icon above the one-line label, inside the tappable surface.
class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final AppTabItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final color = selected ? AppColors.raspberryDeep : AppColors.slate;
    final style = (selected ? text.tabActive : text.tab).copyWith(
      color: color,
    );
    return SizedBox(
      width: AppSizes.tabItemWidth,
      child: InteractiveSurface(
        // The design shows no pressed state; the overlay is the derived
        // light one, rounded like the other tiles' bubbles.
        shape: RoundedRectangleBorder(borderRadius: AppRadii.bubbleBorder),
        onTap: onTap,
        selected: selected,
        // The item starts at the bar's hairline, so a ring outside it would
        // paint over the page above the bar.
        insetFocusRing: true,
        child: ConstrainedBox(
          // The bar's content height lives in the item, so the whole height
          // above the inset takes taps, and the 48 hit floor never adds to
          // it. The export's 50 includes the top hairline (border-box).
          constraints: BoxConstraints(
            minHeight: AppSizes.tabBarContent - AppStrokes.hairline,
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(top: AppSpacing.s8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // No semantic label: the label below is what is announced.
                Icon(item.icon, size: AppIconSizes.tab, color: color),
                ContentText(
                  item.label,
                  style: style,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
