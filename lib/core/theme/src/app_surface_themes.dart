part of '../app_theme.dart';

// Bars, cards and overlays (R5). The design is flat, so every surface has
// elevation 0 and no tint or shadow (FR-007); borders do a shadow's job.
// The snack bar, dialog and bottom sheet are not in the design: their
// values are derived from the tokens (R5, FR-051).

/// AppBar: white with Ink text and navy icons (FR-012, FR-015), flat even
/// when content scrolls under it.
AppBarThemeData _appBarTheme(AppTextStyles text) {
  final icons = IconThemeData(color: AppColors.navy, size: AppIconSizes.nav);
  return AppBarThemeData(
    backgroundColor: AppColors.white,
    foregroundColor: AppColors.ink,
    elevation: 0,
    scrolledUnderElevation: 0,
    shadowColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    iconTheme: icons,
    actionsIconTheme: icons,
    titleTextStyle: text.navTitle.copyWith(color: AppColors.ink),
  );
}

/// Card: white, a 1 Line border and r16 (`radius.card`).
CardThemeData _cardTheme() => CardThemeData(
  color: AppColors.white,
  elevation: 0,
  shadowColor: Colors.transparent,
  surfaceTintColor: Colors.transparent,
  shape: RoundedRectangleBorder(
    borderRadius: AppRadii.cardBorder,
    side: BorderSide(color: AppColors.line, width: AppStrokes.hairline),
  ),
);

/// BottomNavigationBar, per S:TabBar (R5): fixed, white, Raspberry Deep
/// active and Slate inactive, with the tab label styles. The top Line
/// border is drawn by AppTabBar, not by elevation.
BottomNavigationBarThemeData _bottomNavigationBarTheme(AppTextStyles text) =>
    BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed,
      backgroundColor: AppColors.white,
      elevation: 0,
      selectedItemColor: AppColors.raspberryDeep,
      unselectedItemColor: AppColors.slate,
      selectedIconTheme: IconThemeData(size: AppIconSizes.tab),
      unselectedIconTheme: IconThemeData(size: AppIconSizes.tab),
      selectedLabelStyle: text.tabActive,
      unselectedLabelStyle: text.tab,
      showSelectedLabels: true,
      showUnselectedLabels: true,
    );

/// Divider: a 1 Line rule.
DividerThemeData _dividerTheme() =>
    DividerThemeData(color: AppColors.line, thickness: AppStrokes.hairline);

/// SnackBar (derived): navy with the white Label style, r12, floating so
/// the radius shows. The action is white too: Material's default action
/// colour (inversePrimary) is not a brand token.
SnackBarThemeData _snackBarTheme(AppTextStyles text) => SnackBarThemeData(
  backgroundColor: AppColors.navy,
  contentTextStyle: text.label.copyWith(color: AppColors.white),
  actionTextColor: AppColors.white,
  closeIconColor: AppColors.white,
  shape: RoundedRectangleBorder(borderRadius: AppRadii.bubbleBorder),
  behavior: SnackBarBehavior.floating,
  elevation: 0,
);

/// Dialog (derived): white, r18, a Title S title and Body content.
DialogThemeData _dialogTheme(AppTextStyles text) => DialogThemeData(
  backgroundColor: AppColors.white,
  elevation: 0,
  shadowColor: Colors.transparent,
  surfaceTintColor: Colors.transparent,
  shape: RoundedRectangleBorder(borderRadius: AppRadii.cardLargeBorder),
  titleTextStyle: text.titleS,
  contentTextStyle: text.body,
  iconColor: AppColors.navy,
);

/// BottomSheet (derived): white with the r24 sheet radius
/// (`radius.sheet`) on the top corners.
BottomSheetThemeData _bottomSheetTheme() => BottomSheetThemeData(
  backgroundColor: AppColors.white,
  modalBackgroundColor: AppColors.white,
  modalBarrierColor: AppColors.scrim,
  elevation: 0,
  modalElevation: 0,
  shadowColor: Colors.transparent,
  surfaceTintColor: Colors.transparent,
  shape: RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
  ),
);
