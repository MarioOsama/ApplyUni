import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/guest_account_card.dart';
import 'package:apply_uni_app/app/router/language_picker.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The Profile tab for a guest (G.7; spec 005 US8,
/// contracts/catalogue-routing.md §5): "You're browsing as a guest", the
/// [GuestAccountCard], and the Language setting.
///
/// The card's buttons push Sign in and Create account with the Profile tab
/// as the return location, as the other guest tabs do. The Language row
/// shows the app's language in its own name and opens the language sheet
/// (G.8): a tap on a language switches the app at once and closes the
/// sheet. The student stays a guest. Signed in, Profile is 003/004's page.
class GuestProfilePage extends StatelessWidget {
  /// Creates the page.
  const GuestProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    // The settings cubit follows the app's LocaleCubit and applies the pick
    // (spec 009 T057), as the signed-in Profile tab does.
    return BlocProvider<SettingsCubit>(
      create: (context) =>
          SettingsCubit(localeCubit: context.read<LocaleCubit>()),
      child: const _GuestProfileView(),
    );
  }
}

class _GuestProfileView extends StatelessWidget {
  const _GuestProfileView();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final router = GoRouter.of(context);
    void open(String path) =>
        unawaited(router.push(AppRoutes.withFrom(path, AppTab.profile.path)));
    final language = context.select<SettingsCubit, AppLanguage>(
      (cubit) => cubit.state.language,
    );

    return AppScaffold(
      navBar: AppAppBar.large(
        title: AppTab.profile.label(l10n),
        subtitle: l10n.guestPromptTitle,
      ),
      top: const OfflineBanner(),
      body: Padding(
        padding: EdgeInsetsDirectional.symmetric(vertical: AppSpacing.s20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GuestAccountCard(
              onSignIn: () => open(AppRoutes.signInPath),
              onCreateAccount: () => open(AppRoutes.signUpPath),
            ),
            // The frame's 10 gap plus the label's 10 top padding.
            SizedBox(height: AppSpacing.s20),
            Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.s4,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.settingsTitle,
                  style: text.label.copyWith(
                    fontWeight: AppFontWeights.bold,
                    color: context.appColors.textSecondary,
                  ),
                ),
              ),
            ),
            SizedBox(height: AppSpacing.s10),
            AppListCard(
              rows: [
                AppListRow(
                  title: l10n.languageRowLabel,
                  leading: const AppRowLeading.icon(AppIcons.globe),
                  trailing: AppRowTrailing.value(
                    appLanguageName(context, language),
                  ),
                  onTap: () => unawaited(pickAppLanguage(context)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
