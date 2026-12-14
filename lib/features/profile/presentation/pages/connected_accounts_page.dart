import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_provider_name.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/connect_password_sheet.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/connected_account_row.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/connected_account_tile.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/connected_accounts_banner.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/connected_accounts_note.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/connected_label.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Connected accounts (ST.4 to ST.8, spec 009 US9): every way to sign in to
/// the account, "Connected" for the ones the phone knows and Connect for the
/// others.
///
/// - A password account shows Email and password with its email, and Connect
///   on each provider it isn't known to use. Connect opens the provider's
///   sheet, then the password sheet (ST.5), and ends with the toast of ST.6.
/// - A provider-only account gets no Connect, and a note says why (FR-042).
/// - Offline, Connect is disabled under the offline bar (ST.8). The provider's
///   account used by another ApplyUni account is the error bar of ST.7.
/// - Apple's row is only drawn where the phone offers Apple.
///
/// It reads [ConnectedAccountsCubit] and `ConnectivityCubit` from its route
/// and [student] for the account's email. Disconnecting isn't offered.
class ConnectedAccountsPage extends StatefulWidget {
  /// Creates the page for [student]. [onBack] leaves it.
  const ConnectedAccountsPage({
    required this.student,
    required this.onBack,
    super.key,
  });

  /// Who is signed in: the email of the Email and password row.
  final Student student;

  /// Leaves the page from the back control.
  final VoidCallback onBack;

  @override
  State<ConnectedAccountsPage> createState() => _ConnectedAccountsPageState();
}

class _ConnectedAccountsPageState extends State<ConnectedAccountsPage> {
  // The sheet is opened and closed from the state, so a rebuild never opens
  // a second one.
  bool _sheetOpen = false;

  void _onState(BuildContext context, ConnectedAccountsState state) {
    final cubit = context.read<ConnectedAccountsCubit>();
    if (state.sheetOpen && !_sheetOpen) {
      _sheetOpen = true;
      unawaited(
        showConnectPasswordSheet(context, cubit: cubit).whenComplete(() {
          _sheetOpen = false;
          // A sheet closed by the system back is a cancel; after a finished
          // Connect this does nothing.
          if (!cubit.isClosed) unawaited(cubit.cancel());
        }),
      );
    }
    final connected = state.justConnected;
    if (connected != null) {
      showAppSnackbar(
        context,
        message: context.l10n.connectedDone(connected.brandName),
        tone: AppSnackbarTone.done,
      );
      cubit.toastShown();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final online =
        context.watch<ConnectivityCubit>().state.status ==
        ConnectivityStatus.online;
    return BlocConsumer<ConnectedAccountsCubit, ConnectedAccountsState>(
      listener: _onState,
      builder: (context, state) {
        final methods = state.methods;
        final showBanner = methods != null && (!online || state.notice != null);
        return AppScaffold(
          navBar: AppAppBar.back(
            title: l10n.connectedTitle,
            onBack: widget.onBack,
          ),
          top: showBanner
              ? ConnectedAccountsBanner(
                  offline: !online,
                  notice: state.notice,
                  provider: state.provider,
                )
              : null,
          body: methods == null
              ? const SizedBox.shrink()
              : Padding(
                  padding: EdgeInsetsDirectional.only(
                    top: AppSpacing.s16,
                    bottom: AppSpacing.s20,
                  ),
                  child: _Body(
                    state: state,
                    methods: methods,
                    email: widget.student.email,
                    online: online,
                  ),
                ),
        );
      },
    );
  }
}

/// The intro, the card of rows and the notes.
class _Body extends StatelessWidget {
  const _Body({
    required this.state,
    required this.methods,
    required this.email,
    required this.online,
  });

  final ConnectedAccountsState state;
  final SignInMethods methods;
  final String email;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cubit = context.read<ConnectedAccountsCubit>();
    final providers = [
      for (final provider in SocialProvider.values)
        if (state.offered.contains(provider)) provider,
    ];
    final rows = <Widget>[
      if (methods.password)
        ConnectedAccountRow(
          tile: const ConnectedAccountTile(),
          title: l10n.connectedEmailPassword,
          subtitle: email.isEmpty
              ? l10n.profileDetailsPhoneUnknown
              : ltr(email),
          trailing: const ConnectedLabel(),
        ),
      for (final provider in providers)
        _providerRow(
          context,
          provider,
          divider: methods.password || provider != providers.first,
          cubit: cubit,
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        Text(
          l10n.connectedIntro,
          style: context.appText.body.copyWith(color: AppColors.navy),
        ),
        AppCard(
          padding: EdgeInsets.zero,
          child: Column(children: rows),
        ),
        if (!methods.password)
          ConnectedAccountsNote(text: l10n.connectedProviderOnlyNote),
        ConnectedAccountsNote(text: l10n.connectedRemoveNote),
      ],
    );
  }

  Widget _providerRow(
    BuildContext context,
    SocialProvider provider, {
    required bool divider,
    required ConnectedAccountsCubit cubit,
  }) {
    final l10n = context.l10n;
    final known = switch (provider) {
      SocialProvider.google => methods.google,
      SocialProvider.apple => methods.apple,
    };
    final shared = state.emails[provider];
    final hint = provider == SocialProvider.apple
        ? l10n.connectedHintApple
        : l10n.connectedHintGoogle;
    final Widget? trailing;
    if (known) {
      trailing = const ConnectedLabel();
    } else if (!methods.password) {
      // No password to prove a connection with (FR-042).
      trailing = null;
    } else {
      final mine = state.provider == provider;
      trailing = AppProviderButton.compact(
        provider: provider,
        label: l10n.connectedConnect,
        isLoading: state.isBusy && mine,
        busyLabel: l10n.connectedSheetTitle(provider.brandName),
        onPressed: online && !state.isBusy
            ? () => unawaited(cubit.connect(provider))
            : null,
      );
    }
    return ConnectedAccountRow(
      divider: divider,
      tile: ConnectedAccountTile(provider: provider),
      title: provider.brandName,
      subtitle: known && shared != null ? ltr(shared) : hint,
      trailing: trailing,
    );
  }
}
