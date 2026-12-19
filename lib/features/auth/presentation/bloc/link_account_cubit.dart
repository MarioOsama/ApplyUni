import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/email_input.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_form_cubit.dart';

export 'link_form_cubit.dart';

/// Link account (A.19, A.20): the server said a password account has the
/// provider's email, so the student enters that account's password once
/// (spec 009, US3).
///
/// The account's email is the one the server named, shown locked. Linking
/// sends only the password.
class LinkAccountCubit extends LinkFormCubit {
  /// Creates the cubit.
  LinkAccountCubit({
    required super.getPending,
    required super.link,
    required super.signIn,
    required super.discard,
    required super.getAttempts,
    required super.getConnectivity,
    required super.ticker,
    required super.now,
  }) : super(initial: const LinkAccountState());

  @override
  LinkAccountState prefilled(
    LinkAccountState base,
    PendingSocialSignIn pending,
  ) {
    final outcome = pending.outcome;
    return base.copyWith(
      provider: pending.provider,
      email: outcome is PendingNeedsLink
          ? EmailInput.pure(outcome.email)
          : base.email,
    );
  }
}
