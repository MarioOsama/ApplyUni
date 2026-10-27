import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/require_account.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_samples.dart';
import '../../helpers/pump_app.dart';

/// The location of the screen that needs an account, with a query, as a
/// later spec's return location would carry one.
const _action = '/explore/programme?id=7';

/// `requireAccount` (T064, FR-043).
void main() {
  late GoRouter router;
  late List<bool> answers;

  setUp(() => answers = []);

  /// A screen with a button that asks for an account, and a Sign in
  /// stand-in that shows its location.
  Future<void> pumpScreen(WidgetTester tester, AuthState authState) async {
    router = GoRouter(
      initialLocation: _action,
      routes: [
        GoRoute(
          path: '/explore/programme',
          builder: (context, _) => Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => answers.add(
                  await requireAccount(context, returnTo: _action),
                ),
                child: const Text('Save'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.signInPath,
          builder: (_, state) => Scaffold(body: Text(state.uri.toString())),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(router, authState: authState);
  }

  String top() => router.routerDelegate.state.uri.toString();

  testWidgets('signed in → true, and nothing opens', (tester) async {
    await pumpScreen(
      tester,
      const AuthState.authenticated(student: sampleStudent),
    );

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(answers, [true]);
    expect(top(), _action);
    expect(router.canPop(), isFalse);
  });

  testWidgets('a guest → false, and Sign in is pushed with the return '
      'location; back returns to the screen', (tester) async {
    await pumpScreen(tester, const AuthState.guest());

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(answers, [false]);
    final signIn = AppRoutes.withFrom(AppRoutes.signInPath, _action);
    expect(top(), signIn);
    expect(find.text(signIn), findsOneWidget);

    router.pop();
    await tester.pumpAndSettle();
    expect(top(), _action);
    expect(find.text('Save'), findsOneWidget);
  });
}
