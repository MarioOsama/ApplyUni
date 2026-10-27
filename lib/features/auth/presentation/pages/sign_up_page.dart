import 'dart:async';

import 'package:apply_uni_app/core/config/app_links.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/utils/reveal_above_keyboard.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_up_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_switch_line.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_title.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/auth_top_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/consent_line.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/pick_country_code.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/sign_up_form_fields.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/sign_up_submit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:formz/formz.dart';

/// Create account (A.3): names, email, phone with its country code and a
/// password, the consent line, and the way to Sign in.
///
/// It reads [SignUpCubit] from its route, and [AuthBloc] and
/// [LocaleCubit] from above the router. On success it reports the session
/// to [AuthBloc], and the guard opens Account created. When the account
/// was created but its sign-in failed, it reports that, waits for the
/// session state to hold the email, then opens Sign in with
/// [onSignIn] (contracts/auth-routing.md).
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
    required this.openLink,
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

  /// Opens a web page in an in-app browser view; false or a throw means it
  /// couldn't be opened.
  final Future<bool> Function(Uri url) openLink;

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

  void _switchLanguage() {
    final locale = context.read<LocaleCubit>();
    unawaited(
      locale.setLanguage(
        locale.state.language == AppLanguage.ar
            ? AppLanguage.en
            : AppLanguage.ar,
      ),
    );
  }

  // Back and Sign in are ignored while a request runs: leaving would drop
  // its outcome.
  void _unlessBusy(VoidCallback action) {
    if (!_cubit.state.status.isInProgress) action();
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
    return BlocListener<AuthBloc, AuthState>(
      listener: (_, auth) => _openSignInWhenReady(auth),
      child: BlocConsumer<SignUpCubit, SignUpState>(
        listenWhen: (previous, current) => previous.status != current.status,
        listener: _onStateChanged,
        builder: (context, state) => PopScope(
          // Leaving mid-request would drop an account the server just made.
          canPop: !state.status.isInProgress,
          child: AppScaffold(
            background: AppColors.white,
            navBar: widget.isRoot
                ? AuthTopBar.language(
                    languageLabel: _otherLanguageName(context),
                    onLanguage: _switchLanguage,
                  )
                : AuthTopBar.back(
                    onBack: () => _unlessBusy(widget.onBack),
                    step: widget.step,
                    total: widget.step == null
                        ? null
                        : SignUpPage.onboardingSteps,
                  ),
            top: const OfflineBanner(),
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
                    SignUpFormFields(
                      state: state,
                      controls: _controls,
                      onCountryCode: state.catalog == null
                          ? null
                          : () => unawaited(_pickCountry()),
                      onSignIn: () => _unlessBusy(widget.onSignIn),
                      onSubmit: _submit,
                    ),
                    SignUpSubmit(
                      key: _submitKey,
                      state: state,
                      onSubmit: _submit,
                    ),
                    ConsentLine(
                      onTerms: () => unawaited(_open(AppLinks.terms)),
                      onPrivacy: () => unawaited(_open(AppLinks.privacyPolicy)),
                      linkFailed: _linkFailed,
                    ),
                    // US8 adds "Not ready? Continue as guest" here.
                    AuthSwitchLine(
                      prompt: l10n.signUpHaveAccount,
                      linkLabel: l10n.signUpSignInLink,
                      onTap: () => _unlessBusy(widget.onSignIn),
                    ),
                    if (devEntry != null) devEntry(context),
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
  static String _otherLanguageName(BuildContext context) =>
      Localizations.localeOf(context).languageCode == AppLanguage.ar.name
      ? context.l10n.languageEnglish
      : context.l10n.languageArabic;
}
