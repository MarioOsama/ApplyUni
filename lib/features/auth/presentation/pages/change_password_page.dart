import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/reveal_above_keyboard.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/change_password_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/changed_password_input.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_fill_scroll.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_title.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_top_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/change_password_submit.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/new_password_fields.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';

/// Change password (A.15): the current password, the new one twice, and
/// "Update password"; "Forgot your current password?" starts a reset for
/// the student's own email (FR-027).
///
/// It reads [ChangePasswordCubit] from its route. The three fields sit in
/// one `AutofillGroup`, so a change that worked lets the system offer to
/// save the new password. Navigation is passed in by the route.
class ChangePasswordPage extends StatefulWidget {
  /// Creates the page.
  const ChangePasswordPage({
    required this.onDone,
    required this.onBack,
    required this.onForgotCurrent,
    super.key,
  });

  /// Leaves the page once the password changed; Profile shows the note.
  final VoidCallback onDone;

  /// Leaves the page from the back control.
  final VoidCallback onBack;

  /// Opens the reset for the student's own email.
  final VoidCallback onForgotCurrent;

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage>
    with WidgetsBindingObserver {
  final TextEditingController _current = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _confirmation = TextEditingController();
  final FocusNode _currentFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmationFocus = FocusNode();
  // The whole fields, labels included; a focus node's context is only the
  // input.
  final GlobalKey _currentKey = GlobalKey();
  final GlobalKey _passwordKey = GlobalKey();
  final GlobalKey _confirmationKey = GlobalKey();
  final GlobalKey _submitKey = GlobalKey();

  // Kept from initState: the focus callbacks also run while the page is
  // torn down.
  late final ChangePasswordCubit _cubit;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<ChangePasswordCubit>();
    for (final (node, field) in [
      (_currentFocus, ChangePasswordField.current),
      (_passwordFocus, ChangePasswordField.newPassword),
      (_confirmationFocus, ChangePasswordField.confirmation),
    ]) {
      node.addListener(() => _onFocusChanged(node, field));
    }
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _current.dispose();
    _password.dispose();
    _confirmation.dispose();
    _currentFocus.dispose();
    _passwordFocus.dispose();
    _confirmationFocus.dispose();
    super.dispose();
  }

  void _onFocusChanged(FocusNode node, ChangePasswordField field) {
    if (node.hasFocus) {
      _reveal();
    } else if (!_cubit.isClosed) {
      _cubit.fieldLeft(field);
    }
  }

  // The keyboard opening shrinks the page; keep the button in view too.
  @override
  void didChangeMetrics() => _reveal();

