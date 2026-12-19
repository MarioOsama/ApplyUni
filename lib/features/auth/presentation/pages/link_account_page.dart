import 'package:apply_uni_app/features/auth/presentation/bloc/link_account_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/link_form_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Link account (A.19, A.20): "You already have an account". A password
/// account has the provider's email, so the student enters its password once
/// to link the provider to it (spec 009, US3).
///
/// It reads [LinkAccountCubit] and `ConnectivityCubit` from its route, and
/// `AuthBloc` from above the router. The wrong-password wait is Sign in's.
class LinkAccountPage extends StatelessWidget {
  /// Creates the page.
  const LinkAccountPage({
    required this.onClose,
    required this.onForgotPassword,
    required this.onCompleteAccount,
    super.key,
  });

  /// Closes the page: back or Cancel, signed out of the provider.
  final VoidCallback onClose;

  /// Opens the password reset with the account's email, in place of this
  /// page.
  final ValueChanged<String> onForgotPassword;

  /// Opens Complete your account in place of this page.
  final VoidCallback onCompleteAccount;

  @override
  Widget build(BuildContext context) => LinkFormView(
    cubit: context.read<LinkAccountCubit>(),
    existing: false,
    onClose: onClose,
    onForgotPassword: onForgotPassword,
    onCompleteAccount: onCompleteAccount,
  );
}
