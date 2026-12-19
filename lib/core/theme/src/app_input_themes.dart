part of '../app_theme.dart';

// Text entry and chips (R5). AppTextField and AppChip draw the full design
// components; these themes make bare Material ones match them.

/// TextField, per C:TextField (FR-019): white, r14, a 1 Line Strong
/// border, 1.5 navy when focused, and a 2 Raspberry border on Blush for
/// errors.
InputDecorationThemeData _inputDecorationTheme(AppTextStyles text) {
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
    borderRadius: AppRadii.fieldBorder,
    borderSide: BorderSide(color: color, width: width),
  );

  final resting = border(AppColors.lineStrong, AppStrokes.hairline);
  final error = border(AppColors.raspberry, AppStrokes.error);

  return InputDecorationThemeData(
    filled: true,
    fillColor: WidgetStateColor.resolveWith(
      (states) => states.contains(WidgetState.error)
          ? AppColors.blush
          : AppColors.white,
    ),
    // The design's 52 is a minimum, so a 1.3 text scale grows the field
    // (R4). The vertical padding is derived: with Cairo's natural line
    // height it lands the 16 pt value inside the 52; outlined fields centre
    // their text vertically.
    constraints: BoxConstraints(minHeight: AppSizes.fieldHeight),
    contentPadding: EdgeInsetsDirectional.symmetric(
      horizontal: AppSpacing.s16,
      vertical: AppSpacing.s10,
    ),
    hintStyle: text.input.copyWith(color: AppColors.slate),
    // Helper text is derived (R13): Caption in Slate Dark, because it sits
    // below the field on the Ghost form background (R6).
    helperStyle: text.caption.copyWith(color: AppColors.slateDark),
    errorStyle: text.message.copyWith(color: AppColors.raspberryDeep),
    border: resting,
    enabledBorder: resting,
    disabledBorder: border(
      _disabled(AppColors.lineStrong),
      AppStrokes.hairline,
    ),
    focusedBorder: border(AppColors.navy, AppStrokes.focus),
    errorBorder: error,
    focusedErrorBorder: error,
  );
}

/// The caret and selection colours (FR-019: a Raspberry caret). The 0.24
/// selection tint is derived so selected text stays readable.
TextSelectionThemeData _textSelectionTheme() => TextSelectionThemeData(
  cursorColor: AppColors.raspberry,
  selectionColor: AppColors.raspberry.withValues(alpha: 0.24),
  selectionHandleColor: AppColors.raspberry,
);

/// Chip, per C:Chip md (FR-017): white with a 1 Line Strong border and a
/// navy label, or navy with a white bold label when selected; pill, no
/// checkmark.
///
/// A theme can't fix the chip's 40 height; the vertical padding brings
/// Cairo's natural 15 pt line to about 40, and AppChip enforces the exact
/// md / sm heights.
ChipThemeData _chipTheme(AppTextStyles text) => ChipThemeData(
  color: _bySelection(selected: AppColors.navy, unselected: AppColors.white),
  side: WidgetStateBorderSide.resolveWith(
    (states) => states.contains(WidgetState.selected)
        ? BorderSide.none
        : BorderSide(
            color: states.contains(WidgetState.disabled)
                ? _disabled(AppColors.lineStrong)
                : AppColors.lineStrong,
            width: AppStrokes.hairline,
          ),
  ),
  shape: AppRadii.pillShape,
  // RawChip resolves only the label's colour by state, not the whole
  // style, so the colour carries the selection. ChoiceChip swaps in
  // secondaryLabelStyle when selected, which gives it the bold weight too.
  labelStyle: text.chipMd.copyWith(
    color: _bySelection(selected: AppColors.white, unselected: AppColors.navy),
  ),
  secondaryLabelStyle: text.chipMdSelected.copyWith(color: AppColors.white),
  padding: EdgeInsetsDirectional.symmetric(
    horizontal: AppSpacing.s18,
    vertical: AppSpacing.s6,
  ),
  labelPadding: EdgeInsets.zero,
  showCheckmark: false,
  checkmarkColor: AppColors.white,
  iconTheme: IconThemeData(color: AppColors.navy, size: AppIconSizes.inline),
  elevation: 0,
  pressElevation: 0,
  shadowColor: Colors.transparent,
  selectedShadowColor: Colors.transparent,
  surfaceTintColor: Colors.transparent,
);
