import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Builds Sign in's form afresh when the session gets a notice for it while
/// Sign in is open below another screen.
///
/// go_router keys a page by its path, so going to Sign in from a flow
/// pushed over it keeps the page, and the form cubit made when it first
/// opened: without this the note, the email and a cleared wait would never
/// reach it (spec 004 FR-017, FR-019). [child] must read the notice when
/// its form cubit is created, not when the route was built.
class SignInNoticeRefresh extends StatefulWidget {
  /// Watches the session above [child], Sign in's form and its providers.
  const SignInNoticeRefresh({required this.child, super.key});

  /// Sign in's form and its providers.
  final Widget child;

  /// Whether [state] carries a note for Sign in (and an email to fill in).
  static bool hasNotice(AuthState state) => switch (state) {
    Unauthenticated(
      reason: UnauthReason.accountCreated || UnauthReason.passwordReset,
    ) =>
      true,
    _ => false,
  };

  @override
  State<SignInNoticeRefresh> createState() => _SignInNoticeRefreshState();
}

class _SignInNoticeRefreshState extends State<SignInNoticeRefresh> {
  // A new value drops the form below and makes it again.
  int _generation = 0;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      // Only a notice that arrives while this is open: one there when Sign
      // in opened is already in its form.
      listenWhen: (previous, current) =>
          !SignInNoticeRefresh.hasNotice(previous) &&
          SignInNoticeRefresh.hasNotice(current),
      listener: (_, _) => setState(() => _generation++),
      child: KeyedSubtree(key: ValueKey(_generation), child: widget.child),
    );
  }
}
