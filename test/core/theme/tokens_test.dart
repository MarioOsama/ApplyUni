import 'dart:math' as math;

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_skeleton_fractions.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

// The expected values below are the spec's, not the code's: they were
// generated from specs/002-design-system-app-shell/data-model.md (§1, §3,
// §4, §5, §6) by a script, so a token that drifts from the design fails
// here. The getter maps further down only say which code token each spec
// name is.

// data-model §1 (24 tokens).
const Map<String, int> _specColors = {
  'raspberry': 0xFFDF416A,
  'raspberryLight': 0xFFFF6B96,
  'raspberryDeep': 0xFFB82F53,
  'navy': 0xFF182841,
  'ink': 0xFF110C2D,
  'slate': 0xFF737477,
  'slateDark': 0xFF4A4B4E,
  'white': 0xFFFFFFFF,
  'ghost': 0xFFF9F8FF,
  'blush': 0xFFFFF5F8,
  'blushLine': 0xFFF6D3DD,
  'line': 0xFFECEAF5,
  'lineStrong': 0xFFE2E0EC,
  'control': 0xFFC9C6DA,
  'controlSoft': 0xFFD9D6E6,
  'skeletonSoft': 0xFFF1F0F6,
  'success': 0xFF0B874B,
  'successTint': 0xFFE7F3EC,
  'apricotTint': 0xFFFEF4EE,
  'plumage1': 0xFFDF416A,
  'plumage2': 0xFFF5995D,
  'plumage3': 0xFFF9D24F,
  'plumage4': 0xFF0B874B,
  'plumage5': 0xFF314F8B,
};

// data-model §3 (17 tokens).
const Map<String, double> _specSpacing = {
  's2': 2,
  's4': 4,
  's6': 6,
  's8': 8,
  's10': 10,
  's12': 12,
  's14': 14,
  's16': 16,
  's18': 18,
  's20': 20,
  's22': 22,
  's24': 24,
  'screenMargin': 20,
  'cardPadding': 16,
  'rowPaddingX': 14,
  'rowPaddingY': 12,
  'sectionGap': 24,
};

// data-model §4 (9 scaled radii; the pill is checked on its own).
const Map<String, double> _specRadii = {
  'badgeSmall': 6,
  'badge': 7,
  'tag': 8,
  'logo': 10,
  'bubble': 12,
  'field': 14,
  'card': 16,
  'cardLarge': 18,
  'sheet': 24,
};

// T radius.pill: data-model §4 gives the pill as "stadium", and tokens.json
// spells it 999.
const double _specPill = 999;

// data-model §5 sizes (37 tokens), plus the ones later specs add.
const Map<String, double> _specSizes = {
  'minTapTarget': 48,
  'buttonHeight': 56,
  'buttonSecondaryHeight': 52,
  'iconButton': 56,
  'floatingButton': 44,
  'fieldHeight': 52,
  'prefixBoxWidth': 96,
  'chipMd': 40,
  'chipSm': 36,
  'tagHeight': 28,
  'badgeHeight': 26,
  'badgeSmallHeight': 24,
  'badgeClosedHeight': 28,
  'logoRow': 40,
  'logoCompact': 36,
  'logoFull': 44,
  'iconBubble': 44,
  'fieldTileBubble': 40,
  'emptyBubble': 88,
  'successBubble': 72,
  'checkbox': 26,
  'trailingCheck': 24,
  'timelineDot': 28,
  'timelineConnector': 3,
  'timelineHalo': 5,
  'timelineConnectorMin': 20,
  'skeletonBarTitle': 14,
  'skeletonBar': 13,
  'skeletonBarSmall': 11,
  'skeletonTrailingWidth': 48,
  'skeletonTrailingHeight': 16,
  'progressSegment': 6,
  // 003's step header (A.2, A.3).
  'stepProgress': 4,
  'sheetHandleWidth': 36,
  'sheetHandleHeight': 5,
  'unreadDot': 9,
  'bellBadge': 18,
  'tabBarContent': 50,
  'tabItemWidth': 84,
  'navTopRoot': 8,
  'navTopSub': 4,
  'hero': 260,
  'heroSheetEdge': 24,
  'cardCompactWidth': 250,
  'photoCompact': 110,
  'photoFull': 128,
  'navLogoWidth': 140,
  'navLogoHeight': 49,
  // Spec 003, Welcome and How it works (A.1, A.2).
  'welcomeLogoWidth': 132,
  'welcomeLogoHeight': 132 * 49 / 140,
  'welcomeMarkCircle': 168,
  'welcomeMark': 112,
  'welcomeChip': 32,
  'stepDot': 6,
  'stepDotCurrent': 20,
  'stepNumber': 32,
  'otpBoxWidth': 48,
  'otpBoxHeight': 60,
  'otpCaretHeight': 26,
};

