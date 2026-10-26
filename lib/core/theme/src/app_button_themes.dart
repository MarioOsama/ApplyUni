part of '../app_theme.dart';

// Button themes (R5). They style bare Material buttons so an unwrapped
// button is already on-brand (FR-015); AppButton and AppIconButton draw the
// exact design variants, including the primary gradient, which a
// ButtonStyle cannot paint.

/// ElevatedButton: the design's navy Button (FR-016): navy fill, white
/// Button label, 56 tall, pill, flat.
ElevatedButtonThemeData _elevatedButtonTheme(AppTextStyles text) =>
    ElevatedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: _fadeWhenDisabled(AppColors.navy),
        // White on a faded navy is still white: the control fades, not the
        // label (R13).
        foregroundColor: const WidgetStatePropertyAll(AppColors.white),
        iconColor: const WidgetStatePropertyAll(AppColors.white),
        overlayColor: _interactionOverlay(
          AppStateTokens.pressedOverlayOnFilled,
        ),
        // The design is flat (FR-007).
        elevation: const WidgetStatePropertyAll(0),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        textStyle: WidgetStatePropertyAll(text.button),
        iconSize: WidgetStatePropertyAll(AppIconSizes.inline),
        // A minimum, not a fixed height, so a 1.3 text scale grows the
        // button instead of clipping it (R4).
        minimumSize: WidgetStatePropertyAll(
          Size(AppSizes.minTapTarget, AppSizes.buttonHeight),
        ),
        padding: WidgetStatePropertyAll(
          EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s24),
        ),
        shape: const WidgetStatePropertyAll(AppRadii.pillShape),
      ),
    );

/// OutlinedButton: the design's outline Button (FR-016): a 1.5 navy border,
/// navy label, 52 tall, pill.
OutlinedButtonThemeData _outlinedButtonTheme(AppTextStyles text) =>
    OutlinedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: const WidgetStatePropertyAll(Colors.transparent),
        foregroundColor: _fadeWhenDisabled(AppColors.navy),
        iconColor: _fadeWhenDisabled(AppColors.navy),
        overlayColor: _interactionOverlay(AppStateTokens.pressedOverlayOnLight),
        side: WidgetStateProperty.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.disabled)
                ? _disabled(AppColors.navy)
                : AppColors.navy,
            width: AppStrokes.outline,
          ),
        ),
        textStyle: WidgetStatePropertyAll(text.buttonSecondary),
        iconSize: WidgetStatePropertyAll(AppIconSizes.inline),
        minimumSize: WidgetStatePropertyAll(
          Size(AppSizes.minTapTarget, AppSizes.buttonSecondaryHeight),
        ),
        padding: WidgetStatePropertyAll(
          EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s22),
        ),
        shape: const WidgetStatePropertyAll(AppRadii.pillShape),
      ),
    );

/// TextButton: a Raspberry Deep link-style label (T018; Raspberry Deep is
/// the link colour, data-model §1) with a 48 minimum hit area.
TextButtonThemeData _textButtonTheme(AppTextStyles text) => TextButtonThemeData(
  style: ButtonStyle(
    foregroundColor: _fadeWhenDisabled(AppColors.raspberryDeep),
    iconColor: _fadeWhenDisabled(AppColors.raspberryDeep),
    overlayColor: _interactionOverlay(AppStateTokens.pressedOverlayOnLight),
    textStyle: WidgetStatePropertyAll(text.buttonText),
    iconSize: WidgetStatePropertyAll(AppIconSizes.inline),
    minimumSize: const WidgetStatePropertyAll(
      Size.square(AppSizes.minTapTarget),
    ),
    padding: WidgetStatePropertyAll(
      EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.s12),
    ),
    shape: const WidgetStatePropertyAll(AppRadii.pillShape),
  ),
);

/// IconButton: a navy nav-size icon with a 48 hit area (FR-012).
///
/// Deliberately not the design's 56 outlined circle: AppBar's back and
/// action buttons are IconButtons too, and they are plain icons in the
/// design. AppIconButton draws the outlined and floating variants.
IconButtonThemeData _iconButtonTheme() => IconButtonThemeData(
  style: ButtonStyle(
    foregroundColor: _fadeWhenDisabled(AppColors.navy),
    overlayColor: _interactionOverlay(AppStateTokens.pressedOverlayOnLight),
    iconSize: WidgetStatePropertyAll(AppIconSizes.nav),
    minimumSize: const WidgetStatePropertyAll(
      Size.square(AppSizes.minTapTarget),
    ),
  ),
);
