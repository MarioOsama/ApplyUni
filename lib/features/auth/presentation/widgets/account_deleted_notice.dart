import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Shows "Your account has been deleted." (AD.8) once, over Welcome, when
/// the session says the student just deleted their account (spec 009).
///
/// It takes the notice: once shown it tells the session, so the reason is
/// dropped and a later Welcome opens without it. The session may already say
/// so when Welcome opens (the guard moved the student here), or say so
/// while Welcome is open; both are handled.
class AccountDeletedNotice extends StatefulWidget {
  /// Watches the session above [child], Welcome.
  const AccountDeletedNotice({required this.child, super.key});

  /// Welcome.
  final Widget child;

  @override
  State<AccountDeletedNotice> createState() => _AccountDeletedNoticeState();
}

class _AccountDeletedNoticeState extends State<AccountDeletedNotice> {
  static bool _isDeleted(AuthState state) =>
      state is Unauthenticated && state.reason == UnauthReason.accountDeleted;

  @override
  void initState() {
    super.initState();
    // The messenger needs the page's scaffold below it, so the first frame
    // is built first.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isDeleted(context.read<AuthBloc>().state)) _show();
    });
  }

  void _show() {
    showAppSnackbar(context, message: context.l10n.deleteAccountDone);
    context.read<AuthBloc>().add(const AuthEvent.signInNoticeShown());
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          !_isDeleted(previous) && _isDeleted(current),
      listener: (_, _) => _show(),
      child: widget.child,
    );
  }
}
