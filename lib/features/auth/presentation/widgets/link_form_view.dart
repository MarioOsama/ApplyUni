import 'dart:async';

import 'package:apply_uni_app/core/auth/social_provider_name.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/reveal_above_keyboard.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_form_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_fill_scroll.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_title.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_top_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/link_submit.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The body of Link account (A.19, A.20) and Link your existing account
/// (A.23): the two logos, the title, the email (locked on the first, typed on
/// the second), the password, "Forgot password?", the button and Cancel.
///
/// It reads [AuthBloc] and `ConnectivityCubit` from its route, and the form's
/// cubit from [cubit]. A linked account is reported to [AuthBloc] as a
/// sign-in, and the guard opens the return location.
///
/// Navigation is passed in by the route, so the page depends on no router.
/// Back, the system back and Cancel sign out of the provider and close the
/// page, and are ignored while a request or the provider's sheet is open.
class LinkFormView extends StatefulWidget {
  /// Creates the view of [cubit]. [existing] is true for Link your existing
  /// account.
  const LinkFormView({
    required this.cubit,
    required this.existing,
    required this.onClose,
    required this.onForgotPassword,
    required this.onCompleteAccount,
    super.key,
  });

  /// The form's cubit.
  final LinkFormCubit cubit;

  /// Whether this is A.23: its own title and body.
  final bool existing;

  /// Closes the page: back or Cancel, signed out of the provider.
  final VoidCallback onClose;

  /// Opens the password reset with the email, in place of this page. The
  /// pending sign-in is dropped by then.
  final ValueChanged<String> onForgotPassword;

  /// Opens Complete your account in place of this page: after the token
  /// expired, the provider turned out to have no account.
  final VoidCallback onCompleteAccount;

  @override
  State<LinkFormView> createState() => _LinkFormViewState();
}