  /// Keeps the focused field and the button above the keyboard (FR-035).
  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final focused = [
        (_currentFocus, _currentKey),
        (_passwordFocus, _passwordKey),
        (_confirmationFocus, _confirmationKey),
      ].where((pair) => pair.$1.hasFocus).firstOrNull;
      final action = _submitKey.currentContext;
      if (focused == null || action == null) return;
      final (node, key) = focused;
      final field = key.currentContext;
      final input = node.context;
      if (field == null || input == null) return;
      revealAboveKeyboard(action: action, field: field, input: input);
    });
  }

  void _submit() {
    // The button is disabled while waiting; "done" on the keyboard isn't.
    if (_cubit.state.isWaiting) return;
    // The cubit marks every field touched before it sends anything; send
    // the student to the first one to fix, or close the keyboard.
    _cubit.submit().ignore();
    final state = _cubit.state;
    if (!state.current.isValid) {
      _currentFocus.requestFocus();
    } else if (!state.newPassword.isValid) {
      _passwordFocus.requestFocus();
    } else if (!state.confirmation.isValid) {
      _confirmationFocus.requestFocus();
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  void _back() {
    // Ignored while a request runs, like system back.
    if (_cubit.state.isBusy) return;
    widget.onBack();
  }

  void _forgotCurrent() {
    // Not while a request runs: its outcome would be dropped.
    if (_cubit.state.isBusy) return;
    widget.onForgotCurrent();
  }

  void _onState(BuildContext context, ChangePasswordState state) {
    if (state.status.isSuccess) {
      // The system offers to save the new password.
      TextInput.finishAutofillContext();
      widget.onDone();
      return;
    }
    switch (state.error) {
      case ChangePasswordError.wrongCurrent:
        // The cubit cleared the field; the new password stays (FR-021).
        _current.clear();
        _currentFocus.requestFocus();
      case ChangePasswordError.passwordRejected:
        _passwordFocus.requestFocus();
      case _:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocConsumer<ChangePasswordCubit, ChangePasswordState>(
      listenWhen: (previous, current) =>
          (current.status.isSuccess && !previous.status.isSuccess) ||
          // A request ended with a field's error.
          (previous.isBusy && !current.isBusy && current.error != null),
      listener: _onState,
      builder: (context, state) => PopScope(
        // Leaving mid-request would drop the change's outcome.
        canPop: !state.isBusy,
        child: AppScaffold(
          background: AppColors.white,
          navBar: AuthTopBar.back(onBack: _back, endLabel: l10n.tabProfile),
          top: const OfflineBanner(),
          scrollable: false,
          body: AuthFillScroll(
            // The auth screens inset 24: the scaffold's 20 plus 4 (A.15).
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.s4,
              end: AppSpacing.s4,
              top: AppSpacing.s24 + AppSpacing.s4,
              bottom: AppSpacing.sectionGap,
            ),
            child: AutofillGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.s18,
                children: [
                  AuthTitle(
                    title: l10n.changePasswordTitle,
                    subtitle: l10n.changePasswordStaySignedIn,
                  ),
                  AppPasswordField(
                    key: _currentKey,
                    label: l10n.currentPasswordLabel,
                    controller: _current,
                    focusNode: _currentFocus,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.password],
                    errorText: state.error == ChangePasswordError.wrongCurrent
                        ? l10n.errorCurrentPasswordWrong
                        : state.currentError == null
                        ? null
                        : l10n.errorPasswordEmpty,
                    onChanged: _cubit.currentChanged,
                    onSubmitted: (_) => _passwordFocus.requestFocus(),
                  ),
                  NewPasswordFields(
                    password: state.newPassword.value,
                    passwordsMatch: state.passwordsMatch,
                    passwordController: _password,
                    confirmationController: _confirmation,
                    passwordFocus: _passwordFocus,
                    confirmationFocus: _confirmationFocus,
                    passwordKey: _passwordKey,
                    confirmationKey: _confirmationKey,
                    confirmationLabel: l10n.confirmNewPasswordLabel,
                    passwordError:
                        state.error == ChangePasswordError.passwordRejected
                        ? l10n.errorFieldRejected
                        : _newPasswordMessage(state.newPasswordError, l10n),
                    confirmationError: NewPasswordFields.confirmationMessage(
                      state.confirmationError,
                      l10n,
                    ),
                    onPasswordChanged: _cubit.newPasswordChanged,
                    onConfirmationChanged: _cubit.confirmationChanged,
                    onSubmit: _submit,
                  ),
                  ChangePasswordSubmit(
                    key: _submitKey,
                    state: state,
                    onSubmit: _submit,
                  ),
                  Center(
                    child: AppTextLink(
                      label: l10n.changePasswordForgotCurrent,
                      onTap: _forgotCurrent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static String? _newPasswordMessage(
    ChangedPasswordInputError? error,
    AppLocalizations l10n,
  ) => switch (error) {
    null => null,
    ChangedPasswordInputError.tooShort => l10n.errorPasswordTooShort,
    ChangedPasswordInputError.weak => l10n.errorPasswordWeak,
    ChangedPasswordInputError.tooLong => l10n.errorPasswordTooLong,
    ChangedPasswordInputError.sameAsCurrent => l10n.errorPasswordSameAsCurrent,
  };
}
