import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/profile_card.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/profile_offline_banner.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/sign_in_method_chips.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Profile details (PR.3, PR.4; FR-035): the initials, then name, email,
/// phone and the sign-in methods, view only. A note and a button lead to
/// Contact us, which is how a detail gets changed.
///
/// It reads [ProfileCubit] from its route and makes no request, so it shows
/// offline too, with PR.7's banner (FR-039). The phone is "—" when this
/// phone doesn't have it (a session saved before spec 009). A long Apple
/// relay email wraps instead of being cut off (PR.4).
class ProfileDetailsPage extends StatelessWidget {
  /// Creates the page. [onBack] leaves it and [onContact] opens Contact us.
  const ProfileDetailsPage({
    required this.onBack,
    required this.onContact,
    super.key,
  });

  /// Leaves the page from the back control.
  final VoidCallback onBack;

  /// Opens Contact us.
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<ProfileCubit>().state;
    return AppScaffold(
      navBar: AppAppBar.back(title: l10n.profileDetailsTitle, onBack: onBack),
      top: state is ProfileReady && state.offline
          ? const ProfileOfflineBanner()
          : null,
      body: switch (state) {
        ProfileReady(:final student, :final methods) => Padding(
          padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.s20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s16,
            children: [
              Center(
                child: AppInitialsAvatar(
                  large: true,
                  name: ProfileCard.displayName(student),
                  semanticLabel: l10n.profileAvatarLabel(
                    ProfileCard.displayName(student),
                  ),
                ),
              ),
              _Details(student: student, methods: methods),
              AppBanner.info(body: l10n.profileDetailsChangeNote),
              AppButton.outline(
                label: l10n.profileDetailsContactButton,
                icon: AppIcons.messageSquareText,
                onPressed: onContact,
              ),
            ],
          ),
        ),
        _ => const SizedBox.shrink(),
      },
    );
  }
}

/// The card with the four details, a hairline between them.
class _Details extends StatelessWidget {
  const _Details({required this.student, required this.methods});

  final Student student;
  final SignInMethods methods;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = '${student.firstName} ${student.lastName}'.trim();
    final phone = student.phoneNumber;
    return AppCard(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.cardPadding,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Field(
            label: l10n.profileDetailsName,
            child: _Value(
              name.isEmpty ? l10n.profileDetailsPhoneUnknown : name,
            ),
          ),
          _Field(
            label: l10n.authEmailLabel,
            divider: true,
            child: _Value(
              student.email.isEmpty
                  ? l10n.profileDetailsPhoneUnknown
                  : ltr(student.email),
            ),
          ),
          _Field(
            label: l10n.signUpPhoneLabel,
            divider: true,
            child: _Value(
              phone == null || phone.isEmpty
                  ? l10n.profileDetailsPhoneUnknown
                  : ltr(phone),
            ),
          ),
          _Field(
            label: l10n.profileDetailsMethods,
            divider: true,
            child: SignInMethodChips(methods: methods),
          ),
        ],
      ),
    );
  }
}

/// A label over its value, with a hairline above when it is not the first.
class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.child,
    this.divider = false,
  });

  final String label;
  final Widget child;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: divider
            ? Border(
                top: BorderSide(
                  color: AppColors.line,
                  width: AppStrokes.hairline,
                ),
              )
            : null,
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.s12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s4,
          children: [
            Text(
              label,
              style: text.caption.copyWith(
                color: context.appColors.textSecondary,
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

/// A detail's value in the row title style; it wraps.
class _Value extends StatelessWidget {
  const _Value(this.value);

  final String value;

  @override
  Widget build(BuildContext context) =>
      Text(value, style: context.appText.bodyStrong);
}
