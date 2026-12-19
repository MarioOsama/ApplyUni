part of '../app_theme.dart';

// Selection controls, progress and scrollbars (R5). Only the checkbox has a
// design (C:ListRow); the rest are derived from the tokens (FR-051) and
// shown as "derived" in the gallery.

/// Checkbox, per C:ListRow: a 2 Control border and r8 when unchecked, a
/// navy fill with a white check when checked.
CheckboxThemeData _checkboxTheme() => CheckboxThemeData(
  fillColor: WidgetStateProperty.resolveWith((states) {
    if (!states.contains(WidgetState.selected)) return Colors.transparent;
    return states.contains(WidgetState.disabled)
        ? _disabled(AppColors.navy)
        : AppColors.navy;
  }),
  checkColor: const WidgetStatePropertyAll(AppColors.white),
  // Resolved per state: a plain BorderSide would also outline the navy
  // fill with the Control colour.
  side: WidgetStateBorderSide.resolveWith(
    (states) => states.contains(WidgetState.selected)
        ? BorderSide.none
        : BorderSide(
            color: states.contains(WidgetState.disabled)
                ? _disabled(AppColors.control)
                : AppColors.control,
            width: AppStrokes.checkbox,
          ),
  ),
  shape: RoundedRectangleBorder(borderRadius: AppRadii.tagBorder),
  overlayColor: _interactionOverlay(AppStateTokens.pressedOverlayOnLight),
);

/// Radio (derived): navy when selected, Control when not.
RadioThemeData _radioTheme() => RadioThemeData(
  fillColor: _bySelection(
    selected: AppColors.navy,
    unselected: AppColors.control,
  ),
  overlayColor: _interactionOverlay(AppStateTokens.pressedOverlayOnLight),
);

/// Switch (derived): a navy track with a white thumb when on; a white
/// track with a Control outline and thumb when off.
SwitchThemeData _switchTheme() => SwitchThemeData(
  thumbColor: _bySelection(
    selected: AppColors.white,
    unselected: AppColors.control,
  ),
  trackColor: _bySelection(
    selected: AppColors.navy,
    unselected: AppColors.white,
  ),
  trackOutlineColor: _bySelection(
    selected: AppColors.navy,
    unselected: AppColors.control,
  ),
  overlayColor: _interactionOverlay(AppStateTokens.pressedOverlayOnLight),
);

/// Progress indicators (derived): navy on a Line track.
ProgressIndicatorThemeData _progressIndicatorTheme() =>
    const ProgressIndicatorThemeData(
      color: AppColors.navy,
      linearTrackColor: AppColors.line,
      circularTrackColor: AppColors.line,
    );

/// Scrollbar (derived; FR-015 "scroll areas"): a Control pill thumb with no
/// track.
ScrollbarThemeData _scrollbarTheme() => const ScrollbarThemeData(
  thumbColor: WidgetStatePropertyAll(AppColors.control),
  radius: AppRadii.pill,
  trackVisibility: WidgetStatePropertyAll(false),
  trackColor: WidgetStatePropertyAll(Colors.transparent),
  trackBorderColor: WidgetStatePropertyAll(Colors.transparent),
);
