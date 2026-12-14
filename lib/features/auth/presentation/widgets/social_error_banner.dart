import 'package:apply_uni_app/core/auth/social_provider_name.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_state.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/social_sign_in_status.dart';
import 'package:flutter/widgets.dart';

/// The message a failed Google or Apple sign-in leaves on Welcome, Sign in
/// or Create account (spec 009, research R2).
///
/// - a refusal, a provider that can't be used, a server error or a timeout:
///   "We couldn't sign you in with Apple. Try again, or sign in with your
///   email." (A.21, the error banner);
/// - a student-only refusal asks for email and password;
/// - an email that already signs in with the other provider names it, or
///   says "the method you used before" when this phone can't offer it;
/// - no network, whether found before the tap or when sending (A.22): the
///   navy offline bar, which also stands for the phone being offline.
///
/// Nothing shows otherwise. Screen readers announce it when it appears.
class SocialErrorBanner extends StatelessWidget {
  /// Creates the banner for [status].
  const SocialErrorBanner({required this.status, super.key});

  /// What the screen knows about the sign-in and the network.
  final SocialSignInStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final String message;
    if (status.offline) {
      message = l10n.socialOffline;
    } else if (status.refusal case final refusal?) {
      message = switch (refusal.reason) {
        SocialSignInError.studentsOnly => l10n.socialStudentsOnly,
        SocialSignInError.otherAccountExists => switch (refusal.otherMethod) {
          final method? => l10n.socialOtherMethod(method.brandName),
          null => l10n.socialOtherMethodUnknown,
        },
        SocialSignInError.failed ||
        SocialSignInError.offline => l10n.socialFailed(
          refusal.provider.brandName,
        ),
      };
    } else {
      return const SizedBox.shrink();
    }
    return Semantics(
      liveRegion: true,
      label: message,
      // The label above is the announcement; the banner's own text would
      // be read a second time.
      child: ExcludeSemantics(
        child: status.offline
            ? AppBanner.offline(body: message)
            : AppBanner.error(body: message),
      ),
    );
  }
}