// data-model §5 icon sizes (9 tokens).
const Map<String, double> _specIconSizes = {
  'tab': 24,
  'nav': 24,
  'rowLarge': 22,
  'row': 20,
  'bubble': 20,
  'inline': 18,
  'inlineSmall': 16,
  'inlineTiny': 15,
  'empty': 36,
};

// data-model §5 strokes (6 tokens), plus spec 004's caret.
const Map<String, double> _specStrokes = {
  'hairline': 1,
  'outline': 1.5,
  'focus': 1.5,
  'error': 2,
  'checkbox': 2,
  'dotRing': 2,
  'caret': 2,
};

// data-model §6 (45 icons), in table order, plus the ones later specs add:
// (codepoint, matchTextDirection).
const Map<String, (int, bool)> _specIcons = {
  'compass': (0xe09f, false),
  'heart': (0xe0f5, false),
  'file-text': (0xe0d0, false),
  'circle-user': (0xe465, false),
  'bell': (0xe05d, false),
  'search': (0xe154, false),
  'chevron-left': (0xe072, true),
  'chevron-right': (0xe073, true),
  'chevron-down': (0xe071, false),
  'x': (0xe1b1, false),
  'check': (0xe070, false),
  'plus': (0xe140, false),
  'share': (0xe158, false),
  'landmark': (0xe239, false),
  'building-2': (0xe28f, false),
  'palette': (0xe1dc, false),
  'briefcase': (0xe066, false),
  'cog': (0xe30a, false),
  'cpu': (0xe0ad, false),
  'stethoscope': (0xe2f0, false),
  'graduation-cap': (0xe233, false),
  'scale': (0xe211, false),
  'flask-conical': (0xe0da, false),
  'plane': (0xe1dd, false),
  'megaphone': (0xe234, false),
  'brain': (0xe3c9, false),
  'trophy': (0xe376, false),
  'chart-line': (0xe2a4, false),
  'book-open': (0xe063, false),
  'circle-x': (0xe088, false),
  'log-in': (0xe110, false),
  'clock': (0xe08b, false),
  'calendar': (0xe067, false),
  'badge-check': (0xe240, false),
  'message-circle': (0xe119, false),
  'mail': (0xe112, false),
  'upload': (0xe19d, false),
  'file-check': (0xe0c5, false),
  'file-image': (0xe31c, false),
  'folder': (0xe0dc, false),
  'send': (0xe155, false),
  'list-checks': (0xe1cf, false),
  'circle': (0xe07a, false),
  'circle-check': (0xe225, false),
  'receipt': (0xe3d6, false),
  'phone-missed': (0xe13a, false),
  'ban': (0xe055, false),
  'circle-alert': (0xe07b, false),
  'info': (0xe0fe, false),
  'wifi-off': (0xe1ae, false),
  'cloud-off': (0xe091, false),
  'refresh-cw': (0xe148, false),
  'search-x': (0xe4b1, false),
  'columns-3': (0xe09d, false),
  'globe': (0xe0eb, false),
  'shield': (0xe15b, false),
  'lock': (0xe10e, false),
  // Mirrored since spec 003 (A.11, A.12).
  'log-out': (0xe111, true),
  // Spec 003 (research R13), from the same lucide.css.
  'eye': (0xe0be, false),
  'eye-off': (0xe0bf, false),
  // Spec 003, Welcome's location chip (A.1).
  'map-pin': (0xe114, false),
  // Spec 004, Password updated (A.9).
  'key-round': (0xe4a7, false),
  // Spec 005, P.1's scholarship line.
  'badge-percent': (0xe47e, false),
  // Spec 006, Switch programme? (AP.2).
  'repeat': (0xe149, false),
  // Spec 006, Saved's account note (F.1).
  'cloud': (0xe08c, false),
  // Spec 007, the file row (D.1).
  'trash-2': (0xe18d, false),
  'file': (0xe0c4, false),
  'image': (0xe0f9, false),
  // Spec 007, MA.7.
  'file-search': (0xe0cf, false),
  // Spec 007, the upload sheets (D.2, D.3, D.9).
  'id-card': (0xe61b, false),
  'paperclip': (0xe130, false),
  'camera': (0xe068, false),
  // Spec 007, the access sheet (D.7).
  'camera-off': (0xe069, false),
  'image-off': (0xe1bf, false),
  'bell-off': (0xe05e, false),
  'bell-ring': (0xe223, false),
  'file-up': (0xe32a, false),
  // Spec 009, Link account (A.19).
  'link-2': (0xe108, false),
  // Spec 009, the Profile tab (PR.1).
  'folder-open': (0xe246, false),
  'message-square-text': (0xe579, false),
  'phone': (0xe136, false),
  'external-link': (0xe0bd, false),
  'shield-check': (0xe1fe, false),
  'scroll-text': (0xe463, false),
  'star': (0xe179, false),
  'user-x': (0xe1a2, false),
  'user-check': (0xe19f, false),
};

