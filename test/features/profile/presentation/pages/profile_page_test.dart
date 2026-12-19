// The signed-in Profile tab (spec 009 T049, PR.1, PR.2, PR.7, ST.1) against
// the page test standard: en and ar at 360 x 640 and text scale 1.3, long
// values, every state the frames draw, labelled 48 x 48 targets. The
// settings sections are passed in as builders, as the app layer does, and
// here they are small stand-ins; the real ones are tested in
// `settings_sections_test.dart` and composed in `tab_root_page_test.dart`.
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_page.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/profile_card.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/profile_offline_banner.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/mocks.dart';
import '../../../auth/auth_samples.dart';
import '../../../auth/presentation/pages/auth_page_harness.dart';

class _MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

final Student _relay = Student(
  firstName: 'N'.padRight(30, 'a'),
  lastName: 'S'.padRight(30, 'b'),
  email: '${'x'.padRight(40, 'k')}@privaterelay.appleid.com',
  userId: 'u2',
  hasPassword: false,
);

void main() {
  late int details;
  Student? builtFor;
  SignInMethods? builtWith;

  setUp(() {
    details = 0;
    builtFor = null;
    builtWith = null;
  });

  Widget page(
    ProfileState state, {
    Flavor flavor = Flavor.dev,
    bool isRelease = false,
    bool crashTestBuild = false,
  }) {
    final cubit = _MockProfileCubit();
    whenListen(cubit, const Stream<ProfileState>.empty(), initialState: state);
    return BlocProvider<ProfileCubit>.value(
      value: cubit,
      child: ProfilePage(
        flavor: flavor,
        errorReporter: MockErrorReporter(),
        isRelease: isRelease,
        crashTestBuild: crashTestBuild,
        onOpenDetails: () => details++,
        sectionsBuilder: (context, student, methods) {
          builtFor = student;
          builtWith = methods;
          return [
            for (var i = 0; i < 6; i++)
              AppListCard(
                rows: [
                  AppListRow(
                    title: 'Section $i',
                    leading: AppRowLeading.none,
                    trailing: AppRowTrailing.chevron,
                    onTap: () {},
                  ),
                ],
              ),
          ];
        },
      ),
    );
  }

  ProfileState ready(
    Student student,
    SignInMethods methods, {
    bool offline = false,
  }) => ProfileState.ready(
    student: student,
    methods: methods,
    offline: offline,
  );

  for (final lang in authLocales) {
    final l10n = _l10n(lang);
    group('ProfilePage (${lang.languageCode})', () {
      testWidgets('PR.1: the title, the card, then the sections; no overflow '
          'at 360 × 640 × 1.3 (PTS 1)', (tester) async {
        await pumpAuthPage(
          tester,
          page(ready(sampleStudent, const SignInMethods(google: true))),
          locale: lang,
        );

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.tabProfile), findsOneWidget);
        expect(find.byType(ProfileCard), findsOneWidget);
        expect(find.text(isolate('Section 0')), findsOneWidget);
        expect(
          tester.getTopLeft(find.byType(ProfileCard)).dy,
          lessThan(tester.getTopLeft(find.text(isolate('Section 0'))).dy),
        );
        // The old "coming soon" line is gone.
        expect(
          find.text('Full account settings are coming soon.'),
          findsNothing,
        );
        expect(find.byType(ProfileOfflineBanner), findsNothing);
      });

      testWidgets('the sections get the student and the known methods', (
        tester,
      ) async {
        await pumpAuthPage(
          tester,
          page(ready(sampleStudent, const SignInMethods(google: true))),
          locale: lang,
        );

        expect(builtFor, sampleStudent);
        expect(builtWith, const SignInMethods(google: true));
      });

      testWidgets('a provider-only account with a long relay email stays '
          'inside the screen (PTS 2)', (tester) async {
        await pumpAuthPage(
          tester,
          page(
            ready(_relay, const SignInMethods(password: false, apple: true)),
          ),
          locale: lang,
        );

        expect(tester.takeException(), isNull);
        expect(find.text('Apple'), findsOneWidget);
        expect(find.text(l10n.authPasswordLabel), findsNothing);
      });

      testWidgets('the card opens Profile details', (tester) async {
        await pumpAuthPage(
          tester,
          page(ready(sampleStudent, const SignInMethods())),
          locale: lang,
        );

        await tester.tap(find.byType(ProfileCard));
        expect(details, 1);
      });

      testWidgets('PR.7: offline shows the saved-details banner and the '
          'card', (tester) async {
        await pumpAuthPage(
          tester,
          page(ready(sampleStudent, const SignInMethods(), offline: true)),
          locale: lang,
        );

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.profileOfflineBanner), findsOneWidget);
        expect(find.byType(ProfileCard), findsOneWidget);
      });

      testWidgets('there is no skeleton or error: loading and no session '
          'show only the title (FR-033)', (tester) async {
        for (final state in [
          const ProfileState.loading(),
          const ProfileState.noSession(),
        ]) {
          await pumpAuthPage(tester, page(state), locale: lang);

          expect(tester.takeException(), isNull);
          expect(find.text(l10n.tabProfile), findsOneWidget);
          expect(find.byType(ProfileCard), findsNothing);
          expect(find.byType(AppSkeletonCard), findsNothing);
          expect(find.byType(AppErrorState), findsNothing);
          expect(builtFor, isNull);
        }
      });

      testWidgets('PTS 3: labelled controls, 48 × 48 targets', (tester) async {
        await pumpAuthPage(
          tester,
          page(ready(sampleStudent, const SignInMethods(google: true))),
          locale: lang,
        );

        await expectAccessibleTargets(tester);
      });
    });
  }

  group('test error button (FR-038, spec 001)', () {
    testWidgets('shows in a prod debug build, with a 48 × 48 target, after '
        'the sections', (tester) async {
      await pumpAuthPage(
        tester,
        page(ready(sampleStudent, const SignInMethods()), flavor: Flavor.prod),
      );

      final button = find.byType(TestErrorButton);
      expect(button, findsOneWidget);
      expect(
        tester.getSize(button).height,
        greaterThanOrEqualTo(AppSizes.minTapTarget),
      );
      expect(
        tester.getRect(button).top,
        greaterThan(tester.getRect(find.text(isolate('Section 5'))).bottom),
      );
    });

    testWidgets('is hidden in the dev flavor', (tester) async {
      await pumpAuthPage(
        tester,
        page(ready(sampleStudent, const SignInMethods())),
      );

      expect(find.byType(TestErrorButton), findsNothing);
    });

    testWidgets('is hidden in a prod release build', (tester) async {
      await pumpAuthPage(
        tester,
        page(
          ready(sampleStudent, const SignInMethods()),
          flavor: Flavor.prod,
          isRelease: true,
        ),
      );

      expect(find.byType(TestErrorButton), findsNothing);
    });

    testWidgets('has no native-crash button without the crash-test switch', (
      tester,
    ) async {
      await pumpAuthPage(
        tester,
        page(ready(sampleStudent, const SignInMethods()), flavor: Flavor.prod),
      );

      expect(find.byType(NativeCrashButton), findsNothing);
    });
  });

  group('crash-test build (spec 010 SC-007)', () {
    testWidgets('a prod release build with the switch on shows both buttons', (
      tester,
    ) async {
      await pumpAuthPage(
        tester,
        page(
          ready(sampleStudent, const SignInMethods()),
          flavor: Flavor.prod,
          isRelease: true,
          crashTestBuild: true,
        ),
      );

      expect(find.byType(TestErrorButton), findsOneWidget);
      expect(find.byType(NativeCrashButton), findsOneWidget);
    });

    testWidgets('a prod release build with the switch off shows neither', (
      tester,
    ) async {
      await pumpAuthPage(
        tester,
        page(
          ready(sampleStudent, const SignInMethods()),
          flavor: Flavor.prod,
          isRelease: true,
        ),
      );

      expect(find.byType(TestErrorButton), findsNothing);
      expect(find.byType(NativeCrashButton), findsNothing);
    });

    testWidgets('the dev flavor shows neither, even with the switch on', (
      tester,
    ) async {
      await pumpAuthPage(
        tester,
        page(
          ready(sampleStudent, const SignInMethods()),
          crashTestBuild: true,
        ),
      );

      expect(find.byType(TestErrorButton), findsNothing);
      expect(find.byType(NativeCrashButton), findsNothing);
    });
  });
}
