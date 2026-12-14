import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_sheet_handle.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';

/// One choice of an [AppOptionCardSheet].
@immutable
class AppOptionCardItem<T> {
  /// A card showing [label] (and [subLabel] under it) that picks [value].
  const AppOptionCardItem({
    required this.label,
    required this.value,
    this.subLabel,
  });

  /// The card's text, such as a language in its own name.
  final String label;

  /// A second line in Caption, or null for none.
  final String? subLabel;

  /// What tapping the card returns.
  final T value;
}

/// Opens an [AppOptionCardSheet] and returns the value of the tapped card,
/// or null when the sheet is dismissed (a tap on the dimmed page, a drag
/// down or back): nothing changes then.
///
/// [T] must not be nullable: null is the dismissal. [closeLabel] announces
/// the dimmed page, so a screen reader can dismiss the sheet from it. Every
/// text is shown as passed; callers take it from `context.l10n`.
Future<T?> showAppOptionCardSheet<T extends Object>(
  BuildContext context, {
  required String title,
  required List<AppOptionCardItem<T>> items,
  required T? selected,
  required String closeLabel,
  String? note,
}) => showModalBottomSheet<T>(
  context: context,
  // Over the whole screen, tab bar included, as ST.3 draws it.
  useRootNavigator: true,
  // Scrolls inside the sheet at a large text scale instead of being cut.
  isScrollControlled: true,
  useSafeArea: true,
  // Leaves a full tap target of the dimmed page above a tall sheet, which
  // [closeLabel] announces (as `showAppPickerSheet` does).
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
  builder: (_) => AppOptionCardSheet<T>(
    title: title,
    note: note,
    items: items,
    selected: selected,
  ),
);

/// A one-choice sheet drawn as option cards (spec 009, ST.3's language
/// sheet): a grabber, the [title], one bordered card per item with a radio
/// mark at its end, then an optional [note].
///
/// The [selected] card has a navy outline and a Raspberry check; the others
/// a hairline and an empty ring. Tapping a card pops the sheet with its
/// value at once, the selected one included, so the caller decides whether
/// that changes anything. There is no Save. Open it with
/// [showAppOptionCardSheet].
class AppOptionCardSheet<T extends Object> extends StatelessWidget {
  /// Creates the sheet's content.
  const AppOptionCardSheet({
    required this.title,
    required this.items,
    required this.selected,
    this.note,
    super.key,
  });

  /// The sheet's title, such as "Language".
  final String title;

  /// The text under the cards, or null for none.
  final String? note;

  /// The choices, in display order.
  final List<AppOptionCardItem<T>> items;

  /// The value of the current choice, or null for none.
  final T? selected;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final note = this.note;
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
                top: AppSpacing.s18,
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
                      style: text.titleS.copyWith(color: colors.textPrimary),
                    ),
                  ),
                  for (final item in items) ...[
                    SizedBox(height: AppSpacing.s12),
                    _OptionCard<T>(
                      item: item,
                      selected: item.value == selected,
                    ),
                  ],
                  if (note != null) ...[
                    SizedBox(height: AppSpacing.s12),
                    Text(
                      note,
                      style: text.bodySmall.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OptionCard<T extends Object> extends StatelessWidget {
  const _OptionCard({required this.item, required this.selected});

  final AppOptionCardItem<T> item;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final subLabel = item.subLabel;
    return InteractiveSurface(
      shape: RoundedRectangleBorder(borderRadius: AppRadii.fieldBorder),
      onTap: () => Navigator.of(context).pop(item.value),
      // A radio in a group, not a button that opens something.
      button: false,
      selected: selected,
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        child: Container(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.s16,
            vertical: AppSpacing.s14,
          ),
          decoration: BoxDecoration(
            borderRadius: AppRadii.fieldBorder,
            border: Border.all(
              color: selected ? AppColors.navy : AppColors.lineStrong,
              width: selected ? AppStrokes.highlightRing : AppStrokes.hairline,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.label,
                      style: text.bodyStrong.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    if (subLabel != null)
                      Text(
                        subLabel,
                        style: text.caption.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.s12),
              _RadioMark(selected: selected),
            ],
          ),
        ),
      ),
    );
  }
}

// Raspberry with a white check when selected; an empty Control ring when not.
class _RadioMark extends StatelessWidget {
  const _RadioMark({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: AppSizes.trailingCheck,
        height: AppSizes.trailingCheck,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: selected ? AppColors.raspberry : null,
          border: selected
              ? null
              : Border.all(
                  color: AppColors.control,
                  width: AppStrokes.checkbox,
                ),
        ),
        child: selected
            ? Icon(
                AppIcons.check,
                size: AppIconSizes.inlineTiny,
                color: AppColors.white,
              )
            : null,
      ),
    );
  }
}
