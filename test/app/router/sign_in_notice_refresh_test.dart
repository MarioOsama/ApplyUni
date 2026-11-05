import 'package:apply_uni_app/app/router/sign_in_notice_refresh.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';

/// Counts how many times it was made, as Sign in's form cubit is.
class _Probe extends StatefulWidget {
  const _Probe(this.made);

  final List<int> made;

  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  @override
  void initState() {
    super.initState();
    widget.made.add(widget.made.length);
  }

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// Sign in's form is made again when a notice arrives while it is open
/// (spec 004 FR-017, FR-019), and only then.
void main() {
  late AuthBloc auth;
  late List<int> made;

  Future<void> pump(WidgetTester tester, AuthState initial) async {
    auth = testAuthBloc(initial);
    addTearDown(auth.close);
    made = [];
    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: auth,
        child: SignInNoticeRefresh(child: _Probe(made)),
      ),
    );
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump();
  }

  testWidgets('a password-reset notice that arrives makes the form again', (
    tester,
  ) async {
    await pump(tester, const AuthState.unauthenticated());
    expect(made, hasLength(1));

    auth.add(const AuthEvent.passwordResetButSignInFailed('a@example.com'));
    await settle(tester);
    expect(made, hasLength(2));

    // Its form takes the notice; leaving it changes nothing.
    auth.add(const AuthEvent.signInNoticeShown());
    await settle(tester);
    expect(auth.state, const AuthState.unauthenticated());
    expect(made, hasLength(2));
  });

  testWidgets('from a guest too; account created is a notice as well', (
    tester,
  ) async {
    await pump(tester, const AuthState.guest());

    auth.add(const AuthEvent.passwordResetButSignInFailed('a@example.com'));
    await settle(tester);
    expect(made, hasLength(2));
    expect(
      SignInNoticeRefresh.hasNotice(
        const AuthState.unauthenticated(reason: UnauthReason.accountCreated),
      ),
      isTrue,
    );
  });

  testWidgets('a notice there when it opened is already in the form', (
    tester,
  ) async {
    await pump(
      tester,
      const AuthState.unauthenticated(
        reason: UnauthReason.passwordReset,
        prefillEmail: 'a@example.com',
      ),
    );
    auth.add(const AuthEvent.signInNoticeShown());
    await settle(tester);

    expect(made, hasLength(1));
  });

  testWidgets('other session changes keep the form', (tester) async {
    await pump(tester, const AuthState.unauthenticated());

    auth.add(const AuthEvent.guestRequested());
    await settle(tester);
    auth.add(AuthEvent.signedIn(sampleSession));
    await settle(tester);

    expect(made, hasLength(1));
    expect(
      SignInNoticeRefresh.hasNotice(
        const AuthState.unauthenticated(reason: UnauthReason.expired),
      ),
      isFalse,
    );
  });
}