// The type.button size (data-model §2, T type.button).
const double _specButtonFontSize = 18;

// Which code token each spec name is. Closures, because the scaled tokens
// are getters that only work once ScreenUtil is initialised.

const Map<String, Color> _colors = {
  'raspberry': AppColors.raspberry,
  'raspberryLight': AppColors.raspberryLight,
  'raspberryDeep': AppColors.raspberryDeep,
  'navy': AppColors.navy,
  'ink': AppColors.ink,
  'slate': AppColors.slate,
  'slateDark': AppColors.slateDark,
  'white': AppColors.white,
  'ghost': AppColors.ghost,
  'blush': AppColors.blush,
  'blushLine': AppColors.blushLine,
  'line': AppColors.line,
  'lineStrong': AppColors.lineStrong,
  'control': AppColors.control,
  'controlSoft': AppColors.controlSoft,
  'skeletonSoft': AppColors.skeletonSoft,
  'success': AppColors.success,
  'successTint': AppColors.successTint,
  'apricotTint': AppColors.apricotTint,
  'plumage1': AppColors.plumage1,
  'plumage2': AppColors.plumage2,
  'plumage3': AppColors.plumage3,
  'plumage4': AppColors.plumage4,
  'plumage5': AppColors.plumage5,
};

final Map<String, double Function()> _spacing = {
  's2': () => AppSpacing.s2,
  's4': () => AppSpacing.s4,
  's6': () => AppSpacing.s6,
  's8': () => AppSpacing.s8,
  's10': () => AppSpacing.s10,
  's12': () => AppSpacing.s12,
  's14': () => AppSpacing.s14,
  's16': () => AppSpacing.s16,
  's18': () => AppSpacing.s18,
  's20': () => AppSpacing.s20,
  's22': () => AppSpacing.s22,
  's24': () => AppSpacing.s24,
  'screenMargin': () => AppSpacing.screenMargin,
  'cardPadding': () => AppSpacing.cardPadding,
  'rowPaddingX': () => AppSpacing.rowPaddingX,
  'rowPaddingY': () => AppSpacing.rowPaddingY,
  'sectionGap': () => AppSpacing.sectionGap,
};

// Each radius as a Radius, so both axes are checked.
final Map<String, Radius Function()> _radii = {
  'badgeSmall': () => AppRadii.badgeSmall,
  'badge': () => AppRadii.badge,
  'tag': () => AppRadii.tag,
  'logo': () => AppRadii.logo,
  'bubble': () => AppRadii.bubble,
  'field': () => AppRadii.field,
  'card': () => AppRadii.card,
  'cardLarge': () => AppRadii.cardLarge,
  'sheet': () => AppRadii.sheet,
};

// Each radius's BorderRadius form, which must carry the same radius.
final Map<String, BorderRadius Function()> _radiusBorders = {
  'badgeSmall': () => AppRadii.badgeSmallBorder,
  'badge': () => AppRadii.badgeBorder,
  'tag': () => AppRadii.tagBorder,
  'logo': () => AppRadii.logoBorder,
  'bubble': () => AppRadii.bubbleBorder,
  'field': () => AppRadii.fieldBorder,
  'card': () => AppRadii.cardBorder,
  'cardLarge': () => AppRadii.cardLargeBorder,
  'sheet': () => AppRadii.sheetBorder,
};

