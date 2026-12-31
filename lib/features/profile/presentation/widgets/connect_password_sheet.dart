import 'dart:async';

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_provider_name.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/focus_listener.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connect_password_input.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/connected_accounts_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens the connect-password sheet (ST.5) over the whole screen.
///
/// The sheet reads [cubit] (a modal sheet is built outside the route's
/// providers) and `ConnectivityCubit` from [context]. It closes itself when
/// the cubit's Connect ends. Dragging down and the barrier do nothing, so the
/// provider's sign-in can't be left behind by a stray tap: Cancel and the
/// system back do the closing, and neither works while the request runs.
/// The future completes when the sheet has closed, however it closed.
Future<void> showConnectPasswordSheet(
  BuildContext context, {
  required ConnectedAccountsCubit cubit,
}) {
  final connectivity = context.read<ConnectivityCubit>();
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: false,
    enableDrag: false,
    backgroundColor: AppColors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
    ),
    clipBehavior: Clip.antiAlias,
    barrierLabel: context.l10n.actionClose,
    builder: (_) => MultiBlocProvider(
      providers: [
        BlocProvider<ConnectedAccountsCubit>.value(value: cubit),
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
      ],
      child: const ConnectPasswordSheet(),
    ),
  );
}

/// The sheet that asks for the ApplyUni password once before a provider is
/// connected (ST.5): a link bubble beside "Connect Apple", the line under it,
/// the password field, Connect and Cancel.
///
/// A wrong password shows under the field and the sheet stays open (FR-041);
/// after five the button counts down 30 s. While the request runs the field
/// and Cancel are locked and the button shows its spinner. Offline, Connect
/// is disabled with a message. It reads `ConnectedAccountsCubit` and
/// `ConnectivityCubit`.
class ConnectPasswordSheet extends StatefulWidget {
  /// Creates the sheet.
  const ConnectPasswordSheet({super.key});

  @override
  State<ConnectPasswordSheet> createState() => _ConnectPasswordSheetState();
}

class _ConnectPasswordSheetState extends State<ConnectPasswordSheet> {
  final TextEditingController _password = TextEditingController();
  final FocusNode _focus = FocusNode();
  // Kept from initState: the focus callback also runs while the sheet is
  // torn down.
  late final ConnectedAccountsCubit _cubit;
  // The sheet pops itself once: states keep coming after the Connect ends
  // (the toast's), and a second pop would take the page under it.
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ConnectedAccountsCubit>();
    _focus.addFocusListener(
      onLeft: () {
        if (!_cubit.isClosed) _cubit.passwordLeft();
      },
    );
  }

  @override
  void dispose() {
    _password.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onState(BuildContext context, ConnectedAccountsState state) {
    if (!state.sheetOpen) {
      // The Connect ended (connected, or another account's provider): this
      // sheet's own route goes, nothing else. `pop`, not `maybePop`: this
      // state arrives before the rebuild, while the PopScope below still
      // says busy and would refuse (seen on a device, Phase 12).
      if (!_closing && (ModalRoute.of(context)?.isCurrent ?? false)) {
        _closing = true;
        Navigator.of(context).pop();
      }
      return;
    }
    // The cubit cleared the field after a wrong password.
    if (state.password.value.isEmpty && _password.text.isNotEmpty) {
      _password.clear();
    }
    if (state.sheetError == ConnectSheetError.wrongPassword) {
      _focus.requestFocus();
    }
  }

  void _submit() {
    unawaited(_cubit.submit());
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    final online =
        context.watch<ConnectivityCubit>().state.status ==
        ConnectivityStatus.online;
    return BlocConsumer<ConnectedAccountsCubit, ConnectedAccountsState>(
      listener: _onState,
      builder: (context, state) {
        final provider = state.provider ?? SocialProvider.google;
        final busy = state.step == ConnectStep.connecting;
        final wait = state.waitRemaining;
        // Whole seconds, rounded up, so the count never shows 0 while waiting.
        final seconds = wait == null
            ? null
            : (wait.inMilliseconds / Duration.millisecondsPerSecond).ceil();
        final error = switch (state.sheetError) {
          ConnectSheetError.offline => l10n.connectedOffline,
          ConnectSheetError.failed => l10n.connectedFailed(provider.brandName),
          _ => null,
        };
        return PopScope(
          // A request in flight must finish.
          canPop: !busy,
          child: SafeArea(
            top: false,
            // The frame's 34 below Cancel is the home indicator; where the
            // system leaves less, the buttons still keep this much.
            minimum: EdgeInsets.only(bottom: AppSpacing.s20),
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 100),
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom,
              ),
              child: SingleChildScrollView(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.screenMargin,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AppSheetHandle(),
                    SizedBox(height: AppSpacing.s20),
                    Row(
                      spacing: AppSpacing.s12,
                      children: [
                        IconBubble(
                          icon: AppIcons.link2,
                          size: AppSizes.iconBubble,
                          iconSize: AppIconSizes.rowLarge,
                          background: AppColors.blush,
                          iconColor: AppColors.raspberryDeep,
                        ),
                        Expanded(
                          child: Semantics(
                            container: true,
                            header: true,
                            child: Text(
                              l10n.connectedSheetTitle(provider.brandName),
                              style: text.title.copyWith(
                                color: context.appColors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: AppSpacing.s16),
                    Text(
                      provider == SocialProvider.apple
                          ? l10n.connectedSheetBodyApple
                          : l10n.connectedSheetBodyGoogle,
                      style: text.body.copyWith(color: AppColors.navy),
                    ),
                    SizedBox(height: AppSpacing.s16),
                    if (error != null || !online) ...[
                      Semantics(
                        liveRegion: true,
                        child: online
                            ? AppBanner.error(body: error ?? '')
                            : AppBanner.offline(body: l10n.connectedOffline),
                      ),
                      SizedBox(height: AppSpacing.s16),
                    ],
                    AppPasswordField(
                      label: l10n.authPasswordLabel,
                      controller: _password,
                      focusNode: _focus,
                      enabled: !busy,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      errorText:
                          state.sheetError == ConnectSheetError.wrongPassword
                          ? l10n.connectedWrongPassword
                          : state.passwordError ==
                                ConnectPasswordInputError.empty
                          ? l10n.errorPasswordEmpty
                          : null,
                      onChanged: _cubit.passwordChanged,
                      onSubmitted: (_) => _submit(),
                    ),
                    SizedBox(height: AppSpacing.s16),
                    AppButton.primary(
                      label: seconds == null
                          ? l10n.connectedConnect
                          : l10n.signInWaitCountdown(seconds),
                      isLoading: busy,
                      onPressed: online && seconds == null ? _submit : null,
                    ),
                    SizedBox(height: AppSpacing.s10),
                    AppButton.text(
                      label: l10n.actionCancel,
                      onPressed: busy ? null : () => unawaited(_cancel()),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _cancel() async {
    await _cubit.cancel();
  }
}
