import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/account_created_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../auth_bloc_setup.dart';
import '../../auth_samples.dart';
import 'auth_page_harness.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

void main() {
  late AuthBloc auth;

  /// Account created over a new account's session. The bloc is made here,
  /// inside the test's fake-async zone, so its changes reach the page.
  Widget page() {
    auth = testAuthBloc(
      const AuthState.authenticated(
        student: sampleStudent,
        isNewAccount: true,
      ),
    );
    addTearDown(auth.close);
    return BlocProvider<AuthBloc>.value(
      value: auth,
      child: const AccountCreatedPage(),
    );
  }

  Finder startButton(AppLocalizations l10n) => find.ancestor(
    of: find.text(l10n.accountCreatedStart),
    matching: find.byType(AppButton),
  );

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('AccountCreatedPage (${lang.languageCode})', () {
      testWidgets('PTS 1: no overflow at 360 × 640 × 1.3, with and without '
          'the keyboard inset, and the button stays on screen', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);
        expect(tester.takeException(), isNull);
        expectVisible(tester, startButton(l10n));

        // Nothing here takes typing, but a keyboard left up by Create
        // account may still be closing.
        setKeyboard(tester, open: true);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expectVisible(tester, startButton(l10n));
      });

      testWidgets('greets the student by first name and shows the email '
          'isolated LTR, then the three benefits', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        expect(
          find.text(l10n.accountCreatedTitle(isolate(sampleStudent.firstName))),
          findsOneWidget,
        );
        expect(find.text(l10n.accountCreatedBody), findsOneWidget);
        expect(
          find.text(l10n.accountCreatedSignedInAs(ltr(sampleStudent.email))),
          findsOneWidget,
        );
        for (final title in [
          l10n.accountCreatedSaveTitle,
          l10n.accountCreatedApplyTitle,
          l10n.accountCreatedTrackTitle,
        ]) {
          await tester.ensureVisible(find.text(title));
          expect(find.text(title), findsOneWidget);
        }
      });

      testWidgets('"Start exploring" acknowledges the welcome', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await tester.tap(startButton(l10n));
        await tester.pumpAndSettle();

        expect(
          auth.state,
          const AuthState.authenticated(student: sampleStudent),
        );
      });

      testWidgets('there is no back control, and system back stays', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);

        expect(find.bySemanticsLabel(l10n.actionBack), findsNothing);
        final popScope = find.ancestor(
          of: find.byType(AppScaffold),
          matching: find.byWidgetPredicate((w) => w is PopScope),
        );
        expect(tester.widget<PopScope>(popScope).canPop, isFalse);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(AccountCreatedPage), findsOneWidget);
      });

      testWidgets('PTS 3: labelled 48 × 48 controls, read top to bottom', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);

        await expectAccessibleTargets(tester);
        final handle = tester.ensureSemantics();
        final title = find.text(
          l10n.accountCreatedTitle(isolate(sampleStudent.firstName)),
        );
        expect(
          tester.getSemantics(title).flagsCollection.isHeader,
          isTrue,
        );
        handle.dispose();
        final order = [
          title,
          find.text(l10n.accountCreatedBody),
          find.text(l10n.accountCreatedSignedInAs(ltr(sampleStudent.email))),
          find.text(l10n.accountCreatedSaveTitle),
          find.text(l10n.accountCreatedApplyTitle),
          find.text(l10n.accountCreatedTrackTitle),
          startButton(l10n),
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
}