final Map<String, double Function()> _sizes = {
  'minTapTarget': () => AppSizes.minTapTarget,
  'buttonHeight': () => AppSizes.buttonHeight,
  'buttonSecondaryHeight': () => AppSizes.buttonSecondaryHeight,
  'iconButton': () => AppSizes.iconButton,
  'floatingButton': () => AppSizes.floatingButton,
  'fieldHeight': () => AppSizes.fieldHeight,
  'prefixBoxWidth': () => AppSizes.prefixBoxWidth,
  'chipMd': () => AppSizes.chipMd,
  'chipSm': () => AppSizes.chipSm,
  'tagHeight': () => AppSizes.tagHeight,
  'badgeHeight': () => AppSizes.badgeHeight,
  'badgeSmallHeight': () => AppSizes.badgeSmallHeight,
  'badgeClosedHeight': () => AppSizes.badgeClosedHeight,
  'logoRow': () => AppSizes.logoRow,
  'logoCompact': () => AppSizes.logoCompact,
  'logoFull': () => AppSizes.logoFull,
  'iconBubble': () => AppSizes.iconBubble,
  'fieldTileBubble': () => AppSizes.fieldTileBubble,
  'emptyBubble': () => AppSizes.emptyBubble,
  'successBubble': () => AppSizes.successBubble,
  'checkbox': () => AppSizes.checkbox,
  'trailingCheck': () => AppSizes.trailingCheck,
  'timelineDot': () => AppSizes.timelineDot,
  'timelineConnector': () => AppSizes.timelineConnector,
  'timelineHalo': () => AppSizes.timelineHalo,
  'timelineConnectorMin': () => AppSizes.timelineConnectorMin,
  'skeletonBarTitle': () => AppSizes.skeletonBarTitle,
  'skeletonBar': () => AppSizes.skeletonBar,
  'skeletonBarSmall': () => AppSizes.skeletonBarSmall,
  'skeletonTrailingWidth': () => AppSizes.skeletonTrailingWidth,
  'skeletonTrailingHeight': () => AppSizes.skeletonTrailingHeight,
  'progressSegment': () => AppSizes.progressSegment,
  'stepProgress': () => AppSizes.stepProgress,
  'sheetHandleWidth': () => AppSizes.sheetHandleWidth,
  'sheetHandleHeight': () => AppSizes.sheetHandleHeight,
  'unreadDot': () => AppSizes.unreadDot,
  'bellBadge': () => AppSizes.bellBadge,
  'tabBarContent': () => AppSizes.tabBarContent,
  'tabItemWidth': () => AppSizes.tabItemWidth,
  'navTopRoot': () => AppSizes.navTopRoot,
  'navTopSub': () => AppSizes.navTopSub,
  'hero': () => AppSizes.hero,
  'heroSheetEdge': () => AppSizes.heroSheetEdge,
  'cardCompactWidth': () => AppSizes.cardCompactWidth,
  'photoCompact': () => AppSizes.photoCompact,
  'photoFull': () => AppSizes.photoFull,
  'navLogoWidth': () => AppSizes.navLogoWidth,
  'navLogoHeight': () => AppSizes.navLogoHeight,
  'welcomeLogoWidth': () => AppSizes.welcomeLogoWidth,
  'welcomeLogoHeight': () => AppSizes.welcomeLogoHeight,
  'welcomeMarkCircle': () => AppSizes.welcomeMarkCircle,
  'welcomeMark': () => AppSizes.welcomeMark,
  'welcomeChip': () => AppSizes.welcomeChip,
  'stepDot': () => AppSizes.stepDot,
  'stepDotCurrent': () => AppSizes.stepDotCurrent,
  'stepNumber': () => AppSizes.stepNumber,
  'otpBoxWidth': () => AppSizes.otpBoxWidth,
  'otpBoxHeight': () => AppSizes.otpBoxHeight,
  'otpCaretHeight': () => AppSizes.otpCaretHeight,
};

final Map<String, double Function()> _iconSizes = {
  'tab': () => AppIconSizes.tab,
  'nav': () => AppIconSizes.nav,
  'rowLarge': () => AppIconSizes.rowLarge,
  'row': () => AppIconSizes.row,
  'bubble': () => AppIconSizes.bubble,
  'inline': () => AppIconSizes.inline,
  'inlineSmall': () => AppIconSizes.inlineSmall,
  'inlineTiny': () => AppIconSizes.inlineTiny,
  'empty': () => AppIconSizes.empty,
};

final Map<String, double Function()> _strokes = {
  'hairline': () => AppStrokes.hairline,
  'outline': () => AppStrokes.outline,
  'focus': () => AppStrokes.focus,
  'error': () => AppStrokes.error,
  'checkbox': () => AppStrokes.checkbox,
  'dotRing': () => AppStrokes.dotRing,
  'caret': () => AppStrokes.caret,
};

