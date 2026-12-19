import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/sign_in_method_chips.dart';
import 'package:flutter/material.dart';

/// The view-only profile card at the top of the Profile tab (spec 009,
/// FR-034, PR.1): the initials avatar, the name, the email and a chip per
/// sign-in method. Tapping it opens Profile details.
///
/// The email reads left to right in both languages and ends in an ellipsis
/// when it is too long for one line, as ST.1 draws an Apple relay address;
/// Profile details shows it whole. A screen reader reads the card as one
/// button: name, email, and that it opens the details.
class ProfileCard extends StatelessWidget {
  /// Creates the card for [student] with [methods]'s chips.
  const ProfileCard({
    required this.student,
    required this.methods,
    required this.onTap,
    super.key,
  });

  /// Who is signed in.
  final Student student;

  /// The methods to show as chips.
  final SignInMethods methods;

  /// Opens Profile details.
  final VoidCallback onTap;

  /// The student's full name, or the email when the name is unknown.
  static String displayName(Student student) {
    final name = '${student.firstName} ${student.lastName}'.trim();
    return name.isEmpty ? student.email : name;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final name = displayName(student);
    return Semantics(
      button: true,
      label: l10n.profileCardLabel(isolate(name), student.email),
      excludeSemantics: true,
      onTap: onTap,
      child: AppCard(
        onTap: onTap,
        child: Row(
          spacing: AppSpacing.s14,
          children: [
            AppInitialsAvatar(
              name: name,
              semanticLabel: l10n.profileAvatarLabel(name),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s4,
                children: [
                  Text(
                    isolate(name),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.navTitle,
                  ),
                  if (student.email.isNotEmpty && student.email != name)
                    Text(
                      ltr(student.email),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.label.copyWith(
                        fontWeight: AppFontWeights.regular,
                        color: context.appColors.textSecondary,
                      ),
                    ),
                  Padding(
                    padding: EdgeInsetsDirectional.only(top: AppSpacing.s2),
                    child: SignInMethodChips(methods: methods),
                  ),
                ],
              ),
            ),
            Icon(
              AppIcons.chevronRight,
              size: AppIconSizes.row,
              color: context.appColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
