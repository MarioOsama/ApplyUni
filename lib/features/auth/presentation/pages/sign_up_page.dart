import 'dart:async';

import 'package:apply_uni_app/core/config/app_links.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/language_switch.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/reveal_above_keyboard.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_title.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_top_bar.dart';

import 'package:apply_uni_app/features/auth/presentation/widgets/sign_up_form_fields.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/sign_up_links.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/sign_up_submit.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/social_error_banner.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/social_sign_in_host.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/social_sign_in_section.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/social_sign_in_status.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';

/// Create account (A.3): names, email, phone with its country code and a
/// password, Sign up with Apple and Google, the consent line, and the way to
/// Sign in.
///
/// It reads [SignUpCubit], `SocialSignInCubit` and `ConnectivityCubit` from
/// its route, and [AuthBloc] and `LocaleCubit` from above the router. On
/// success it reports the session to [AuthBloc], and the guard opens Account
/// created. When the account was created but its sign-in failed, it reports
/// that, waits for the session state to hold the email, then opens Sign in
/// with [onSignIn] (contracts/auth-routing.md). A Google or Apple sign-in of
/// a known student is a plain sign-in: it never opens Account created.
///
/// Navigation and opening web pages are passed in by the route, so the page
/// depends on neither the router nor the platform: [isRoot] picks the
/// language pill or the back control, and [step] shows "3 / 3" when the
/// page continues How it works.
class SignUpPage extends StatefulWidget {
  /// Creates the page.
  const SignUpPage({
    required this.isRoot,
    required this.onBack,
    required this.onSignIn,
    required this.onContinueAsGuest,
    required this.openLink,
    required this.onSocialPending,
    this.returnTo,
    this.step,
    this.devEntry,
    super.key,
  });

  /// The onboarding step count shown in the header ("3 / 3"), or null.
  static const int onboardingSteps = 3;

  /// Whether Create account is the first screen, with nothing to go back
  /// to.
  final bool isRoot;

  /// Goes back; used when not [isRoot].
  final VoidCallback onBack;

  /// Opens Sign in in place of Create account.
  final VoidCallback onSignIn;

  /// "Continue as guest" (FR-030).
  final VoidCallback onContinueAsGuest;

  /// Opens a web page in an in-app browser view; false or a throw means it
  /// couldn't be opened.
  final Future<bool> Function(Uri url) openLink;

  /// Opens the screen a Google or Apple sign-in needs next; completes when
  /// the student is back.
  final Future<void> Function(SocialPendingStep step) onSocialPending;

  /// The location a guest came from, which a provider sign-in keeps until
  /// it ends (`from`).
  final String? returnTo;

  /// The onboarding step to show, or null for none.
  final int? step;

  /// The dev build's "Dev tools" entry; null in prod.
  final WidgetBuilder? devEntry;

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> with WidgetsBindingObserver {
  final SignUpFieldControls _controls = SignUpFieldControls();
  final GlobalKey _submitKey = GlobalKey();
  bool _linkFailed = false;
  // Set once the account exists but its sign-in failed, until Sign in opens.
  bool _awaitingSignIn = false;

  SignUpCubit get _cubit => context.read<SignUpCubit>();

  @override
  void initState() {
    super.initState();
    for (final MapEntry(key: field, value: node) in _controls.focus.entries) {
      node.addListener(() => _onFocusChanged(node, field));
    }
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controls.dispose();
    super.dispose();
  }

  void _onFocusChanged(FocusNode node, SignUpField field) {
    if (node.hasFocus) {
      _reveal();
    } else {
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
      final focused = _controls.focus.entries
          .where((entry) => entry.value.hasFocus)
          .firstOrNull;
      final action = _submitKey.currentContext;
      final field = _controls.keys[focused?.key]?.currentContext;
      final input = focused?.value.context;
      if (action == null || field == null || input == null) return;
      revealAboveKeyboard(action: action, field: field, input: input);
    });
  }

  void _submit() {
    unawaited(_cubit.submit());
    // The submit marks every field touched before its first await, so
    // the state already says which field to fix (FR-008).
    final state = _cubit.state;
    if (state.isFormValid) {
      FocusScope.of(context).unfocus();
    } else {
      _focusFirstInvalid(state);
    }
  }

  void _focusFirstInvalid(SignUpState state) {
    final field = state.firstInvalidField;
    if (field != null) _controls.focus[field]?.requestFocus();
  }

