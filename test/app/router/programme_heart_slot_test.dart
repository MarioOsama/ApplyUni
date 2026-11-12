import 'package:apply_uni_app/app/router/catalogue_slot_builders.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/heart_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/heart_button.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/auth_samples.dart';
import '../../features/catalogue/catalogue_samples.dart';
import '../../helpers/pump_app.dart';

class _MockHeartCubit extends MockCubit<HeartState> implements HeartCubit {}

/// P.1's heart slot (spec 006 US7, T066): the guest gate is the app
/// layer's, decided from the session.
void main() {
  late int made;
  late AuthBloc auth;

  Future<void> pumpHeart(WidgetTester tester, AuthState initial) async {
    made = 0;
    auth = testAuthBloc(initial);
    addTearDown(auth.close);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => MultiBlocProvider(
            providers: [
              BlocProvider<AuthBloc>.value(value: auth),
              // Lazy, as P.1's route provides it: made on the first read.
              BlocProvider<HeartCubit>(
                create: (_) {
                  made++;
                  final cubit = _MockHeartCubit();
                  whenListen(
                    cubit,
                    const Stream<HeartState>.empty(),
                    initialState: const HeartState(enabled: true),
                  );
                  return cubit;
                },
              ),
            ],
            child: Scaffold(
              body: Builder(
                builder: (context) =>
                    programmeHeart(context, CatalogueSamples.programme()),
              ),
            ),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(router);
  }

  testWidgets('a guest gets the guest heart, and no HeartCubit is made: '
      'nothing of a guest reaches Wishlist', (tester) async {
    await pumpHeart(tester, const AuthState.guest());
    final heart = tester.widget<HeartButton>(find.byType(HeartButton));
    expect(heart.onGuestTap, isNotNull);
    expect(heart.onViewSaved, isNull);
    expect(made, 0);
  });

  testWidgets('a signed-in student gets the cubit-driven heart, and the '
      'cubit is made then', (tester) async {
    await pumpHeart(
      tester,
      const AuthState.authenticated(student: sampleStudent),
    );
    final heart = tester.widget<HeartButton>(find.byType(HeartButton));
    expect(heart.onGuestTap, isNull);
    expect(heart.onViewSaved, isNotNull);
    expect(made, 1);
  });

  testWidgets('signing in swaps the guest heart for the real one', (
    tester,
  ) async {
    await pumpHeart(tester, const AuthState.guest());
    expect(made, 0);
    auth.add(AuthEvent.signedIn(sampleSession));
    await tester.pumpAndSettle();
    expect(
      tester.widget<HeartButton>(find.byType(HeartButton)).onGuestTap,
      isNull,
    );
    expect(made, 1);
  });
}
