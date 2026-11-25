import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_list_row.dart';
import 'package:apply_uni_app/core/widgets/app_sheet_handle.dart';
import 'package:flutter/material.dart';

/// One choice of an [AppPickerSheet].
@immutable
class AppPickerItem<T> {
  /// A row showing [label] (and [subLabel] under it) that picks [value].
  ///
  /// An [icon] adds a leading tile and a chevron, as the upload sheets draw
  /// their choices; an item that is not [enabled] can't be picked.
  const AppPickerItem({
    required this.label,
    required this.value,
    this.subLabel,
    this.icon,
    this.enabled = true,
  });

  /// The row's text, such as "English" or a level's name.
  final String label;

  /// What tapping the row returns.
  final T value;

  /// A second line, or null for none. On a disabled item it says why, such
  /// as "Uploading…"; the caller passes it already localized.
  final String? subLabel;

  /// A glyph on a Blush tile before the label, usually an `AppIcons`
  /// constant, or null for none (every row of spec 005's sheets).
  ///
  /// A row with an icon opens the next step (spec 007, D.2 and D.3), so it
  /// also ends in a chevron, unless it is the sheet's selected row, which
  /// ends in the check.
  final IconData? icon;

  /// Whether the row can be picked. A disabled row is drawn dimmed to
  /// [AppStateTokens.disabledOpacity], takes no taps and is announced as
  /// disabled, with its [subLabel] giving the reason.
  final bool enabled;
}

/// Opens an [AppPickerSheet] and returns the value of the tapped row, or
/// null when the sheet is dismissed (a tap on the dimmed page, a drag down
/// or back): nothing changes then.
///
/// [T] must not be nullable: null is the dismissal, so a row whose value
/// were null ("All levels", say) would look like nothing was picked. Give
/// such a choice a value of its own.
///
/// [closeLabel] announces the dimmed page, so a screen reader can dismiss
/// the sheet from it. Every text is shown as passed; callers take it from
/// `context.l10n`.
Future<T?> showAppPickerSheet<T extends Object>(
  BuildContext context, {
  required String title,
  required List<AppPickerItem<T>> items,
  required T? selected,
  required String closeLabel,
  String? message,
}) => showModalBottomSheet<T>(
  context: context,
  // Over the whole screen, tab bar included, as G.8 draws it.
  useRootNavigator: true,
  // Scroll-controlled, so long lists and a large text scale scroll inside
  // the sheet instead of being cut at half the screen.
  isScrollControlled: true,
  useSafeArea: true,
  // A tall sheet (many rows, Arabic at text scale 1.3) still leaves a full
  // tap target of the dimmed page above it, which [closeLabel] announces
  // (spec 005, T068).
  constraints: BoxConstraints(
    maxHeight:
        MediaQuery.sizeOf(context).height -
        MediaQuery.paddingOf(context).top -
        AppSizes.minTapTarget,
  ),
  backgroundColor: AppColors.white,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
  ),
  clipBehavior: Clip.antiAlias,
  barrierLabel: closeLabel,
  builder: (_) => AppPickerSheet<T>(
    title: title,
    message: message,
    items: items,
    selected: selected,
  ),
);

/// A one-choice sheet (spec 005: G.8's language sheet, and U.7's level
/// sheet drawn after it): a grabber, the [title], an optional [message],
/// then one row per item with a navy check on the [selected] one.
///
/// Tapping a row pops the sheet with its value at once; there is no Save.
/// Values are never null ([T] extends [Object]), so a pop with null always
/// means the sheet was dismissed.
/// It is A.12's sheet (`AppConfirmSheet`'s grabber, radii and colours) with
/// `AppListRow`s. The title is a header and the first thing a screen
/// reader reaches; the selected row is announced as selected. Open it with
/// [showAppPickerSheet].
class AppPickerSheet<T extends Object> extends StatelessWidget {
  /// Creates the sheet's content.
  const AppPickerSheet({
    required this.title,
    required this.items,
    required this.selected,
    this.message,
    super.key,
  });

  /// The sheet's title, such as "Language".
  final String title;

  /// A line under the title, or null for none.
  final String? message;

  /// The choices, in display order.
  final List<AppPickerItem<T>> items;

  /// The value of the current choice, or null for none.
  final T? selected;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final message = this.message;
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: AppSpacing.s20),
      child: SingleChildScrollView(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.screenMargin,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const AppSheetHandle(),
            Padding(
              padding: EdgeInsetsDirectional.only(
                top: AppSpacing.s20,
                bottom: AppSpacing.s8,
                start: AppSpacing.s4,
                end: AppSpacing.s4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Its own node, so the header role marks the title alone.
                  Semantics(
                    container: true,
                    header: true,
                    child: Text(
                      title,
                      style: text.title.copyWith(color: colors.textPrimary),
                    ),
                  ),
                  if (message != null) ...[
                    SizedBox(height: AppSpacing.s6),
                    Text(
                      message,
                      style: text.bodyNote.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            for (final (index, item) in items.indexed)
              _row(context, item, divider: index > 0),
          ],
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context,
    AppPickerItem<T> item, {
    required bool divider,
  }) {
    final icon = item.icon;
    final row = AppListRow(
      title: item.label,
      subtitle: item.subLabel,
      leading: icon == null ? AppRowLeading.none : AppRowLeading.tile(icon),
      trailing: item.value == selected
          ? AppRowTrailing.check
          : (icon == null ? AppRowTrailing.none : AppRowTrailing.chevron),
      divider: divider,
      onTap: item.enabled ? () => Navigator.of(context).pop(item.value) : null,
    );
    if (item.enabled) return row;
    // A plain AppListRow is neither dimmed nor announced as disabled, so
    // the dimming and the state are added here. The row reads as one node
    // named by its texts, as an enabled row does.
    return Semantics(
      container: true,
      enabled: false,
      label: [item.label, ?item.subLabel].join('\n'),
      excludeSemantics: true,
      child: Opacity(opacity: AppStateTokens.disabledOpacity, child: row),
    );
  }
}
