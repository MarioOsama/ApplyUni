import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/language_switch.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/reveal_above_keyboard.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_fill_scroll.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_switch_line.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_title.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_top_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/sign_in_banner_view.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/sign_in_submit.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/social_error_banner.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/social_sign_in_host.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/social_sign_in_section.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/social_sign_in_status.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';

/// Sign in (A.5, A.10): email, password, "Forgot password?", Continue with
/// Apple and Google (A.16, A.21, A.22), the way to Create account, and
/// "Continue as guest" at the bottom.
///
/// It reads [SignInCubit], `SocialSignInCubit` and `ConnectivityCubit` from
/// its route, and [AuthBloc] and `LocaleCubit` from above the router. On
/// success it reports the session to [AuthBloc]; the router's guard then
/// leaves the screen.
///
/// Navigation is passed in by the route, so the page doesn't depend on the
/// router: [isRoot] picks the language pill (the first screen) or the back
/// control (pushed, contracts/auth-routing.md).
class SignInPage extends StatefulWidget {
  /// Creates the page.
  const SignInPage({
    required this.isRoot,
    required this.onBack,
    required this.onForgotPassword,
    required this.onCreateAccount,
    required this.onContinueAsGuest,
    required this.onSocialPending,
    this.returnTo,
    this.devEntry,
    super.key,
  });

  /// Whether Sign in is the first screen, with nothing to go back to.
  final bool isRoot;

  /// Goes back; used when not [isRoot].
  final VoidCallback onBack;

  /// Opens "Forgot password?" with the email typed so far, which the reset
  /// flow fills in (spec 004 FR-002).
  final ValueChanged<String> onForgotPassword;

  /// Opens Create account in place of Sign in.
  final VoidCallback onCreateAccount;

  /// "Continue as guest" (FR-030).
  final VoidCallback onContinueAsGuest;

  /// Opens the screen a Google or Apple sign-in needs next; completes when
  /// the student is back.
  final Future<void> Function(SocialPendingStep step) onSocialPending;

  /// The location a guest came from, which a provider sign-in keeps until
  /// it ends (`from`).
  final String? returnTo;