class _LinkFormViewState extends State<LinkFormView>
    with WidgetsBindingObserver {
  late final TextEditingController _email;
  final TextEditingController _password = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final GlobalKey _submitKey = GlobalKey();
  // The whole fields, labels included; the focus nodes' contexts are only
  // the inputs.
  final GlobalKey _emailKey = GlobalKey();
  final GlobalKey _passwordKey = GlobalKey();

  LinkFormCubit get _cubit => widget.cubit;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController(text: _cubit.state.email.value);
    _emailFocus.addListener(() => _onFocus(_emailFocus, LinkField.email));
    _passwordFocus.addListener(
      () => _onFocus(_passwordFocus, LinkField.password),
    );
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _email.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _onFocus(FocusNode node, LinkField field) {
    if (node.hasFocus) {
      _reveal();
    } else {
      _cubit.fieldLeft(field);
    }
  }

  // The keyboard opening shrinks the page; keep the button in view too.
  @override
  void didChangeMetrics() => _reveal();

  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final (field, input) = _emailFocus.hasFocus
          ? (_emailKey, _emailFocus)
          : _passwordFocus.hasFocus
          ? (_passwordKey, _passwordFocus)
          : (null, null);
      final action = _submitKey.currentContext;
      final fieldContext = field?.currentContext;
      final inputContext = input?.context;
      if (action == null || fieldContext == null || inputContext == null) {
        return;
      }
      revealAboveKeyboard(
        action: action,
        field: fieldContext,
        input: inputContext,
      );
    });
  }

  void _submit() {
    unawaited(_cubit.submit());
    // The send marks the fields touched before its first await, so the state
    // already says whether the email needs a fix.
    final state = _cubit.state;
    if (!state.emailLocked && state.emailError != null) {
      _emailFocus.requestFocus();
    } else {
      FocusScope.of(context).unfocus();
    }
  }

  // The cubit's text is the truth: a cleared password (after a wrong one)
  // or a replaced email (another provider account) shows in the fields.
  void _syncFields(BuildContext context, LinkAccountState state) {
    if (state.password.value.isEmpty && _password.text.isNotEmpty) {
      _password.clear();
    }
    if (_email.text != state.email.value) _email.text = state.email.value;
  }

  void _onExit(BuildContext context, LinkAccountState state) {
    switch (state.exit) {
      case LinkExit.signedIn:
        if (state.session case final session?) {
          context.read<AuthBloc>().add(AuthEvent.signedIn(session));
        }
      case LinkExit.completeAccount:
        widget.onCompleteAccount();
      case LinkExit.forgotPassword:
        widget.onForgotPassword(state.email.value);
      case LinkExit.left:
        widget.onClose();
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final online =
        context.watch<ConnectivityCubit>().state.status ==
        ConnectivityStatus.online;
    return MultiBlocListener(
      listeners: [
        BlocListener<LinkFormCubit, LinkAccountState>(
          bloc: _cubit,
          listener: _syncFields,
        ),
        BlocListener<LinkFormCubit, LinkAccountState>(
          bloc: _cubit,
          listenWhen: (previous, current) =>
              previous.exit != current.exit && current.exit != null,
          listener: _onExit,
        ),
      ],
      child: BlocBuilder<LinkFormCubit, LinkAccountState>(
        bloc: _cubit,
        builder: (context, state) {
          final busy = state.isBusy;
          final done = state.exit != null;
          // After a result, controls stay off while the page hands over.
          final idle = !busy && !done;
          final brand = state.provider.brandName;
          return PopScope(
            // Back signs out of the provider first (FR-016); a request in
            // flight must finish.
            canPop: false,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && idle) unawaited(_cubit.leave());
            },
            child: AppScaffold(
              background: AppColors.white,
              navBar: AuthTopBar.back(
                onBack: () {
                  if (idle) unawaited(_cubit.leave());
                },
              ),
              top: online ? null : const OfflineBanner(),
              scrollable: false,
              body: AuthFillScroll(
                padding: EdgeInsetsDirectional.only(
                  start: AppSpacing.s4,
                  end: AppSpacing.s4,
                  top: AppSpacing.s20,
                  bottom: AppSpacing.sectionGap,
                ),
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: AppSpacing.s14,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AppProviderLinkLogos(
                          provider: state.provider,
                          label: l10n.linkAccountLogosLabel(brand),
                        ),
                      ),
                      AuthTitle(
                        title: widget.existing
                            ? l10n.linkExistingTitle
                            : l10n.linkAccountTitle,
                        subtitle: widget.existing
                            ? l10n.linkExistingBody(brand)
                            : l10n.linkAccountBody(brand),
                      ),
                      AppTextField(
                        key: _emailKey,
                        label: l10n.authEmailLabel,
                        hint: state.emailLocked ? null : l10n.authEmailHint,
                        controller: _email,
                        focusNode: _emailFocus,
                        locked: state.emailLocked,
                        // A locked value stays readable, not faded.
                        enabled: idle || state.emailLocked,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.email],
                        errorText: _emailMessage(state.emailError, l10n),
                        onChanged: _cubit.emailChanged,
                      ),
                      AppPasswordField(
                        key: _passwordKey,
                        label: l10n.authPasswordLabel,
                        controller: _password,
                        focusNode: _passwordFocus,
                        enabled: idle,
                        textInputAction: TextInputAction.done,
                        autofillHints: const [AutofillHints.password],
                        errorText: state.wrongPassword
                            ? l10n.linkAccountWrongPassword
                            : null,
                        onChanged: _cubit.passwordChanged,
                        onSubmitted: (_) => _submit(),
                      ),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: AppTextLink(
                          label: l10n.signInForgotPassword,
                          onTap: idle
                              ? () => unawaited(_cubit.forgotPassword())
                              : null,
                        ),
                      ),
                      LinkSubmit(
                        key: _submitKey,
                        state: state,
                        // A phone with no network can't send it (A.22's
                        // rule): the bar above says so.
                        onSubmit: idle && online ? _submit : null,
                        onContinueWithProvider: idle && online
                            ? () => unawaited(_cubit.continueWithProvider())
                            : null,
                      ),
                      const Spacer(),
                      Center(
                        child: AppButton.text(
                          label: l10n.actionCancel,
                          expand: false,
                          onPressed: idle
                              ? () => unawaited(_cubit.leave())
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static String? _emailMessage(EmailInputError? error, AppLocalizations l10n) =>
      switch (error) {
        null => null,
        EmailInputError.empty => l10n.errorEmailEmpty,
        EmailInputError.invalid => l10n.errorEmailInvalid,
        EmailInputError.tooLong => l10n.errorEmailTooLong,
      };
}
