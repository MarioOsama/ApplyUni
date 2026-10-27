import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/account_created_benefits.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Account created (A.4): the welcome after a new account signs in, with
/// the student's first name and email, what the account is for, and
/// "Start exploring".
///
/// The guard keeps the student here until "Start exploring" (rule 2), so
/// there is no back control and system back does nothing. The button
/// reports `AuthEvent.welcomeAcknowledged`, and the guard then opens
/// Explore, or the screen the student came from (contracts/auth-routing.md).
class AccountCreatedPage extends StatelessWidget {
  /// Creates the page. It reads the student from [AuthBloc].
  const AccountCreatedPage({super.key});

  @override
  Widget build(BuildContext context) {
    final student = context.select<AuthBloc, Student?>(
      (bloc) => switch (bloc.state) {
        Authenticated(:final student) => student,
        _ => null,
      },
    );
    // Only while the guard leaves for Sign in, if the session ends here.
    if (student == null) return const ColoredBox(color: AppColors.white);

    final l10n = context.l10n;
    final text = context.appText;
    final colors = context.appColors;
    return PopScope(
      canPop: false,
      child: AppScaffold(
        background: AppColors.white,
        actionBar: AppActionBar.primary(
          label: l10n.accountCreatedStart,
          onPressed: () => context.read<AuthBloc>().add(
            const AuthEvent.welcomeAcknowledged(),
          ),
        ),
        body: Padding(
          // A.4 starts 56 under the status bar and insets 24: the
          // scaffold's 20 plus 4.
          padding: EdgeInsetsDirectional.only(
            start: AppSpacing.s4,
            end: AppSpacing.s4,
            top: AppSpacing.s24 + AppSpacing.s24 + AppSpacing.s8,
            bottom: AppSpacing.sectionGap,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.s16,
            children: [
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: _SuccessBubble(),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s6,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.accountCreatedTitle(isolate(student.firstName)),
                      style: text.hero.copyWith(color: colors.textPrimary),
                    ),
                  ),
                  Text(
                    l10n.accountCreatedBody,
                    style: text.body.copyWith(color: AppColors.navy),
                  ),
                ],
              ),
              Row(
                spacing: AppSpacing.s8,
                children: [
                  Icon(
                    AppIcons.mail,
                    size: AppIconSizes.inlineSmall,
                    color: AppColors.navy,
                  ),
                  Expanded(
                    child: Text(
                      l10n.accountCreatedSignedInAs(ltr(student.email)),
                      style: text.bodyNote.copyWith(color: AppColors.navy),
                    ),
                  ),
                ],
              ),
              const AccountCreatedBenefits(),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 72 Raspberry circle with a white check. Decorative: the title says
/// the same.
class _SuccessBubble extends StatelessWidget {
  const _SuccessBubble();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: AppSizes.successBubble,
        height: AppSizes.successBubble,
        decoration: const BoxDecoration(
          color: AppColors.raspberry,
          shape: BoxShape.circle,
        ),
        child: Icon(
          AppIcons.check,
          size: AppIconSizes.empty,
          color: AppColors.white,
        ),
      ),
    );
  }
}
