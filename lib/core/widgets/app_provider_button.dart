import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_provider_brand.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/src/fill_width.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/core/widgets/src/provider_logo.dart';
import 'package:flutter/material.dart';

/// The Google or Apple sign-in button (spec 009, A.1/A.3/A.5, FR-002).
///
/// Each follows its provider's branding, so neither takes the app's own
/// button colours:
/// - Apple: a black pill with the white logo on the leading side;
/// - Google: a white pill with a grey outline, the four-colour G and dark
///   grey text.
///
/// Both are [AppSizes.providerButtonHeight] tall at least and fill the width
/// they are given, so a pair is the same size. The label wraps and the button
/// grows at a large text scale rather than clipping it.
///
/// States come from [InteractiveSurface], as for `AppButton`: pressed,
/// keyboard focus and, when [onPressed] is null, disabled. While [isLoading]
/// a spinner replaces the logo and label, the button keeps its size and
/// colours, ignores taps and screen readers hear [busyLabel] (or "Loading"),
/// disabled.
///
/// [AppProviderButton.compact] is the small pill of a Connected accounts row
/// (spec 009, ST.4): [AppSizes.chipSm] tall and as wide as its label, in the
/// same provider colours. Its hit area is still 48 tall.
class AppProviderButton extends StatelessWidget {
  /// Creates the button for [provider] with [label], the provider's approved
  /// title such as "Continue with Apple".
  const AppProviderButton({
    required this.provider,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.busyLabel,
    super.key,
  }) : compact = false;

  /// Creates the small pill of a Connected accounts row: as wide as its
  /// [label] instead of filling the width.
  const AppProviderButton.compact({
    required this.provider,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.busyLabel,
    super.key,
  }) : compact = true;

  /// Whose button this is.
  final SocialProvider provider;

  /// The visible label.
  final String label;

  /// Called on tap. Null disables the button.
  final VoidCallback? onPressed;

  /// Whether the provider's own sign-in is open: a spinner replaces the
  /// content and taps are ignored.
  final bool isLoading;

  /// What a screen reader says while [isLoading], for example "Signing in
  /// with Apple". Falls back to the general "Loading".
  final String? busyLabel;

  /// Whether this is the small pill that is as wide as its label.
  final bool compact;

  bool get _isApple => provider == SocialProvider.apple;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final foreground = _isApple
        ? AppProviderBrand.appleContent
        : AppProviderBrand.googleText;
    // Apple asks for the system font and Google for Roboto; the app keeps
    // Cairo for both, which also covers Arabic, and takes only their sizes
    // and weights.
    final style = compact
        ? text.buttonText.copyWith(color: foreground)
        : _isApple
        ? text.navTitle.copyWith(
            fontWeight: AppFontWeights.semiBold,
            color: foreground,
          )
        : text.input.copyWith(
            fontWeight: AppFontWeights.medium,
            color: foreground,
          );

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ProviderLogo(provider: provider),
        SizedBox(width: _isApple ? AppSpacing.s8 : AppSpacing.s10),
        Flexible(
          child: Text(label, style: style, textAlign: TextAlign.center),
        ),
      ],
    );

    final visual = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: compact ? AppSizes.chipSm : AppSizes.providerButtonHeight,
      ),
      child: DecoratedBox(
        decoration: _decoration(),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: compact ? AppSpacing.s16 : AppSpacing.s24,
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: isLoading
                ? _Spinner(content: content, color: foreground)
                : content,
          ),
        ),
      ),
    );

    Widget button = InteractiveSurface(
      shape: AppRadii.pillShape,
      // Apple's fill is dark, so the white pressed overlay; Google's is
      // white, so the dark one.
      filled: _isApple,
      onTap: onPressed,
      child: visual,
    );
    if (isLoading) {
      // As `AppButton`: it looks enabled but takes no input, and screen
      // readers hear it as a disabled, busy button.
      button = Semantics(
        container: true,
        button: true,
        enabled: false,
        label: busyLabel ?? context.l10n.loadingLabel,
        child: ExcludeSemantics(
          child: IgnorePointer(child: ExcludeFocus(child: button)),
        ),
      );
    }
    return compact ? button : FillWidth(child: button);
  }

  ShapeDecoration _decoration() {
    if (_isApple) {
      return const ShapeDecoration(
        color: AppProviderBrand.appleFill,
        shape: AppRadii.pillShape,
      );
    }
    // The outline is inside the pill, so the outer height stays the token.
    return ShapeDecoration(
      color: AppProviderBrand.googleFill,
      shape: AppRadii.pillShape.copyWith(
        side: BorderSide(
          color: AppProviderBrand.googleOutline,
          width: AppStrokes.hairline,
        ),
      ),
    );
  }
}

/// The spinner over the content, which stays laid out but invisible so the
/// button keeps its idle size in every language and text scale.
class _Spinner extends StatelessWidget {
  const _Spinner({required this.content, required this.color});

  final Widget content;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Visibility(
          visible: false,
          maintainSize: true,
          maintainAnimation: true,
          maintainState: true,
          child: content,
        ),
        ExcludeSemantics(
          child: SizedBox.square(
            dimension: AppStateTokens.loadingIndicatorSize,
            child: CircularProgressIndicator(
              strokeWidth: AppStateTokens.loadingStroke,
              color: color,
              backgroundColor: Colors.transparent,
            ),
          ),
        ),
      ],
    );
  }
}