  Future<void> _pickCountry() async {
    final state = _cubit.state;
    final catalog = state.catalog;
    if (catalog == null) return;
    final country = await pickCountryCode(
      context,
      catalog: catalog,
      selected: state.country,
    );
    if (mounted && country != null) _cubit.selectCountry(country);
  }

  Future<void> _open(Uri url) async {
    bool opened;
    try {
      opened = await widget.openLink(url);
    } on Object {
      opened = false;
    }
    // The form keeps its values either way: the page isn't left.
    if (mounted) setState(() => _linkFailed = !opened);
  }

  // Back and Sign in are ignored while a request runs: leaving would drop
  // its outcome. A provider sign-in counts too (A.16).
  void _unlessBusy(VoidCallback action) {
    final social = context.read<SocialSignInCubit>().state;
    if (!_cubit.state.status.isInProgress && !social.locksForm) action();
  }

  void _onStateChanged(BuildContext context, SignUpState state) {
    if (state.status.isFailure &&
        (state.emailTaken || state.serverFieldErrors.isNotEmpty)) {
      _focusFirstInvalid(state);
    }
    if (!state.status.isSuccess) return;
    final auth = context.read<AuthBloc>();
    if (state.session case final session?) {
      // The guard then opens Account created.
      auth.add(AuthEvent.accountCreated(session));
    } else if (state.createdEmail case final email?) {
      // Sign in reads the email and the banner from the session state, so
      // it opens only once the bloc holds them (the event is handled
      // asynchronously).
      _awaitingSignIn = true;
      auth.add(AuthEvent.createdButSignInFailed(email));
      _openSignInWhenReady(auth.state);
    }
  }

  void _openSignInWhenReady(AuthState auth) {
    if (!_awaitingSignIn || !mounted) return;
    if (auth case Unauthenticated(reason: UnauthReason.accountCreated)) {
      _awaitingSignIn = false;
      widget.onSignIn();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final devEntry = widget.devEntry;
    final social = SocialSignInStatus.of(context);
    final locked = social.locksForm;
    return SocialSignInHost(
      onPending: widget.onSocialPending,
      child: BlocListener<AuthBloc, AuthState>(
        listener: (_, auth) => _openSignInWhenReady(auth),
        child: BlocConsumer<SignUpCubit, SignUpState>(
          listenWhen: (previous, current) => previous.status != current.status,
          listener: _onStateChanged,
          builder: (context, state) => PopScope(
            // Leaving mid-request would drop an account the server just made.
            canPop: !state.status.isInProgress && !locked,
            child: AppScaffold(
              background: AppColors.white,
              navBar: widget.isRoot
                  ? AuthTopBar.language(
                      languageLabel: LanguageSwitch.label(context),
                      onLanguage: locked
                          ? () {}
                          : () => LanguageSwitch.toggle(context),
                    )
                  : AuthTopBar.back(
                      onBack: () => _unlessBusy(widget.onBack),
                      step: widget.step,
                      total: widget.step == null
                          ? null
                          : SignUpPage.onboardingSteps,
                    ),
              // A phone with no network is the shared bar's to say; the
              // sign-in's own offline finding (A.22) otherwise.
              top: !social.online
                  ? const OfflineBanner()
                  : social.socialOffline
                  ? SocialErrorBanner(status: social)
                  : null,
              body: Padding(
                // The auth screens inset 24: the scaffold's 20 plus 4 (A.3).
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
                        title: l10n.signUpTitle,
                        subtitle: l10n.signUpSubtitle,
                      ),
                      if (social.refusal != null)
                        SocialErrorBanner(status: social),
                      SignUpFormFields(
                        state: state,
                        controls: _controls,
                        enabled: !locked,
                        onCountryCode: state.catalog == null
                            ? null
                            : () => unawaited(_pickCountry()),
                        onSignIn: () => _unlessBusy(widget.onSignIn),
                        onSubmit: _submit,
                      ),
                      SignUpSubmit(
                        key: _submitKey,
                        state: state,
                        onSubmit: locked ? null : _submit,
                      ),
                      SocialSignInSection(
                        signUp: true,
                        returnTo: widget.returnTo,
                        formBusy: state.status.isInProgress,
                      ),
                      SignUpLinks(
                        onTerms: () => unawaited(_open(AppLinks.terms)),
                        onPrivacy: () =>
                            unawaited(_open(AppLinks.privacyPolicy)),
                        linkFailed: _linkFailed,
                        onContinueAsGuest: () =>
                            _unlessBusy(widget.onContinueAsGuest),
                        onSignIn: () => _unlessBusy(widget.onSignIn),
                      ),
                      if (devEntry != null) devEntry(context),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