  /// The dev build's "Dev tools" entry; null in prod. Signed out, the
  /// guard keeps the student here, so the gallery would be out of reach.
  final WidgetBuilder? devEntry;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> with WidgetsBindingObserver {
  late final TextEditingController _email;
  final TextEditingController _password = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final GlobalKey _submitKey = GlobalKey();
  // The whole fields, labels included; the focus nodes' contexts are only
  // the inputs.
  final GlobalKey _emailKey = GlobalKey();
  final GlobalKey _passwordKey = GlobalKey();

  SignInCubit get _cubit => context.read<SignInCubit>();

  @override
  void initState() {
    super.initState();
    // The cubit fills in a prefill before its first await, so it is here.
    _email = TextEditingController(text: _cubit.state.email.value);
    _emailFocus.addListener(
      () => _onFocusChanged(_emailFocus, SignInField.email),
    );
    _passwordFocus.addListener(
      () => _onFocusChanged(_passwordFocus, SignInField.password),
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

  void _onFocusChanged(FocusNode node, SignInField field) {
    if (node.hasFocus) {
      _revealSubmit();
    } else {
      _cubit.fieldLeft(field);
    }
  }

  // The keyboard opening shrinks the page; keep the button in view too.
  @override
  void didChangeMetrics() => _revealSubmit();

  /// Keeps the button and the focused field above the keyboard while a
  /// field has focus (FR-035).
  void _revealSubmit() {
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
    FocusScope.of(context).unfocus();
    unawaited(_cubit.submit());
  }

  void _onStateChanged(BuildContext context, SignInState state) {
    if (state.error == SignInError.invalidCredentials) _password.clear();
    // A success always carries its session; the guard then routes on.
    if (state.status.isSuccess) {
      if (state.session case final session?) {
        context.read<AuthBloc>().add(AuthEvent.signedIn(session));
      }
    }
  }

  // The controls that leave this screen do nothing while a provider
  // sign-in runs (A.16): a pending one would be dropped.
  VoidCallback _unlessLocked(bool locked, VoidCallback action) =>
      locked ? () {} : action;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final devEntry = widget.devEntry;
    final social = SocialSignInStatus.of(context);
    final locked = social.locksForm;
    return SocialSignInHost(
      onPending: widget.onSocialPending,
      child: BlocConsumer<SignInCubit, SignInState>(
        listenWhen: (previous, current) =>
            previous.error != current.error ||
            previous.status != current.status,
        listener: _onStateChanged,
        builder: (context, state) => PopScope(
          // Leaving mid-request would drop a session the server just made.
          canPop: !state.status.isInProgress && !locked,
          child: AppScaffold(
            background: AppColors.white,
            navBar: widget.isRoot
                ? AuthTopBar.language(
                    languageLabel: LanguageSwitch.label(context),
                    onLanguage: _unlessLocked(
                      locked,
                      () => LanguageSwitch.toggle(context),
                    ),
                  )
                : AuthTopBar.back(
                    onBack: _unlessLocked(locked, widget.onBack),
                  ),
            // The bar says "Connect to sign in" whether the phone is offline
            // or a tap just found it so (A.22).
            top: social.offline ? SocialErrorBanner(status: social) : null,
            scrollable: false,
            body: AuthFillScroll(
              // The auth screens inset 24: the scaffold's 20 plus 4 (A.5).
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.s4,
                end: AppSpacing.s4,
                top: AppSpacing.s24 + AppSpacing.s4,
                bottom: AppSpacing.sectionGap,
              ),
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s14,
                  children: [
                    AuthTitle(
                      title: l10n.signInTitle,
                      subtitle: l10n.signInSubtitle,
                    ),
                    if (state.banner case final banner?)
                      SignInBannerView(banner: banner),
                    if (social.refusal != null)
                      SocialErrorBanner(status: social),
                    AppTextField(
                      key: _emailKey,
                      label: l10n.authEmailLabel,
                      hint: l10n.authEmailHint,
                      controller: _email,
                      focusNode: _emailFocus,
                      enabled: !locked,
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
                      enabled: !locked,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.password],
                      errorText: state.passwordError == null
                          ? null
                          : l10n.errorPasswordEmpty,
                      onChanged: _cubit.passwordChanged,
                      onSubmitted: (_) => _submit(),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: AppTextLink(
                        label: l10n.signInForgotPassword,
                        onTap: locked
                            ? null
                            : () => widget.onForgotPassword(_email.text),
                      ),
                    ),
                    SignInSubmit(
                      key: _submitKey,
                      state: state,
                      onSubmit: locked ? null : _submit,
                    ),
                    SocialSignInSection(
                      returnTo: widget.returnTo,
                      formBusy: state.status.isInProgress,
                    ),
                    if (devEntry != null) devEntry(context),
                    // At the bottom of the screen when the form fits (A.5).
                    const Spacer(),
                    AuthSwitchLine(
                      prompt: l10n.signInNewHere,
                      linkLabel: l10n.signInCreateAccountLink,
                      onTap: state.status.isInProgress || locked
                          ? null
                          : widget.onCreateAccount,
                    ),
                    Center(
                      child: AppButton.text(
                        label: l10n.authContinueAsGuest,
                        expand: false,
                        onPressed: state.status.isInProgress || locked
                            ? null
                            : widget.onContinueAsGuest,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The language the pill switches to, in its own name.

  static String? _emailMessage(EmailInputError? error, AppLocalizations l10n) =>
      switch (error) {
        null => null,
        EmailInputError.empty => l10n.errorEmailEmpty,
        EmailInputError.invalid => l10n.errorEmailInvalid,
        EmailInputError.tooLong => l10n.errorEmailTooLong,
      };
}
