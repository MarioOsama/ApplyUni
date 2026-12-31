import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/focus_listener.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/delete_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/confirm_identity_password_body.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/confirm_identity_provider_body.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/delete_account_actions.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/delete_account_offline_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Confirm it's you (AD.3 to AD.7, AD.5b and AD.9, spec 009 US4): the
/// password, or a provider's sign-in, then the deletion itself.
///
/// It reads [DeleteAccountCubit], `ConnectivityCubit` and [AuthBloc] from its
/// route. A deleted account is reported to [AuthBloc], whose guard opens
/// Welcome with the confirmation (AD.8). While the request runs (AD.6) the
/// whole screen is locked: the fields, Cancel, the back control and the
/// system back do nothing, so nothing is sent twice (FR-028).
///
/// Navigation is passed in by the route: [onBack] returns to AD.1, [onCancel]
/// leaves the flow with nothing deleted.
class ConfirmIdentityPage extends StatefulWidget {
  /// Creates the page for the account with [email].
  const ConfirmIdentityPage({
    required this.email,
    required this.onBack,
    required this.onCancel,
    super.key,
  });

  /// The signed-in account's email, shown locked on the password step.
  final String email;

  /// Goes back to Delete account.
  final VoidCallback onBack;

  /// Leaves the flow; nothing is deleted.
  final VoidCallback onCancel;

  @override
  State<ConfirmIdentityPage> createState() => _ConfirmIdentityPageState();
}

class _ConfirmIdentityPageState extends State<ConfirmIdentityPage> {
  late final TextEditingController _email = TextEditingController(
    text: widget.email,
  );
  final TextEditingController _password = TextEditingController();
  final FocusNode _passwordFocus = FocusNode();
  // Kept from initState: the focus callback also runs while the page is torn
  // down.
  late final DeleteAccountCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<DeleteAccountCubit>();
    _passwordFocus.addFocusListener(
      onLeft: () {
        if (!_cubit.isClosed) _cubit.passwordLeft();
      },
    );
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _onState(BuildContext context, DeleteAccountState state) {
    if (state.isDeleted) {
      context.read<AuthBloc>().add(const AuthEvent.accountDeleted());
      return;
    }
    // The cubit cleared the field after a wrong password (AD.4).
    if (state.password.value.isEmpty && _password.text.isNotEmpty) {
      _password.clear();
    }
    if (state.error == DeleteAccountError.wrongPassword) {
      _passwordFocus.requestFocus();
    }
  }

  void _submit() {
    unawaited(_cubit.submitPassword());
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final online =
        context.watch<ConnectivityCubit>().state.status ==
        ConnectivityStatus.online;
    return BlocConsumer<DeleteAccountCubit, DeleteAccountState>(
      listener: _onState,
      builder: (context, state) {
        final locked = state.isBusy || state.isDeleted;
        final passwordStep =
            state.mode != DeleteAccountMode.provider &&
            !(state.mode == DeleteAccountMode.passwordAndApple &&
                state.appleStep);
        final offline = !online || state.error == DeleteAccountError.offline;
        final wait = state.waitRemaining;
        // Whole seconds, rounded up, so the count never shows 0 while waiting.
        final seconds = wait == null
            ? null
            : (wait.inMilliseconds / Duration.millisecondsPerSecond).ceil();
        return PopScope(
          // A request in flight must finish.
          canPop: !locked,
          child: AppScaffold(
            navBar: AppAppBar.back(
              title: l10n.deleteAccountTitle,
              onBack: locked ? null : widget.onBack,
            ),
            top: offline ? const DeleteAccountOfflineBanner() : null,
            actionBar: state.mode == null
                ? null
                : DeleteAccountActions(
                    primaryLabel: passwordStep
                        ? seconds == null
                              ? l10n.deleteAccountButton
                              : l10n.signInWaitCountdown(seconds)
                        : null,
                    onPrimary: online && seconds == null ? _submit : null,
                    isLoading: state.isBusy,
                    busyLabel: l10n.deleteAccountDeleting,
                    secondaryLabel: l10n.actionCancel,
                    onSecondary: locked ? null : widget.onCancel,
                  ),
            body: Padding(
              padding: EdgeInsetsDirectional.only(
                top: AppSpacing.s20,
                bottom: AppSpacing.s12,
              ),
              child: switch (state.mode) {
                null => const SizedBox.shrink(),
                _ when passwordStep => ConfirmIdentityPasswordBody(
                  state: state,
                  emailController: _email,
                  controller: _password,
                  focusNode: _passwordFocus,
                  onChanged: _cubit.passwordChanged,
                  onSubmitted: _submit,
                ),
                _ => ConfirmIdentityProviderBody(
                  state: state,
                  // Set with the mode: Apple for AD.5b, the account's for
                  // AD.5, so never null here.
                  provider: state.provider!,
                  online: online,
                  onContinue: () => unawaited(_cubit.continueWithProvider()),
                ),
              },
            ),
          ),
        );
      },
    );
  }
}
