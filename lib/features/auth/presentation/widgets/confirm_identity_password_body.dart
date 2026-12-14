import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/delete_account_state.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/delete_account_header.dart';
import 'package:flutter/material.dart';

/// Confirm it's you with the password (AD.3, AD.4, AD.6, AD.7): the shield,
/// the account's email, locked, and the password field.
///
/// A wrong password is the field's message (AD.4); a failure is a banner
/// above the fields, with the typed password kept (AD.7). While a request
/// runs the fields are disabled (AD.6).
class ConfirmIdentityPasswordBody extends StatelessWidget {
  /// Creates the body for [state].
  const ConfirmIdentityPasswordBody({
    required this.state,
    required this.emailController,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
    super.key,
  });

  /// The cubit's state.
  final DeleteAccountState state;

  /// Holds the signed-in account's email, shown locked.
  final TextEditingController emailController;

  /// The password field's controller.
  final TextEditingController controller;

  /// The password field's focus node.
  final FocusNode focusNode;

  /// Called with the typed password.
  final ValueChanged<String> onChanged;

  /// Called when the keyboard's "done" is tapped.
  final VoidCallback onSubmitted;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s16,
      children: [
        DeleteAccountHeader(
          icon: AppIcons.shieldCheck,
          title: l10n.deleteAccountConfirmTitle,
          body: l10n.deleteAccountPasswordBody,
        ),
        if (state.error == DeleteAccountError.failed)
          Semantics(
            liveRegion: true,
            child: AppBanner.error(body: l10n.deleteAccountFailed),
          ),
        AppTextField(
          label: l10n.authEmailLabel,
          controller: emailController,
          locked: true,
          autofillHints: const [AutofillHints.email],
        ),
        AppPasswordField(
          label: l10n.authPasswordLabel,
          controller: controller,
          focusNode: focusNode,
          enabled: !state.isBusy,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.password],
          errorText: state.error == DeleteAccountError.wrongPassword
              ? l10n.deleteAccountWrongPassword
              : state.passwordError == null
              ? null
              : l10n.errorPasswordEmpty,
          onChanged: onChanged,
          onSubmitted: (_) => onSubmitted(),
        ),
      ],
    );
  }
}
