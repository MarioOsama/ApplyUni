/// Contrast audit of every text/background pair the design system draws
/// (spec 002, T088, FR-042, SC-005).
///
/// The ratio is computed from the token colours with the WCAG 2.x formula,
/// so it checks the palette itself rather than a rendered pixel (the
/// framework's `textContrastGuideline` misreads thin Latin strokes, see
/// `responsive_layout_test.dart`). Only pairs the components really use are
/// listed, as in research R6 plus the status tones, the tab colours and the
/// banner tones. The rejected pairs (Slate on Ghost or Blush, white on
/// Raspberry Light) are deliberately absent from the pass lists: components
/// use Slate Dark or a different fill there.
///
/// Every token here is opaque, so `computeLuminance` (which ignores alpha)
/// is exact. `_ratio` still composites with `Color.alphaBlend` so a future
/// translucent tone can't be measured as if it were opaque.
library;

import 'dart:math' as math;

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_gradients.dart';
import 'package:apply_uni_app/core/theme/app_provider_brand.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/component_harness.dart';

/// WCAG AA for normal-size text.
const double _normal = 4.5;

/// WCAG AA for large text (18 pt regular, or 14 pt bold and up).
const double _large = 3;

/// The WCAG 2.x contrast ratio of [foreground] on [background], both
/// composited over [surface] (White by default) when translucent.
double _ratio(Color foreground, Color background, {Color? surface}) {
  final bg = Color.alphaBlend(background, surface ?? AppColors.white);
  final fg = Color.alphaBlend(foreground, bg);
  final la = fg.computeLuminance();
  final lb = bg.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

/// One pair under test: its name, text colour and fill.
typedef _Pair = (String name, Color fg, Color bg);

/// Text pairs that must reach [_normal].
final List<_Pair> _normalPairs = [
  // Primary text on every page surface.
  ('Ink on White', AppColors.ink, AppColors.white),
  ('Ink on Ghost', AppColors.ink, AppColors.ghost),
  ('Ink on Blush', AppColors.ink, AppColors.blush),
  // Secondary text: Slate on White, Slate Dark on tints (R6).
  ('Slate on White', AppColors.slate, AppColors.white),
  ('Slate Dark on Ghost', AppColors.slateDark, AppColors.ghost),
  ('Slate Dark on Blush', AppColors.slateDark, AppColors.blush),
  // Raspberry Deep: tags, error text, links, active tab.
  ('Raspberry Deep on Blush', AppColors.raspberryDeep, AppColors.blush),
  ('Raspberry Deep on White', AppColors.raspberryDeep, AppColors.white),
  ('Raspberry Deep on Ghost', AppColors.raspberryDeep, AppColors.ghost),
  // Navy: banners, outline buttons, apricot and closed badges.
  ('Navy on White', AppColors.navy, AppColors.white),
  ('Navy on Ghost', AppColors.navy, AppColors.ghost),
  ('Navy on Blush', AppColors.navy, AppColors.blush),
  ('Navy on Plumage 2', AppColors.navy, AppColors.plumage2),
  ('Navy on Line', AppColors.navy, AppColors.line),
  // Success text.
  ('Success on White', AppColors.success, AppColors.white),
  (
    'Success On Tint on Success Tint',
    AppColors.successOnTint,
    AppColors.successTint,
  ),
  // The offline banner, and the start stop of the primary gradient.
  ('White on Navy', AppColors.white, AppColors.navy),
  ('White on Raspberry Deep', AppColors.white, AppColors.raspberryDeep),
];

void main() {
  group('formula sanity (R6 numbers)', () {
    // Guards the helper: a wrong formula could pass every pair below.
    test('white on Raspberry is 4.12', () {
      expect(_ratio(AppColors.white, AppColors.raspberry), closeTo(4.12, 0.01));
    });

    test('Slate on White is 4.67', () {
      expect(_ratio(AppColors.slate, AppColors.white), closeTo(4.67, 0.01));
    });

    test('the rejected pairs really are below the bar', () {
      expect(_ratio(AppColors.slate, AppColors.ghost), lessThan(_normal));
      expect(_ratio(AppColors.slate, AppColors.blush), lessThan(_normal));
      expect(
        _ratio(AppColors.white, AppColors.raspberryLight),
        lessThan(_large),
      );
    });

    test('translucent colours are composited, not read as opaque', () {
      const half = Color(0x80000000);
      expect(_ratio(half, AppColors.white), greaterThan(1.5));
      expect(_ratio(half, const Color(0xFF000000)), closeTo(1, 0.001));
    });
  });

  group('token pairs', () {
    for (final (name, fg, bg) in _normalPairs) {
      test('$name reaches 4.5', () {
        expect(_ratio(fg, bg), greaterThanOrEqualTo(_normal));
      });
    }

    test('the semantic roles resolve to the audited pairs', () {
      const c = AppColorsExtension.light;
      final roles = <String, double>{
        'textPrimary on White': _ratio(c.textPrimary, AppColors.white),
        'textSecondary on White': _ratio(c.textSecondary, AppColors.white),
        'textSecondaryOnTint on Ghost': _ratio(
          c.textSecondaryOnTint,
          AppColors.ghost,
        ),
        'textSecondaryOnTint on Blush': _ratio(
          c.textSecondaryOnTint,
          AppColors.blush,
        ),
        'error on errorSurface': _ratio(c.error, c.errorSurface),
        'success on White': _ratio(c.success, AppColors.white),
        'infoInverse on info': _ratio(c.infoInverse, c.info),
        'status rose': _ratio(
          c.statusRose.foreground,
          c.statusRose.background,
        ),
        'status apricot': _ratio(
          c.statusApricot.foreground,
          c.statusApricot.background,
        ),
        'status neutral': _ratio(
          c.statusNeutral.foreground,
          c.statusNeutral.background,
        ),
        'status closed': _ratio(
          c.statusClosed.foreground,
          c.statusClosed.background,
        ),
        // AP.2's Kept tag (Maro 2026-11-12: Success darkened for 4.5).
        'status success': _ratio(
          c.statusSuccess.foreground,
          c.statusSuccess.background,
        ),
      };
      expect(roles, hasLength(12));
      for (final MapEntry(:key, :value) in roles.entries) {
        expect(value, greaterThanOrEqualTo(_normal), reason: key);
      }
    });

    test('tab colours reach 4.5 on the bar surface (White)', () {
      // app_tab_bar.dart: Raspberry Deep selected, Slate otherwise, on White.
      expect(
        _ratio(AppColors.raspberryDeep, AppColors.white),
        greaterThanOrEqualTo(_normal),
        reason: 'active tab',
      );
      expect(
        _ratio(AppColors.slate, AppColors.white),
        greaterThanOrEqualTo(_normal),
        reason: 'inactive tab',
      );
    });

    test('banner tones: text on its own fill', () {
      const c = AppColorsExtension.light;
      final banners = <String, double>{
        'info: Navy on White': _ratio(AppColors.navy, AppColors.white),
        'tint: Navy on Ghost': _ratio(AppColors.navy, AppColors.ghost),
        'error body: Navy on errorSurface': _ratio(
          AppColors.navy,
          c.errorSurface,
        ),
        'error title: textPrimary on errorSurface': _ratio(
          c.textPrimary,
          c.errorSurface,
        ),
        'error icon: error on errorSurface': _ratio(c.error, c.errorSurface),
        'offline: infoInverse on info': _ratio(c.infoInverse, c.info),
      };
      expect(banners, hasLength(6));
      for (final MapEntry(:key, :value) in banners.entries) {
        expect(value, greaterThanOrEqualTo(_normal), reason: key);
      }
    });
  });

  group('auth screens (spec 003, T071)', () {
    test('text on its own fill', () {
      const c = AppColorsExtension.light;
      final pairs = <String, double>{
        // Titles, step and benefit titles.
        'textPrimary on White': _ratio(c.textPrimary, AppColors.white),
        // Subtitles, the location chip, Account created's note.
        'Navy on White': _ratio(AppColors.navy, AppColors.white),
        // Step and benefit bodies, the consent line.
        'textSecondary on White': _ratio(c.textSecondary, AppColors.white),
        // The consent line's error.
        'error on White': _ratio(c.error, AppColors.white),
        // How it works' first step number, 15 px bold: not large text.
        'step 1: White on Raspberry Deep': _ratio(
          AppColors.white,
          AppColors.raspberryDeep,
        ),
        // The other step numbers.
        'steps 2 to 4: Navy on Ghost': _ratio(AppColors.navy, AppColors.ghost),
      };
      expect(pairs, hasLength(6));
      for (final MapEntry(:key, :value) in pairs.entries) {
        expect(value, greaterThanOrEqualTo(_normal), reason: key);
      }
    });

    test('white on Raspberry is under 4.5, so no auth text uses it', () {
      expect(_ratio(AppColors.white, AppColors.raspberry), lessThan(_normal));
    });
  });

  group('password recovery and change (spec 004, T044)', () {
    test('text on its own fill', () {
      const c = AppColorsExtension.light;
      final pairs = <String, double>{
        // The "Password updated" snackbar: white text and icon.
        'snackbar: White on success': _ratio(AppColors.white, c.success),
        // "Resend code", an AppTextLink.
        'resend link: Raspberry Deep on White': _ratio(
          AppColors.raspberryDeep,
          AppColors.white,
        ),
        // "Resend code in 0:42", the "can take up to a minute" line, and the
        // header's end label ("Profile" on Change password).
        'textSecondary on White': _ratio(c.textSecondary, AppColors.white),
        // A code box's digit, as typed and after a wrong code.
        'code digit: textPrimary on White': _ratio(
          c.textPrimary,
          AppColors.white,
        ),
        'code digit: textPrimary on errorSurface': _ratio(
          c.textPrimary,
          c.errorSurface,
        ),
      };
      expect(pairs, hasLength(5));
      for (final MapEntry(:key, :value) in pairs.entries) {
        expect(value, greaterThanOrEqualTo(_normal), reason: key);
      }
    });
  });

  group('catalogue screens (spec 005, T068)', () {
    test('text on its own fill', () {
      const c = AppColorsExtension.light;
      final pairs = <String, double>{
        // P.1's fee card on Blush (AppStatTile.fee): "Tuition per year",
        // the fee, the scholarship line and the counsellor note.
        'fee label: Raspberry Deep on Blush': _ratio(
          AppColors.raspberryDeep,
          AppColors.blush,
        ),
        'fee: textPrimary on Blush': _ratio(c.textPrimary, AppColors.blush),
        'scholarship line: Raspberry Deep on Blush': _ratio(
          AppColors.raspberryDeep,
          AppColors.blush,
        ),
        'fee note: Navy on Blush': _ratio(AppColors.navy, AppColors.blush),
        // U.2's "+ {n} more" row, an accent row in a White card.
        '+ more: Raspberry Deep on White': _ratio(
          AppColors.raspberryDeep,
          AppColors.white,
        ),
        // Level chips: on White (U.1, AppChip.md) and in U.2's and P.2's
        // headers on the Ghost page (AppChip.sm, no fill); selected chips
        // are White on Navy.
        'chip: Navy on White': _ratio(AppColors.navy, AppColors.white),
        'header chip: Navy on Ghost': _ratio(AppColors.navy, AppColors.ghost),
        'selected chip: White on Navy': _ratio(
          AppColors.white,
          AppColors.navy,
        ),
        // P.1's level and field tags.
        'level tag: Raspberry Deep on Blush': _ratio(
          AppColors.raspberryDeep,
          AppColors.blush,
        ),
        'field tag: Navy on Ghost': _ratio(AppColors.navy, AppColors.ghost),
        // The offline banner over loaded content: its own fill, whatever
        // is under it.
        'offline banner: infoInverse on info': _ratio(c.infoInverse, c.info),
      };
      expect(pairs, hasLength(11));
      for (final MapEntry(:key, :value) in pairs.entries) {
        expect(value, greaterThanOrEqualTo(_normal), reason: key);
      }
    });

    test('the offline banner is opaque, so content under it never shows '
        'through its text', () {
      const c = AppColorsExtension.light;
      expect(c.info.a, 1);
      // Over the darkest and lightest content alike, the ratio holds.
      for (final under in [AppColors.ink, AppColors.white, AppColors.blush]) {
        expect(
          _ratio(c.infoInverse, c.info, surface: under),
          greaterThanOrEqualTo(_normal),
        );
      }
    });
  });

  group('spec 009 screens (T076)', () {
    test('provider buttons and pills: label on its brand fill', () {
      final pairs = <String, double>{
        // "Continue with Google" and the Google pill on White.
        'Google label on its fill': _ratio(
          AppProviderBrand.googleText,
          AppProviderBrand.googleFill,
        ),
        // "Continue with Apple" and the Apple pill on black.
        'Apple label on its fill': _ratio(
          AppProviderBrand.appleContent,
          AppProviderBrand.appleFill,
        ),
        // The compact Connect pills of ST.4 use the same two pairs.
        'Google label on White': _ratio(
          AppProviderBrand.googleText,
          AppColors.white,
        ),
      };
      expect(pairs, hasLength(3));
      for (final MapEntry(:key, :value) in pairs.entries) {
        expect(value, greaterThanOrEqualTo(_normal), reason: key);
      }
    });

    test('the Google button outline is a visible edge (3:1 on White)', () {
      expect(
        _ratio(AppProviderBrand.googleOutline, AppColors.white),
        greaterThanOrEqualTo(_large),
      );
    });

    test('text on its own fill', () {
      const c = AppColorsExtension.light;
      final pairs = <String, double>{
        // Notifications "Off" (alert value, bold) and the hint under it.
        'Off value: Raspberry Deep on White': _ratio(
          AppColors.raspberryDeep,
          AppColors.white,
        ),
        // AD.x's destructive button: solid Raspberry Deep, white label.
        'destructive button: White on Raspberry Deep': _ratio(
          AppColors.white,
          AppColors.raspberryDeep,
        ),
        // ST.4's "Connected" status and ST.6's toast.
        'Connected: Success on White': _ratio(c.success, AppColors.white),
        'toast: White on success': _ratio(AppColors.white, c.success),
        // Section headings on the page (P6-11).
        'section heading: textSecondaryOnTint on Ghost': _ratio(
          c.textSecondaryOnTint,
          AppColors.ghost,
        ),
        // The locked email of A.17/A.18 and the details values (PR.3).
        'locked value: textPrimary on Ghost': _ratio(
          c.textPrimary,
          AppColors.ghost,
        ),
        'row value: textSecondary on White': _ratio(
          c.textSecondary,
          AppColors.white,
        ),
        // CT.9's note and AD.7's banner use the error banner tone.
        'error banner: Navy on errorSurface': _ratio(
          AppColors.navy,
          c.errorSurface,
        ),
      };
      expect(pairs, hasLength(8));
      for (final MapEntry(:key, :value) in pairs.entries) {
        expect(value, greaterThanOrEqualTo(_normal), reason: key);
      }
    });

    for (final locale in ComponentLayout.locales) {
      // The initials are white on the primary gradient, 4.12:1 at its
      // lightest stop. It holds only because they are large text (at least
      // 18 and bold), so the 3:1 bar applies: the same exception as the
      // buttons' (P6-11).
      testWidgets('avatar initials are large bold text in '
          '${locale.languageCode}', (tester) async {
        late AppTextStyles text;
        await pumpComponent(tester, (context) {
          text = context.appText;
          return const SizedBox.shrink();
        }, locale: locale);
        final style = text.avatarInitials;
        expect(style.fontSize, greaterThanOrEqualTo(18));
        expect(
          style.fontWeight?.value,
          greaterThanOrEqualTo(FontWeight.w700.value),
        );
      });
    }
  });

  group('white text on the primary gradient', () {
    test('the stops are Raspberry Deep then Raspberry', () {
      expect(AppGradients.primary.colors, [
        AppColors.raspberryDeep,
        AppColors.raspberry,
      ]);
    });

    test('the start stop passes AA; the end stop is the 4.12 exception', () {
      final [start, end] = AppGradients.primary.colors;
      expect(
        _ratio(AppColors.white, start),
        greaterThanOrEqualTo(_normal),
        reason: 'Raspberry Deep stop',
      );
      final endRatio = _ratio(AppColors.white, end);
      expect(endRatio, closeTo(4.12, 0.01));
      expect(endRatio, lessThan(_normal));
    });

    for (final locale in ComponentLayout.locales) {
      // The exception holds only because the label is large text: at least
      // 18 logical pt and bold, so it falls under the 3:1 bar.
      testWidgets('the button style is large text in ${locale.languageCode}', (
        tester,
      ) async {
        late AppTextStyles text;
        await pumpComponent(tester, (context) {
          text = context.appText;
          return const SizedBox.shrink();
        }, locale: locale);
        final style = text.button;
        expect(style.fontSize, greaterThanOrEqualTo(18));
        expect(
          style.fontWeight?.value,
          greaterThanOrEqualTo(FontWeight.w700.value),
        );
        expect(
          _ratio(AppColors.white, AppGradients.primary.colors.last),
          greaterThanOrEqualTo(_large),
        );
      });
    }
  });
}
