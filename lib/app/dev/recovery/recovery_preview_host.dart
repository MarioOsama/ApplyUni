import 'dart:async';

import 'package:apply_uni_app/app/dev/recovery/recovery_preview_entry.dart';
import 'package:apply_uni_app/app/dev/recovery/recovery_preview_kit.dart';
import 'package:apply_uni_app/app/dev/recovery/recovery_preview_stubs.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/utils/ticker.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/password_reset_success_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/verify_otp_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One Recovery screens entry (spec 004, T049): the real page, in the
/// state [entry] names, over a [RecoveryPreviewKit].
///
/// The host owns every navigation callback. A step forward swaps the page
/// in place; back, Continue and Sign in's links leave the entry. Its own
/// `AuthBloc` hears A.9's Continue, so the app's session never changes.
class RecoveryPreviewHost extends StatefulWidget {
  /// Creates the host for [entry]; the countdowns run on [ticker].
  const RecoveryPreviewHost({
    required this.entry,
    required this.ticker,
    super.key,
  });

  /// The page and state to show.
  final RecoveryPreviewEntry entry;

  /// The countdowns' ticker.
  final Ticker ticker;

  @override
  State<RecoveryPreviewHost> createState() => _RecoveryPreviewHostState();
}

enum _Screen { email, code, newPassword, done, signIn }

class _RecoveryPreviewHostState extends State<RecoveryPreviewHost> {
  // The code the stub is sent; it answers by its own setting.
  static const String _code = '481516';
  static const String _password = 'Preview-pa55 word';

  late final RecoveryPreviewKit _kit;
  late final PasswordRecoveryBloc _recovery;
  late final AuthBloc _auth;
  late final ConnectivityCubit _connectivity;
  late final SignInCubit _signIn;
  late final SocialSignInCubit _social;
  _Screen? _screen;

  @override
  void initState() {
    super.initState();
    final entry = widget.entry;
    _kit = RecoveryPreviewKit(
      ticker: widget.ticker,
      codeReply: entry.codeReply,
    );
    _recovery = _kit.recoveryBloc(entry.mode);
    _auth = _kit.authBloc();
    _connectivity = _kit.connectivityCubit();
    _signIn = _kit.signInCubit();
    _social = _kit.socialSignInCubit();
    unawaited(_prepare());
  }

  @override
  void dispose() {
    unawaited(_recovery.close());
    unawaited(_auth.close());
    unawaited(_connectivity.close());
    unawaited(_signIn.close());
    unawaited(_social.close());
    super.dispose();
  }

  /// Drives the bloc to the entry's state, then shows its page.
  Future<void> _prepare() async {
    final bloc = _recovery;
    Future<void> until(bool Function(PasswordRecoveryState) test) =>
        bloc.stream.firstWhere(test);

    switch (widget.entry) {
      case RecoveryPreviewEntry.ownAccountEmail:
        return _show(_Screen.email);
      case RecoveryPreviewEntry.signInBanner:
        await _signIn.init(
          banner: SignInBanner.passwordUpdated,
          prefillEmail: previewStudent.email,
        );
        return _show(_Screen.signIn);
      case _:
    }

    bloc.add(const PasswordRecoveryEvent.emailSubmitted());
    await until((state) => state.step == RecoveryStep.code);
    if (widget.entry == RecoveryPreviewEntry.codeIdle) {
      return _show(_Screen.code);
    }
    if (widget.entry == RecoveryPreviewEntry.codeResend) {
      // The minute is over at the countdown's next tick.
      _kit.skip(const Duration(minutes: 1));
      return _show(_Screen.code);
    }

    bloc
      ..add(const PasswordRecoveryEvent.codeChanged(_code))
      ..add(const PasswordRecoveryEvent.codeSubmitted());
    switch (widget.entry.codeReply) {
      case PreviewCodeReply.checking:
        await until((state) => state.isBusy);
        return _show(_Screen.code);
      case PreviewCodeReply.invalid ||
          PreviewCodeReply.expired ||
          PreviewCodeReply.tooMany:
        await until((state) => state.error != null);
        return _show(_Screen.code);
      case PreviewCodeReply.accepted:
    }
    await until((state) => state.step == RecoveryStep.newPassword);
    if (widget.entry == RecoveryPreviewEntry.newPassword) {
      return _show(_Screen.newPassword);
    }

    bloc
      ..add(const PasswordRecoveryEvent.newPasswordChanged(_password))
      ..add(const PasswordRecoveryEvent.confirmationChanged(_password))
      ..add(const PasswordRecoveryEvent.newPasswordSubmitted());
    await until((state) => state.step == RecoveryStep.done);
    _show(_Screen.done);
  }

  void _show(_Screen screen) {
    if (mounted) setState(() => _screen = screen);
  }

  // Navigator.pop, not maybePop: A.9 never lets back pop on its own.
  void _leave() {
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final screen = _screen;
    if (screen == null) return const ColoredBox(color: AppColors.white);
    return MultiBlocProvider(
      providers: [
        BlocProvider<PasswordRecoveryBloc>.value(value: _recovery),
        BlocProvider<AuthBloc>.value(value: _auth),
        BlocProvider<ConnectivityCubit>.value(value: _connectivity),
        BlocProvider<SignInCubit>.value(value: _signIn),
        BlocProvider<SocialSignInCubit>.value(value: _social),
      ],
      // A.9's Continue signs in to the entry's own AuthBloc only.
      child: BlocListener<AuthBloc, AuthState>(
        listenWhen: (previous, current) =>
            !previous.isSignedIn && current.isSignedIn,
        listener: (_, _) => _leave(),
        child: KeyedSubtree(key: ValueKey(screen), child: _page(screen)),
      ),
    );
  }

  Widget _page(_Screen screen) => switch (screen) {
    _Screen.email => ForgotPasswordEmailPage(
      onCodeRequested: () => _show(_Screen.code),
      onBack: _leave,
    ),
    _Screen.code => VerifyOtpPage(
      onCodeAccepted: () => _show(_Screen.newPassword),
      onBack: _leave,
    ),
    _Screen.newPassword => ResetPasswordPage(
      onDone: () => _show(_Screen.done),
      onCodeRejected: () => _show(_Screen.code),
      onBack: _leave,
      onSignIn: _leave,
    ),
    _Screen.done => const PasswordResetSuccessPage(),
    _Screen.signIn => SignInPage(
      isRoot: false,
      onBack: _leave,
      onForgotPassword: (_) {},
      onCreateAccount: () {},
      onContinueAsGuest: () {},
      onSocialPending: (_) async {},
    ),
  };
}
