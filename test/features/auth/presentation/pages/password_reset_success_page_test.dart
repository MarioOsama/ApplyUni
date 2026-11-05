import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/password_reset_success_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_bloc_setup.dart';
import '../../auth_samples.dart';
import '../../recovery_test_setup.dart';
import 'auth_page_harness.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

/// Password updated (A.9, T034): PTS 1 and 3, and Continue or back hand
/// the session to `AuthBloc` (FR-018).
void main() {
  const password = 'Pa55 word!';
  late FakeRecovery recovery;
  late PasswordRecoveryBloc bloc;
  late AuthBloc auth;

  setUp(() => recovery = FakeRecovery());

  /// A.9 over a bloc whose reset just signed the student in.
  Future<void> pumpPage(WidgetTester tester, Locale locale) async {
    bloc = recovery.bloc(RecoveryMode.public, 'student@example.com')
      ..add(const PasswordRecoveryEvent.emailSubmitted());
    addTearDown(bloc.close);
    await tester.pump();
    bloc.add(const PasswordRecoveryEvent.codeChanged('481516'));
    await tester.pump();
    await tester.pump();
    bloc
      ..add(const PasswordRecoveryEvent.newPasswordChanged(password))
      ..add(const PasswordRecoveryEvent.confirmationChanged(password))
      ..add(const PasswordRecoveryEvent.newPasswordSubmitted());
    await tester.pump();
    await tester.pump();
    expect(bloc.state.step, RecoveryStep.done);
    auth = testAuthBloc(const AuthState.unauthenticated());
    addTearDown(auth.close);
    await pumpAuthPage(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<PasswordRecoveryBloc>.value(value: bloc),
        ],
        child: const PasswordResetSuccessPage(),
      ),
      locale: locale,
    );
  }

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('PasswordResetSuccessPage (${lang.languageCode})', () {
      testWidgets('PTS 1: the title, the note and the email, with no '
          'overflow at 360 × 640 × 1.3', (tester) async {
        await pumpPage(tester, lang);

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.passwordUpdatedTitle), findsOneWidget);
        expect(find.text(l10n.passwordUpdatedBody), findsOneWidget);
        expect(
          find.text(
            l10n.passwordUpdatedSignedInAs(ltr(sampleSession.student.email)),
          ),
          findsOneWidget,
        );
      });

      for (final (name, leave)
          in <(String, Future<void> Function(WidgetTester))>[
            (
              'Continue',
              (tester) => tester.tap(find.text(l10n.passwordUpdatedContinue)),
            ),
            ('system back', (tester) => tester.binding.handlePopRoute()),
          ]) {
        testWidgets('$name hands the session to AuthBloc and drops the flow '
            '(FR-018)', (tester) async {
          await pumpPage(tester, lang);
          expect(auth.state, const AuthState.unauthenticated());

          await leave(tester);
          await tester.pumpAndSettle();

          expect(auth.state, isA<Authenticated>());
          expect(auth.state.student, sampleSession.student);
          expect(bloc.state.session, isNull);
          expect(bloc.state.step, RecoveryStep.email);
          // Still drawn, with the email read when it opened, until the
          // guard leaves.
          expect(find.text(l10n.passwordUpdatedTitle), findsOneWidget);
        });
      }

      testWidgets('two taps on Continue sign in once', (tester) async {
        await pumpPage(tester, lang);
        final states = <AuthState>[];
        final sub = auth.stream.listen(states.add);
        addTearDown(sub.cancel);

        await tester.tap(find.text(l10n.passwordUpdatedContinue));
        await tester.tap(find.text(l10n.passwordUpdatedContinue));
        await tester.pumpAndSettle();

        expect(states.whereType<Authenticated>(), hasLength(1));
      });

      testWidgets('PTS 3: labelled 48 × 48 controls, read top to bottom', (
        tester,
      ) async {
        await pumpPage(tester, lang);

        await expectAccessibleTargets(tester);
        final order = [
          find.text(l10n.passwordUpdatedTitle),
          find.text(l10n.passwordUpdatedBody),
          find.textContaining(sampleSession.student.email),
          find.byType(AppButton),
        ];
        for (var i = 1; i < order.length; i++) {
          expect(
            tester.getRect(order[i - 1]).top,
            lessThan(tester.getRect(order[i]).top),
            reason: 'item $i',
          );
        }
      });
    });
  }

  testWidgets('without a session (a cold link) it draws nothing until the '
      'guard moves on', (tester) async {
    final empty = recovery.bloc(RecoveryMode.public, null);
    addTearDown(empty.close);
    await pumpAuthPage(
      tester,
      BlocProvider<PasswordRecoveryBloc>.value(
        value: empty,
        child: const PasswordResetSuccessPage(),
      ),
    );
    expect(find.text(AppLocalizationsEn().passwordUpdatedTitle), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