/// A small phone: narrower and much shorter than the design frame.
const Size _smallPhone = Size(360, 640);

/// What `.w` applies on [_smallPhone]: its width over the frame's (R4).
const double _widthScale = 360 / 402;

/// What `.r` applies on [_smallPhone]: the smaller of the width and height
/// scales (R4). `splitScreenMode` floors the height at 700, so the height
/// scale is 700 / 874 (about 0.80), not 640 / 874.
final double _radiusScale = math.min(_widthScale, 700 / 874);

/// Checks every getter in [actual] against its spec value in [spec] times
/// [scale]. The key sets must match, so a token missing on either side
/// fails too.
void _expectTable(
  Map<String, double> spec,
  Map<String, double Function()> actual, {
  double scale = 1,
  Set<String> unscaled = const {},
}) {
  expect(actual.keys.toSet(), spec.keys.toSet());
  for (final MapEntry(key: name, value: designValue) in spec.entries) {
    final factor = unscaled.contains(name) ? 1.0 : scale;
    expect(
      actual[name]!(), // Safe: the key sets were just checked to match.
      closeTo(designValue * factor, 1e-9),
      reason: name,
    );
  }
}

/// Checks every radius (and its `…Border` form) against [_specRadii] times
/// [scale].
void _expectRadii({double scale = 1}) {
  expect(_radii.keys.toSet(), _specRadii.keys.toSet());
  expect(_radiusBorders.keys.toSet(), _specRadii.keys.toSet());
  for (final MapEntry(key: name, value: designValue) in _specRadii.entries) {
    // Safe: the key sets were just checked to match.
    final radius = _radii[name]!();
    expect(radius.x, closeTo(designValue * scale, 1e-9), reason: name);
    expect(radius.y, closeTo(designValue * scale, 1e-9), reason: name);
    // Safe: the border map's keys were checked above too.
    final border = _radiusBorders[name]!();
    expect(border, BorderRadius.all(radius), reason: name);
  }
}

/// Pumps the app shell at [size] and returns the button style the theme
/// gives the tree, read through `context.appText`.
Future<TextStyle> _pumpAndReadButton(WidgetTester tester, Size size) async {
  late TextStyle button;
  await tester.pumpApp(
    Builder(
      builder: (context) {
        button = context.appText.button;
        return const SizedBox.shrink();
      },
    ),
    size: size,
  );
  return button;
}

