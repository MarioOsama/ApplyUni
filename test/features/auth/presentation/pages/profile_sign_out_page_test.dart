import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/profile_sign_out_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../auth_bloc_setup.dart';
import '../../auth_samples.dart';
import 'auth_page_harness.dart';

AppLocalizations _l10n(Locale locale) =>
    locale.languageCode == 'ar' ? AppLocalizationsAr() : AppLocalizationsEn();

/// The temporary Profile page (T059, A.11) and its sign-out sheet (A.12).
void main() {
  late MockAuthRepository repository;
  late int changePasswords;

  setUp(() {
    repository = quietAuthRepository();
    changePasswords = 0;
  });

  /// The page for [student], over a signed-in bloc and an online
  /// connectivity cubit, as the shell provides them. Made in the test body,
  /// inside its fake-async zone.
  Widget page({
    Student student = sampleStudent,
    Flavor flavor = Flavor.dev,
    bool isRelease = false,
    Widget? documentsEntry,
  }) {
    final auth = testAuthBloc(
      AuthState.authenticated(student: student),
      repository: repository,
    );
    addTearDown(auth.close);
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(),
    );
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>.value(value: auth),
        BlocProvider<ConnectivityCubit>.value(value: connectivity),
      ],
      child: ProfileSignOutPage(
        student: student,
        flavor: flavor,
        errorReporter: MockErrorReporter(),
        onChangePassword: () => changePasswords++,
        documentsEntry: documentsEntry,
        isRelease: isRelease,
      ),
    );
  }

  Finder signOutRow(AppLocalizations l10n) => find.ancestor(
    of: find.text(isolate(l10n.profileSignOut)),
    matching: find.byType(AppListRow),
  );

  Finder changePasswordRow(AppLocalizations l10n) => find.ancestor(
    of: find.text(isolate(l10n.profileChangePassword)),
    matching: find.byType(AppListRow),
  );

  Future<void> openSheet(WidgetTester tester, AppLocalizations l10n) async {
    await tester.tap(signOutRow(l10n));
    await tester.pumpAndSettle();
    expect(find.byType(AppConfirmSheet), findsOneWidget);
  }

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('ProfileSignOutPage (${lang.languageCode})', () {
      testWidgets('PTS 1: no overflow at 360 × 640 × 1.3, with and without '
          'the keyboard inset; the row and the sheet stay on screen', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);
        expect(tester.takeException(), isNull);
        expectVisible(tester, signOutRow(l10n));

        setKeyboard(tester, open: true);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        setKeyboard(tester, open: false);
        await tester.pumpAndSettle();

        await openSheet(tester, l10n);
        expect(tester.takeException(), isNull);
        await tester.ensureVisible(
          find.widgetWithText(AppButton, l10n.signOutCancel),
        );
        await tester.pumpAndSettle();
        expectVisible(
          tester,
          find.widgetWithText(AppButton, l10n.signOutCancel),
        );
      });

      testWidgets('A.11: the title, the note, who is signed in, then Sign '
          'out in Raspberry Deep', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);

        final bar = tester.widget<AppAppBar>(find.byType(AppAppBar));
        expect(bar.title, l10n.tabProfile);
        expect(bar.subtitle, l10n.profileComingSoon);

        final name = '${sampleStudent.firstName} ${sampleStudent.lastName}';
        final identity = tester.widget<AppListRow>(
          find.ancestor(
            of: find.text(isolate(name)),
            matching: find.byType(AppListRow),
          ),
        );
        expect(
          identity.subtitle,
          '${l10n.profileSignedInAs} ${ltr(sampleStudent.email)}',
        );
        expect(identity.leading, isA<AppRowBubbleLeading>());
        expect(identity.onTap, isNull, reason: 'not a control');

        final signOut = tester.widget<AppListRow>(signOutRow(l10n));
        expect(signOut.accent, isTrue);
        expect(
          (signOut.leading as AppRowIconLeading).icon,
          AppIcons.logOut,
          reason: 'mirrored in Arabic by the icon itself',
        );
        expect(
          tester.widget<Text>(find.text(isolate(l10n.profileSignOut))).style,
          isA<TextStyle>().having(
            (s) => s.color,
            'color',
            AppColors.raspberryDeep,
          ),
        );
        expect(
          tester.getTopLeft(find.text(isolate(name))).dy,
          lessThan(tester.getTopLeft(signOutRow(l10n)).dy),
          reason: 'who is signed in reads before Sign out',
        );
      });

      testWidgets('Change password (004): a plain row with a chevron, above '
          'Sign out, that calls the route', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        final row = tester.widget<AppListRow>(changePasswordRow(l10n));
        expect(row.accent, isFalse);
        expect((row.leading as AppRowIconLeading).icon, AppIcons.lock);
        expect(row.trailing, AppRowTrailing.chevron);
        expect(
          tester.getTopLeft(changePasswordRow(l10n)).dy,
          lessThan(tester.getTopLeft(signOutRow(l10n)).dy),
        );
        expectVisible(tester, changePasswordRow(l10n));

        await tester.tap(changePasswordRow(l10n));
        await tester.pump();
        expect(changePasswords, 1);
        expect(find.byType(AppConfirmSheet), findsNothing);
      });

      testWidgets('PTS 3: labelled controls, 48 × 48 targets', (
        tester,
      ) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await expectAccessibleTargets(tester);
        await openSheet(tester, l10n);
        await expectAccessibleTargets(tester);
      });

      testWidgets('Sign out asks first (US6 #1)', (tester) async {
        await pumpAuthPage(tester, page(), locale: lang);
        await openSheet(tester, l10n);

        expect(find.text(l10n.signOutSheetTitle), findsOneWidget);
        expect(find.text(l10n.signOutSheetBody), findsOneWidget);
        expect(
          find.widgetWithText(AppButton, l10n.signOutConfirm),
          findsOneWidget,
        );
        expect(
          find.widgetWithText(AppButton, l10n.signOutCancel),
          findsOneWidget,
        );
        verifyNever(repository.signOut);
      });
    });
  }

  group('documentsEntry (spec 007, D.14)', () {
    const entryKey = Key('documents-entry');
    // A stand-in card: the slot is any widget, and auth knows no more.
    const entry = SizedBox(key: entryKey, height: 56, child: Text('Slot'));

    for (final lang in authLocales) {
      testWidgets('(${lang.languageCode}) sits after the account card and '
          'before Change password and Sign out', (tester) async {
        final l10n = _l10n(lang);
        await pumpAuthPage(
          tester,
          page(documentsEntry: entry),
          locale: lang,
        );
        expect(tester.takeException(), isNull);

        final name = '${sampleStudent.firstName} ${sampleStudent.lastName}';
        final identity = tester.getRect(
          find.ancestor(
            of: find.text(isolate(name)),
            matching: find.byType(AppListCard),
          ),
        );
        final slot = tester.getRect(find.byKey(entryKey));
        final actions = tester.getRect(
          find.ancestor(
            of: find.text(isolate(l10n.profileSignOut)),
            matching: find.byType(AppListCard),
          ),
        );
        expect(slot.top, greaterThanOrEqualTo(identity.bottom));
        expect(slot.bottom, lessThanOrEqualTo(actions.top));
        expect(
          slot.top - identity.bottom,
          closeTo(actions.top - slot.bottom, 0.01),
          reason: 'the same gap above and below the slot',
        );
        expectVisible(tester, find.byKey(entryKey));
        expectVisible(tester, signOutRow(l10n));
      });
    }

    testWidgets('with no identity card it still comes first', (tester) async {
      await pumpAuthPage(
        tester,
        page(student: Student.empty, documentsEntry: entry),
      );
      expect(
        tester.getRect(find.byKey(entryKey)).top,
        lessThan(tester.getRect(changePasswordRow(AppLocalizationsEn())).top),
      );
    });

    testWidgets('absent: the page is as before', (tester) async {
      await pumpAuthPage(tester, page());
      expect(find.byKey(entryKey), findsNothing);
      expect(find.byType(AppListCard), findsNWidgets(2));
    });
  });

  group('the sheet (en)', () {
    final l10n = AppLocalizationsEn();

    testWidgets('Cancel changes nothing (US6 #2)', (tester) async {
      await pumpAuthPage(tester, page());
      await openSheet(tester, l10n);

      await tester.tap(find.widgetWithText(AppButton, l10n.signOutCancel));
      await tester.pumpAndSettle();

      expect(find.byType(AppConfirmSheet), findsNothing);
      expect(find.byType(ProfileSignOutPage), findsOneWidget);
      verifyNever(repository.signOut);
    });

    testWidgets('dismissing it changes nothing (US6 #2)', (tester) async {
      await pumpAuthPage(tester, page());
      await openSheet(tester, l10n);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.byType(AppConfirmSheet), findsNothing);
      verifyNever(repository.signOut);
    });

    testWidgets('confirming signs out (US6 #3)', (tester) async {
      await pumpAuthPage(tester, page());
      await openSheet(tester, l10n);

      await tester.tap(find.widgetWithText(AppButton, l10n.signOutConfirm));
      await tester.pumpAndSettle();

      expect(find.byType(AppConfirmSheet), findsNothing);
      verify(repository.signOut).called(1);
    });
  });

  group('identity', () {
    final l10n = AppLocalizationsEn();

    testWidgets('unreadable details and no email: no identity card', (
      tester,
    ) async {
      await pumpAuthPage(tester, page(student: Student.empty));

      // Change password and Sign out only.
      expect(find.byType(AppListRow), findsNWidgets(2));
      expect(
        tester
            .widgetList<AppListRow>(find.byType(AppListRow))
            .where((row) => row.leading is AppRowBubbleLeading),
        isEmpty,
      );
      expect(signOutRow(l10n), findsOneWidget);
    });

    testWidgets('no name: the email alone', (tester) async {
      const student = Student(
        firstName: '',
        lastName: '',
        email: 'student@example.com',
      );
      await pumpAuthPage(tester, page(student: student));

      final identity = tester.widget<AppListRow>(find.byType(AppListRow).first);
      expect(identity.title, 'student@example.com');
      expect(identity.subtitle, isNull);
    });
  });

  group('test error button (FR-038, moved here from the placeholder)', () {
    testWidgets('shows in a prod debug build, with a 48 × 48 target', (
      tester,
    ) async {
      await pumpAuthPage(tester, page(flavor: Flavor.prod));

      expect(find.byType(TestErrorButton), findsOneWidget);
      final size = tester.getSize(find.byType(TestErrorButton));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(
        tester.getRect(find.byType(TestErrorButton)).top,
        greaterThan(
          tester.getRect(signOutRow(AppLocalizationsEn())).bottom,
        ),
      );
    });

    testWidgets('is hidden in the dev flavor', (tester) async {
      await pumpAuthPage(tester, page());
      expect(find.byType(TestErrorButton), findsNothing);
    });

    testWidgets('is hidden in a prod release build', (tester) async {
      await pumpAuthPage(tester, page(flavor: Flavor.prod, isRelease: true));
      expect(find.byType(TestErrorButton), findsNothing);
    });
  });
}
