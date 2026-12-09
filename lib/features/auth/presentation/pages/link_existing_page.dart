import 'package:apply_uni_app/features/auth/presentation/bloc/link_existing_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/link_form_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Link your existing account (A.23): the student types the email and
/// password of the ApplyUni account the provider should be linked to, for
/// when the provider's email isn't the account's (spec 009, US3, FR-022).
///
/// It reads [LinkExistingCubit] and `ConnectivityCubit` from its route, and
/// `AuthBloc` from above the router. "Link and sign in" stays off until both
/// fields are filled.
class LinkExistingPage extends StatelessWidget {
  /// Creates the page.
  const LinkExistingPage({
    required this.onClose,
    required this.onForgotPassword,
    required this.onCompleteAccount,
    super.key,
  });

  /// Closes the page: back or Cancel, signed out of the provider.
  final VoidCallback onClose;

  /// Opens the password reset with the typed email, in place of this page.
  final ValueChanged<String> onForgotPassword;

  /// Opens Complete your account in place of this page.
  final VoidCallback onCompleteAccount;

  @override
  Widget build(BuildContext context) => LinkFormView(
    cubit: context.read<LinkExistingCubit>(),
    existing: true,
    onClose: onClose,
    onForgotPassword: onForgotPassword,
    onCompleteAccount: onCompleteAccount,
  );
}
