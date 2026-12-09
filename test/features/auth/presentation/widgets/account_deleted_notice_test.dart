import 'dart:async';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/social_sign_in_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/welcome_page.dart';
import 'package:apply_uni_app/features/auth/presentation/widgets/account_deleted_notice.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../auth_bloc_setup.dart';
import '../pages/auth_page_harness.dart';
import '../pages/social_page_stub.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

/// The AD.8 toast on Welcome (spec 009, T024): shown once, for a deleted
/// account only.
void main() {
  const deleted = AuthState.unauthenticated(
    reason: UnauthReason.accountDeleted,
  );

  late MockLocaleCubit locale;
  late MockConnectivityCubit connectivity;

  setUp(() {
    locale = MockLocaleCubit();
    whenListen(
      locale,
      const Stream<LocaleState>.empty(),
      initialState: const LocaleState(),
    );
    when(() => locale.setLanguage(any())).thenAnswer((_) async {});
    connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
  });

  setUpAll(() => registerFallbackValue(AppLanguage.en));

  Widget welcome(AuthBloc auth) => MultiBlocProvider(
    providers: [
      BlocProvider<AuthBloc>.value(value: auth),
      BlocProvider<LocaleCubit>.value(value: locale),
      BlocProvider<ConnectivityCubit>.value(value: connectivity),
      BlocProvider<SocialSignInCubit>.value(value: stubSocialCubit()),
    ],
    child: AccountDeletedNotice(
      child: WelcomePage(
        onStart: () {},
        onHaveAccount: () {},
        onSocialPending: (_) async {},
      ),
    ),
  );

  for (final lang in authLocales) {
    final l10n = lookupAppLocalizations(lang);
    group('AccountDeletedNotice (${lang.languageCode})', () {
      testWidgets('shows the toast when the account was deleted, and tells '
          'the session it was shown, so Welcome opens clean next time', (
        tester,
      ) async {
        final auth = testAuthBloc(deleted);
        addTearDown(auth.close);

        await tester.pumpApp(welcome(auth), locale: lang, settle: false);
        await tester.pump();
        await tester.pump();

        expect(find.text(l10n.deleteAccountDone), findsOneWidget);
        expect(auth.state, const AuthState.unauthenticated());

        // A later Welcome (same session) has nothing to say.
        ScaffoldMessenger.of(
          tester.element(find.byType(WelcomePage)),
        ).clearSnackBars();
        await tester.pumpApp(
          welcome(auth),
          locale: lang,
          settle: false,
        );
        await tester.pump();
        await tester.pump();
        expect(find.text(l10n.deleteAccountDone), findsNothing);
      });

      testWidgets('shows nothing for any other state', (tester) async {
        for (final state in [
          const AuthState.unauthenticated(),
          const AuthState.unauthenticated(reason: UnauthReason.signedOut),
          const AuthState.unauthenticated(reason: UnauthReason.expired),
          const AuthState.guest(),
        ]) {
          final auth = testAuthBloc(state);
          addTearDown(auth.close);

          await tester.pumpApp(welcome(auth), locale: lang, settle: false);
          await tester.pump();
          await tester.pump();

          expect(find.text(l10n.deleteAccountDone), findsNothing);
          expect(auth.state, state);
        }
      });

      testWidgets('shows the toast once when the notice arrives while '
          'Welcome is open', (tester) async {
        final auth = _MockAuthBloc();
        final states = StreamController<AuthState>();
        addTearDown(states.close);
        whenListen(
          auth,
          states.stream,
          initialState: const AuthState.unauthenticated(),
        );

        await tester.pumpApp(welcome(auth), locale: lang, settle: false);
        await tester.pump();
        expect(find.text(l10n.deleteAccountDone), findsNothing);

        states.add(deleted);
        await tester.pump();
        await tester.pump();

        expect(find.text(l10n.deleteAccountDone), findsOneWidget);
        verify(
          () => auth.add(const AuthEvent.signInNoticeShown()),
        ).called(1);
      });
    });
  }
}
