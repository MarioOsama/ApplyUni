import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// G.7's card: "Sign in or create an account" with what an account is for,
/// then "Sign in" (primary) and "Create an account" (outline).
///
/// The header is A.11's identity row (`AppListRow` with the avatar bubble)
/// for the guest, as G.7 is drawn from A.11. The card's own padding plus
/// the row's make the frame's 16 all round and 14 above the buttons.
class GuestAccountCard extends StatelessWidget {
  /// Creates the card; [onSignIn] and [onCreateAccount] run on the buttons.
  const GuestAccountCard({
    required this.onSignIn,
    required this.onCreateAccount,
    super.key,
  });

  /// Called by "Sign in".
  final VoidCallback onSignIn;

  /// Called by "Create an account".
  final VoidCallback onCreateAccount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AppCard(
      // With the row's 14 x 12 padding: the frame's 16 at every edge.
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s2,
        vertical: AppSpacing.s4,
      ),
      // A row outside an AppListCard paints its own white square; clipped
      // to the card's inner corners, it doesn't cover the rounded border.
      child: ClipRRect(
        borderRadius: BorderRadius.all(
          AppRadii.card - Radius.circular(AppStrokes.hairline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppListRow(
              title: l10n.guestProfileCardTitle,
              subtitle: l10n.guestProfileCardBody,
              leading: const AppRowLeading.bubble(AppIcons.circleUser),
              trailing: AppRowTrailing.none,
            ),
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.rowPaddingX,
                end: AppSpacing.rowPaddingX,
                top: AppSpacing.s2,
                bottom: AppSpacing.rowPaddingY,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppButton.primary(
                    label: l10n.guestPromptSignIn,
                    onPressed: onSignIn,
                  ),
                  SizedBox(height: AppSpacing.s10),
                  AppButton.outline(
                    label: l10n.accountPromptCreateAccount,
                    onPressed: onCreateAccount,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
