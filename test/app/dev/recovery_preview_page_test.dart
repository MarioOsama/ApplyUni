import 'dart:async';

import 'package:apply_uni_app/app/dev/recovery/recovery_preview_entry.dart';
import 'package:apply_uni_app/app/dev/recovery/recovery_preview_stubs.dart';
import 'package:apply_uni_app/app/dev/recovery_preview_page.dart';
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/password_recovery_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_email_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/password_reset_success_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/reset_password_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/verify_otp_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_ticker.dart';
import 'dev_app_harness.dart';

Finder _row(String title) => find.byWidgetPredicate(
  (widget) => widget is AppListRow && widget.title == title,
  description: 'AppListRow "$title"',
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The dev-only Recovery screens (spec 004, T049): each entry opens its
/// real page in its state, on stubs only. Nothing in the service locator
/// serves the auth stack here, so a page reaching for it would throw, and
/// the app's own `AuthBloc` must stay as it was.
void main() {
  final harness = DevAppHarness();
  late FakeTicker ticker;

  setUp(() {
    harness.setUp();
    ticker = FakeTicker();
  });
  tearDown(harness.tearDown);

  /// Opens the page with the test's ticker over Dev tools' navigator.
  Future<void> openPreview(WidgetTester tester, AppLanguage language) async {
    await harness.pump(tester, language: language);
    // Not awaited: it completes when the page pops.
    unawaited(
      AppRouter.rootNavigatorKey.currentState!.push(
        MaterialPageRoute<void>(
          builder: (_) => RecoveryPreviewPage(ticker: ticker),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(RecoveryPreviewPage), findsOneWidget);
  }

  AuthState appAuth(WidgetTester tester) =>
      tester.element(find.byType(RecoveryPreviewPage)).read<AuthBloc>().state;

  testWidgets('Dev tools links to it', (tester) async {
    final router = await harness.pump(tester);
    router.goNamed(AppRoutes.devTools);
    await tester.pumpAndSettle();
    await _tap(tester, _row('Recovery screens'));
    expect(find.byType(RecoveryPreviewPage), findsOneWidget);
    expect(locationOf(router), AppRoutes.devRecoveryPath);
  });

  test('the auth stack is not in the service locator', () {
    expect(sl.isRegistered<AuthRepository>(), isFalse);
    expect(sl.isRegistered<PasswordRecoveryBloc>(), isFalse);
  });

  for (final language in AppLanguage.values) {
    final l10n = lookupAppLocalizations(Locale(language.name));

    // What shows that each entry opened in its state.
    final expected = <RecoveryPreviewEntry, (Type, String?)>{
      RecoveryPreviewEntry.codeIdle: (VerifyOtpPage, null),
      RecoveryPreviewEntry.codeChecking: (
        VerifyOtpPage,
        l10n.resetCodeChecking,
      ),
      RecoveryPreviewEntry.codeInvalid: (VerifyOtpPage, l10n.resetCodeWrong),
      RecoveryPreviewEntry.codeExpired: (VerifyOtpPage, l10n.resetCodeExpired),
      RecoveryPreviewEntry.codeTooMany: (VerifyOtpPage, l10n.resetCodeTooMany),
      RecoveryPreviewEntry.codeResend: (VerifyOtpPage, null),
      RecoveryPreviewEntry.newPassword: (ResetPasswordPage, null),
      RecoveryPreviewEntry.done: (PasswordResetSuccessPage, null),
      RecoveryPreviewEntry.ownAccountEmail: (ForgotPasswordEmailPage, null),
      RecoveryPreviewEntry.signInBanner: (
        SignInPage,
        l10n.signInPasswordUpdatedBanner,
      ),
    };

    group(language.name, () {
      test('every entry is checked', () {
        expect(expected.keys, RecoveryPreviewEntry.values);
      });

      for (final MapEntry(key: entry, value: (page, text))
          in expected.entries) {
        testWidgets('${entry.title} opens its page in its state, and back '
            'returns here', (tester) async {
          await openPreview(tester, language);
          final checking = entry == RecoveryPreviewEntry.codeChecking;
          if (checking) {
            // The spinner never settles while the check runs.
            await tester.ensureVisible(_row(entry.title));
            await tester.pumpAndSettle();
            await tester.tap(_row(entry.title));
            for (var frame = 0; frame < 10; frame++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
          } else {
            await _tap(tester, _row(entry.title));
          }

          expect(find.byType(page), findsOneWidget);
          expect(tester.takeException(), isNull);
          if (text != null) {
            expect(
              find.textContaining(text, findRichText: true),
              findsWidgets,
            );
          }
          if (checking) {
            // Then the code is refused, and back works again.
            await tester.pump(PreviewAuthRepository.checkingTime);
            await tester.pumpAndSettle();
            expect(find.text(l10n.resetCodeWrong), findsWidgets);
          }
          if (entry == RecoveryPreviewEntry.codeResend) {
            unawaited(ticker.tick());
            await tester.pump(Duration.zero);
            await tester.pump();
            expect(find.text(l10n.resetResendCode), findsOneWidget);
          }
          if (entry == RecoveryPreviewEntry.ownAccountEmail) {
            final field = find.descendant(
              of: find.byType(ForgotPasswordEmailPage),
              matching: find.byType(TextField),
            );
            expect(tester.widget<TextField>(field).enabled, isFalse);
          }

          // A.9 leaves by Continue; the others by back.
          if (entry == RecoveryPreviewEntry.done) {
            await _tap(tester, find.text(l10n.passwordUpdatedContinue));
          } else {
            await _tap(tester, find.bySemanticsLabel(l10n.actionBack));
          }
          expect(find.byType(page), findsNothing);
          expect(find.byType(RecoveryPreviewPage), findsOneWidget);
          expect(appAuth(tester), const AuthState.unauthenticated());
        });
      }
    });
  }

  testWidgets('"Show Password updated" shows the snackbar', (tester) async {
    await openPreview(tester, AppLanguage.en);
    await _tap(tester, _row('Show "Password updated"'));
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l10n.passwordUpdatedSnackbar), findsOneWidget);
  });
}
