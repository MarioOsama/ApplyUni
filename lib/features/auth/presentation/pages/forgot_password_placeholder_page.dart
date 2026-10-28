import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_top_bar.dart';
import 'package:flutter/material.dart';

/// "Forgot password?" until spec 004 builds password recovery (FR-014): a
/// back control and a note that the screen is coming.
class ForgotPasswordPlaceholderPage extends StatelessWidget {
  /// Creates the page. [onBack] returns to Sign in.
  const ForgotPasswordPlaceholderPage({required this.onBack, super.key});

  /// Leaves the page.
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppScaffold(
      background: AppColors.white,
      scrollable: false,
      navBar: AuthTopBar.back(onBack: onBack),
      body: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          // At least the visible height, so the note is centred when it fits
          // and scrolls at large text scales.
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  vertical: AppSpacing.sectionGap,
                ),
                child: AppEmptyState(
                  icon: AppIcons.lock,
                  title: l10n.forgotPasswordTitle,
                  body: l10n.forgotPasswordPlaceholderBody,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
