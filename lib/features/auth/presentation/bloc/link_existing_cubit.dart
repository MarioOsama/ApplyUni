import 'package:apply_uni_app/features/auth/domain/entities/pending_social_sign_in.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/link_form_cubit.dart';

export 'link_form_cubit.dart';

/// Link your existing account (A.23): a student whose provider email isn't
/// their account's (Apple's hidden relay address, say) types the account's
/// email and password (spec 009, US3, FR-022).
///
/// The email starts empty and is sent with the password; the server finds
/// the account by it and answers a wrong pair like a wrong password.
class LinkExistingCubit extends LinkFormCubit {
  /// Creates the cubit.
  LinkExistingCubit({
    required super.getPending,
    required super.link,
    required super.signIn,
    required super.discard,
    required super.getAttempts,
    required super.getConnectivity,
    required super.ticker,
    required super.now,
  }) : super(initial: const LinkAccountState(emailLocked: false));

  @override
  LinkAccountState prefilled(
    LinkAccountState base,
    PendingSocialSignIn pending,
  ) => base.copyWith(provider: pending.provider);
}
