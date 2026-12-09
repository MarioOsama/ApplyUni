import 'dart:async';

import 'package:apply_uni_app/app/dev/dev_token_log.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The prefix of the debug lines that carry a token, so a capture script can
/// find them in `adb logcat` (spec 009 R20).
const String devFirebaseTokenLogPrefix = 'DEV_FIREBASE_ID_TOKEN';

/// The dev-only "Firebase sign-in token" action at `/dev/firebase-token`
/// (spec 009 T010, research R20).
///
/// A Google button, and an Apple one when the phone offers it, run
/// [service]'s sign-in. On success the fresh Firebase ID token is logged at
/// debug level as numbered pieces, one line each:
/// `DEV_FIREBASE_ID_TOKEN <i>/<n> len=<length> <piece>` (see
/// [DevTokenLog.writeToken]; logcat cuts longer lines). The service then
/// signs out of Firebase and Google, so the next run shows the account
/// chooser again. That is how Claude captures the dev server's
/// social replies (T011) without a second app.
///
/// The page itself shows only "Token logged", "Cancelled" or the failure
/// reason, never the token. Dev builds only: nothing prod compiles imports
/// `lib/app/dev/`, so the action cannot ship. English text, because Dev
/// tools is never user-facing (R15 of spec 002).
class FirebaseTokenPage extends StatefulWidget {
  /// Creates the page over [service], writing the token lines to [tokenLog].
  const FirebaseTokenPage({
    required this.service,
    required this.tokenLog,
    super.key,
  });

  /// The provider sign-in, from bootstrap's `DevServices`.
  final SocialAuthService service;

  /// Where the token lines go: the dev-only writer that skips the
  /// Redactor, because a token is JWT-shaped and the Redactor masks it.
  final DevTokenLog tokenLog;

  @override
  State<FirebaseTokenPage> createState() => _FirebaseTokenPageState();
}

class _FirebaseTokenPageState extends State<FirebaseTokenPage> {
  // The provider being signed in, or null when idle.
  SocialProvider? _busy;
  // What the last run ended with; never the token.
  String? _status;

  Future<void> _run(SocialProvider provider) async {
    setState(() {
      _busy = provider;
      _status = null;
    });
    final result = await widget.service.signIn(provider);
    final String status;
    switch (result) {
      case SocialSignedIn(:final idToken):
        widget.tokenLog.writeToken(devFirebaseTokenLogPrefix, idToken);
        // So the next run shows the account chooser again.
        await widget.service.signOut();
        status = 'Token logged';
      case SocialCancelled():
        status = 'Cancelled';
      case SocialFailed(:final reason):
        status = 'Failed: ${reason.name}';
    }
    if (!mounted) return;
    setState(() {
      _busy = null;
      _status = status;
    });
  }

  @override
  Widget build(BuildContext context) {
    final busy = _busy;
    return AppScaffold(
      navBar: AppAppBar.back(
        title: 'Firebase sign-in token',
        onBack: () => _back(context),
      ),
      body: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          vertical: AppSpacing.screenMargin,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Signs in with the provider and logs a fresh Firebase ID token '
              'at debug level, for the capture script. The token is never '
              'shown here.',
              style: context.appText.body,
            ),
            SizedBox(height: AppSpacing.sectionGap),
            for (final provider in widget.service.available) ...[
              AppButton.outline(
                label: _label(provider),
                icon: AppIcons.logIn,
                isLoading: busy == provider,
                onPressed: busy == null
                    ? () => unawaited(_run(provider))
                    : null,
              ),
              SizedBox(height: AppSpacing.s12),
            ],
            if (_status case final status?)
              Semantics(
                liveRegion: true,
                child: Text(status, style: context.appText.heading),
              ),
          ],
        ),
      ),
    );
  }

  static String _label(SocialProvider provider) => switch (provider) {
    SocialProvider.google => 'Get a Google token',
    SocialProvider.apple => 'Get an Apple token',
  };

  void _back(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.homePath);
    }
  }
}