void main() {
  group('on the 402 x 874 design frame', () {
    testWidgets('ScreenUtil scales by exactly 1', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      expect(ScreenUtil().scaleWidth, 1);
      expect(ScreenUtil().scaleText, 1);
    });

    testWidgets('every spacing token is its design value', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      _expectTable(_specSpacing, _spacing);
    });

    testWidgets('every radius is its design value', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      _expectRadii();
    });

    testWidgets('the pill is the unscaled 999 stadium', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      expect(AppRadii.pill, const Radius.circular(_specPill));
      expect(AppRadii.pillBorder, const BorderRadius.all(AppRadii.pill));
      expect(AppRadii.pillShape, isA<StadiumBorder>());
    });

    testWidgets('every size is its design value', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      _expectTable(_specSizes, _sizes);
    });

    testWidgets('every icon size is its design value', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      _expectTable(_specIconSizes, _iconSizes);
    });

    testWidgets('every stroke is its design value', (tester) async {
      await tester.pumpApp(const SizedBox.shrink());

      _expectTable(_specStrokes, _strokes);
    });

    testWidgets('the button style is exactly its design size', (tester) async {
      final button = await _pumpAndReadButton(tester, const Size(402, 874));

      expect(button.fontSize, _specButtonFontSize);
      expect(AppTypography.en.button.fontSize, _specButtonFontSize);
    });
  });

  group('on a 360 x 640 phone', () {
    testWidgets('ScreenUtil applies the R4 scales', (tester) async {
      await tester.pumpApp(const SizedBox.shrink(), size: _smallPhone);

      // Guards the expectations below: they assume these two factors.
      expect(ScreenUtil().scaleWidth, closeTo(_widthScale, 1e-9));
      expect(ScreenUtil().radius(1), closeTo(_radiusScale, 1e-9));
    });

    testWidgets('the minimum tap target is still 48', (tester) async {
      await tester.pumpApp(const SizedBox.shrink(), size: _smallPhone);

      expect(AppSizes.minTapTarget, _specSizes['minTapTarget']);
    });

    testWidgets('spacing scales by 360 / 402', (tester) async {
      await tester.pumpApp(const SizedBox.shrink(), size: _smallPhone);

      _expectTable(_specSpacing, _spacing, scale: _widthScale);
    });

    testWidgets('sizes scale by 360 / 402, except the tap target', (
      tester,
    ) async {
      await tester.pumpApp(const SizedBox.shrink(), size: _smallPhone);

      _expectTable(
        _specSizes,
        _sizes,
        scale: _widthScale,
        unscaled: const {'minTapTarget'},
      );
    });

    testWidgets('icon sizes and strokes scale by 360 / 402', (tester) async {
      await tester.pumpApp(const SizedBox.shrink(), size: _smallPhone);

      _expectTable(_specIconSizes, _iconSizes, scale: _widthScale);
      _expectTable(_specStrokes, _strokes, scale: _widthScale);
    });

    testWidgets('radii scale by the smaller scale, the pill not at all', (
      tester,
    ) async {
      await tester.pumpApp(const SizedBox.shrink(), size: _smallPhone);

      _expectRadii(scale: _radiusScale);
      expect(AppRadii.pill, const Radius.circular(_specPill));
    });

    testWidgets('the button style keeps its 18 floor', (tester) async {
      final button = await _pumpAndReadButton(tester, _smallPhone);

      // Unfloored, `.sp` would give 18 x 0.80 = 14.4 here (R4).
      expect(ScreenUtil().setSp(_specButtonFontSize), lessThan(18));
      expect(button.fontSize, greaterThanOrEqualTo(_specButtonFontSize));
      expect(button.fontSize, _specButtonFontSize);
      expect(AppTypography.en.button.fontSize, _specButtonFontSize);
    });

    testWidgets('no text style falls below its design size', (tester) async {
      await tester.pumpApp(const SizedBox.shrink(), size: _smallPhone);

      for (final styles in [AppTypography.en, AppTypography.ar]) {
        for (final role in AppTextRole.values) {
          expect(styles[role].fontSize, role.designSize, reason: role.name);
        }
      }
    });
  });

  group('AppSkeletonFractions', () {
    test('match data-model §5 (C:SkeletonCard)', () {
      expect(AppSkeletonFractions.headerTitle, 0.60);
      expect(AppSkeletonFractions.headerSubtitle, 0.30);
      expect(AppSkeletonFractions.rowColumn, 0.65);
      expect(AppSkeletonFractions.rowLineA, [0.80, 0.70, 0.75, 0.65]);
      expect(AppSkeletonFractions.rowLineB, [0.55, 0.40, 0.50, 0.45]);
    });
  });

  group('AppIcons', () {
    test('all and names line up, with unique names', () {
      expect(AppIcons.all, hasLength(AppIcons.names.length));
      expect(AppIcons.names.toSet(), hasLength(AppIcons.names.length));
    });

    test('lists the data-model §6 icons in order', () {
      expect(AppIcons.names, _specIcons.keys.toList());
    });

    test('every icon has its data-model §6 codepoint', () {
      for (final (index, name) in AppIcons.names.indexed) {
        expect(
          AppIcons.all[index].codePoint,
          _specIcons[name]?.$1,
          reason: name,
        );
      }
    });

    test('every icon uses the Lucide family', () {
      for (final (index, icon) in AppIcons.all.indexed) {
        expect(icon.fontFamily, 'Lucide', reason: AppIcons.names[index]);
        expect(icon.fontPackage, isNull, reason: AppIcons.names[index]);
      }
    });

    test('only the chevrons and log-out match the text direction', () {
      final directional = [
        for (final (index, icon) in AppIcons.all.indexed)
          if (icon.matchTextDirection) AppIcons.names[index],
      ];

      expect(directional, ['chevron-left', 'chevron-right', 'log-out']);
      expect(AppIcons.chevronLeft.matchTextDirection, isTrue);
      expect(AppIcons.chevronRight.matchTextDirection, isTrue);
      for (final (index, name) in AppIcons.names.indexed) {
        expect(
          AppIcons.all[index].matchTextDirection,
          _specIcons[name]?.$2,
          reason: name,
        );
      }
    });
  });

  group('AppColors', () {
    test('has every data-model §1 token', () {
      expect(_colors.keys.toSet(), _specColors.keys.toSet());
      expect(_colors, hasLength(24));
    });

    for (final MapEntry(key: name, value: argb) in _specColors.entries) {
      test('$name is its data-model §1 value', () {
        expect(_colors[name], Color(argb));
      });
    }
  });
}
