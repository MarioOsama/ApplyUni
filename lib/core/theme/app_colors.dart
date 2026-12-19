import 'package:flutter/painting.dart';

/// Raw colour tokens from the Claude Design foundations
/// (`docs/design/foundations/tokens.json`, spec 002 data-model §1).
///
/// These are the only colours the app may use (FR-001). Widgets should read
/// them through the semantic roles of `AppColorsExtension` where one fits;
/// the raw tokens stay public for the theme and the components that draw a
/// specific design colour.
abstract final class AppColors {
  /// Raspberry (`color.raspberry`): primary accents, unread dots, the heart,
  /// error borders, and the end stop of the primary gradient.
  ///
  /// White text on it reaches only about 4.1:1, so text on it must be at
  /// the 18 pt bold Button style or larger (FR-043).
  static const Color raspberry = Color(0xFFDF416A);

  /// Raspberry Light (`color.raspberryLight`): the export's primary gradient
  /// end stop. It never sits under text (FR-043): white on it is about
  /// 2.7:1. The gallery shows the export's gradient with it, next to the
  /// fixed Raspberry Deep → Raspberry one.
  ///
  /// On [ink] it is light enough for text and icons (7.0:1): the action
  /// and the alert icon of the snack bar's Ink tones (spec 006, F.8, C.4).
  static const Color raspberryLight = Color(0xFFFF6B96);

  /// Raspberry Deep (`color.raspberryDeep`): links, error text, the active
  /// tab, tag text, and the start stop of the primary gradient (FR-043),
  /// where [raspberry] is too light for small text.
  static const Color raspberryDeep = Color(0xFFB82F53);

  /// Navy (`color.navy`): icons, outline buttons, selected chips and the
  /// offline banner.
  static const Color navy = Color(0xFF182841);

  /// Ink (`color.ink`): primary text.
  static const Color ink = Color(0xFF110C2D);

  /// Slate (`color.slate`): secondary text, placeholders, inactive tabs and
  /// chevrons, on [white] only. On [ghost] or [blush] it falls to about
  /// 4.4:1, so text there uses [slateDark] instead (FR-042, R6).
  static const Color slate = Color(0xFF737477);

  /// Slate Dark (`color.slateDark`): secondary text on [ghost] and [blush],
  /// where [slate] misses AA contrast (FR-042, R6).
  static const Color slateDark = Color(0xFF4A4B4E);

  /// White (`color.white`): cards, headers, bars, and text on dark or brand
  /// colours.
  static const Color white = Color(0xFFFFFFFF);

  /// Ghost (`color.ghost`): the app background and inset tiles.
  static const Color ghost = Color(0xFFF9F8FF);

  /// Blush (`color.blush`): the rose tint for icon bubbles, unread rows,
  /// error fields and the fee card.
  static const Color blush = Color(0xFFFFF5F8);

  /// Blush Line (`color.blushLine`): the border on [blush] surfaces.
  static const Color blushLine = Color(0xFFF6D3DD);

  /// Line (`color.line`): card borders, dividers, empty progress segments
  /// and the skeleton base. The design is flat, so this border does the job
  /// a shadow would (FR-007).
  static const Color line = Color(0xFFECEAF5);

  /// Line Strong (`color.lineStrong`): input borders and unselected chips.
  static const Color lineStrong = Color(0xFFE2E0EC);

  /// Control (`color.control`): the unchecked checkbox border.
  static const Color control = Color(0xFFC9C6DA);

  /// Control Soft (`color.controlSoft`): the ring of an upcoming tracker
  /// step.
  static const Color controlSoft = Color(0xFFD9D6E6);

  /// Skeleton Soft (`color.skeletonSoft`): the second skeleton tone and the
  /// shimmer highlight.
  static const Color skeletonSoft = Color(0xFFF1F0F6);

  /// Success (`color.success`): the valid-field check and "Added" states.
  static const Color success = Color(0xFF0B874B);

  /// Success Tint (`color.successTint`): the success icon bubble.
  static const Color successTint = Color(0xFFE7F3EC);

  /// Success On Tint: [success] darkened (same hue, lower lightness) to 4.51:1
  /// on [successTint], where [success] itself measures 4.02:1. The text of
  /// the success status badge, AP.2's "Kept" tag. Not in the design export:
  /// derived by Maro's decision of 2026-11-12.
  static const Color successOnTint = Color(0xFF0A7E46);

  /// Apricot Tint (`color.apricotTint`): action-needed rows, the tracker
  /// note and the current-step halo.
  static const Color apricotTint = Color(0xFFFEF4EE);

  // The plumage feathers are journey colours, not UI colours: FR-003 limits
  // them to the tracker and the apricot action-needed tones, and the token
  // scan enforces that outside lib/core/theme/.

  /// Plumage 1 (`plumage.1`): the first tracker step.
  static const Color plumage1 = Color(0xFFDF416A);

  /// Plumage 2 (`plumage.2`, apricot): the second tracker step, and the
  /// action-needed tones of the apricot status badge and notification
  /// bubble (FR-003).
  static const Color plumage2 = Color(0xFFF5995D);

  /// Plumage 3 (`plumage.3`): the third tracker step.
  static const Color plumage3 = Color(0xFFF9D24F);

  /// Plumage 4 (`plumage.4`): the fourth tracker step.
  static const Color plumage4 = Color(0xFF0B874B);

  /// Plumage 5 (`plumage.5`): the fifth tracker step.
  static const Color plumage5 = Color(0xFF314F8B);

  /// The dimmed page behind a bottom sheet: [ink] at 45%, as spec 003's
  /// sheet frames draw it (A.12, A.13). Not a tokens.json colour, but
  /// derived from one, so it is a getter (`Color.withValues` is not const).
  static Color get scrim => ink.withValues(alpha: 0.45);

  /// [white] at 96%: the in-app push banner's surface (spec 008, N.8), so
  /// the page behind it shows faintly, as the frame draws it. Derived like
  /// [scrim].
  static Color get pushBannerSurface => white.withValues(alpha: 0.96);

  /// [white] at 12% on Navy: the selection bar's icon tile (spec 006,
  /// AP.5, a Claude-drawn frame). Derived like [scrim].
  static Color get onNavyTile => white.withValues(alpha: 0.12);

  /// [white] at 80% on Navy: the selection bar's second line (AP.5). On
  /// Navy it is about 10:1, so it still passes AA as small text.
  static Color get onNavyMuted => white.withValues(alpha: 0.8);
}
