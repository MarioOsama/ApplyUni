import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';

/// The top row of the auth screens, used as `AppScaffold.navBar`: a back
/// control (A.5), or the language pill when the screen is the first one
/// (A.10, contracts/auth-routing.md).
///
/// As a nav bar it keeps its content below the status bar itself. Both
/// forms are the same height, so the title below doesn't move between
/// them.
class AuthTopBar extends StatelessWidget {
  /// The back control, with the onboarding step after it when [step] and
  /// [total] are given ("3 / 3" on Create account from How it works, A.3),
  /// or with [endLabel] ("Profile" on Change password, A.15).
  const AuthTopBar.back({
    required VoidCallback this.onBack,
    this.step,
    this.total,
    this.endLabel,
    super.key,
  }) : languageLabel = null,
       onLanguage = null;

  /// The language pill, at the end side.
  const AuthTopBar.language({
    required String this.languageLabel,
    required VoidCallback this.onLanguage,
    super.key,
  }) : onBack = null,
       step = null,
       total = null,
       endLabel = null;

  /// Goes back; set by [AuthTopBar.back].
  final VoidCallback? onBack;

  /// The onboarding step shown with the back control, or null.
  final int? step;

  /// The number of onboarding steps, or null.
  final int? total;

  /// The text at the end side instead of a step, or null.
  final String? endLabel;

  /// The language the pill switches to; set by [AuthTopBar.language].
  final String? languageLabel;

  /// Switches the language; set by [AuthTopBar.language].
  final VoidCallback? onLanguage;

  @override
  Widget build(BuildContext context) {
    final languageLabel = this.languageLabel;
    final onLanguage = this.onLanguage;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        top: MediaQuery.paddingOf(context).top,
      ),
      child: languageLabel != null && onLanguage != null
          ? Padding(
              // The pill sits 4 further in than the back control (A.10).
              padding: EdgeInsetsDirectional.only(
                top: AppSizes.navTopSub,
                start: AppSpacing.s16,
                end: AppSpacing.screenMargin,
              ),
              child: ConstrainedBox(
                // The back control's hit area, so the title stays put.
                constraints: const BoxConstraints(
                  minHeight: AppSizes.minTapTarget,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: AppLanguagePill(
                    label: languageLabel,
                    onTap: onLanguage,
                  ),
                ),
              ),
            )
          : AppStepHeader(
              onBack: onBack,
              step: step,
              total: total,
              endLabel: endLabel,
            ),
    );
  }
}
