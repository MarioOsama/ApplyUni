// Profile details (spec 009 T047, PR.3, PR.4, PR.7) against the page test
// standard: en and ar at 360 x 640 and text scale 1.3, long values, every
// state the frames draw, labelled 48 x 48 targets.
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_details_page.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/profile_offline_banner.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/pump_app.dart';
import '../../../auth/presentation/pages/auth_page_harness.dart';

class _MockProfileCubit extends MockCubit<ProfileState>
    implements ProfileCubit {}

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

const Student _layla = Student(
  firstName: 'Layla',
  lastName: 'Al-Sayed',
  email: 'layla@example.com',
  phoneNumber: '+20 100 123 4567',
  userId: 'u1',
);

final Student _relay = Student(
  firstName: 'N'.padRight(30, 'a'),
  lastName: 'S'.padRight(30, 'b'),
  email: '${'x'.padRight(40, 'k')}@privaterelay.appleid.com',
  phoneNumber: '+201001234567',
  userId: 'u2',
  hasPassword: false,
);

void main() {
  late int backs;
  late int contacts;

  setUp(() {
    backs = 0;
    contacts = 0;
  });

  Widget page(ProfileState state) {
    final cubit = _MockProfileCubit();
    whenListen(cubit, const Stream<ProfileState>.empty(), initialState: state);
    return BlocProvider<ProfileCubit>.value(
      value: cubit,
      child: ProfileDetailsPage(
        onBack: () => backs++,
        onContact: () => contacts++,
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
    group('ProfileDetailsPage (${lang.languageCode})', () {
      testWidgets('PR.3: name, email, phone and methods, then the note and '
          'Contact us; no overflow at 360 × 640 × 1.3', (tester) async {
        await pumpAuthPage(
          tester,
          page(ready(_layla, const SignInMethods(google: true))),
          locale: lang,
        );

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.profileDetailsTitle), findsOneWidget);
        expect(find.text(l10n.profileDetailsName), findsOneWidget);
        expect(find.textContaining('Layla Al-Sayed'), findsOneWidget);
        expect(find.text(l10n.authEmailLabel), findsOneWidget);
        expect(find.textContaining('layla@example.com'), findsOneWidget);
        expect(find.text(l10n.signUpPhoneLabel), findsOneWidget);
        expect(find.textContaining('+20 100 123 4567'), findsOneWidget);
        expect(find.text(l10n.profileDetailsMethods), findsOneWidget);
        expect(find.text(l10n.authPasswordLabel), findsOneWidget);
        expect(find.text('Google'), findsOneWidget);
        expect(find.text(l10n.profileDetailsChangeNote), findsOneWidget);
        expect(
          find.widgetWithText(AppButton, l10n.profileDetailsContactButton),
          findsOneWidget,
        );
        expect(find.byType(ProfileOfflineBanner), findsNothing);
      });

      testWidgets('nothing is editable', (tester) async {
        await pumpAuthPage(
          tester,
          page(ready(_layla, const SignInMethods())),
          locale: lang,
        );

        expect(find.byType(EditableText), findsNothing);
        expect(find.byType(TextField), findsNothing);
      });

      testWidgets('PR.4: a long Apple relay email wraps whole, and a long '
          'name does too (PTS 2)', (tester) async {
        await pumpAuthPage(
          tester,
          page(
            ready(_relay, const SignInMethods(password: false, apple: true)),
          ),
          locale: lang,
        );

        expect(tester.takeException(), isNull);
        final email = find.textContaining('@privaterelay.appleid.com');
        expect(email, findsOneWidget);
        expect(tester.widget<Text>(email).maxLines, isNull);
        expect(
          tester.widget<Text>(email).overflow,
          isNot(TextOverflow.ellipsis),
        );
        expect(find.text(l10n.authPasswordLabel), findsNothing);
        expect(find.text('Apple'), findsOneWidget);
      });

      testWidgets('a session saved before spec 009 has no phone: "—" '
          '(FR-032)', (tester) async {
        await pumpAuthPage(
          tester,
          page(
            ready(
              const Student(
                firstName: 'Old',
                lastName: 'Session',
                email: 'old@example.com',
              ),
              const SignInMethods(),
            ),
          ),
          locale: lang,
        );

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.profileDetailsPhoneUnknown), findsOneWidget);
        expect(find.text(l10n.signUpPhoneLabel), findsOneWidget);
      });

      testWidgets('PR.7: offline shows the saved-details banner and the '
          'details', (tester) async {
        await pumpAuthPage(
          tester,
          page(ready(_layla, const SignInMethods(), offline: true)),
          locale: lang,
        );

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.profileOfflineBanner), findsOneWidget);
        expect(find.textContaining('layla@example.com'), findsOneWidget);
        // Contact us still opens: the form reports its own offline state.
        expect(
          tester
              .widget<AppButton>(
                find.widgetWithText(
                  AppButton,
                  l10n.profileDetailsContactButton,
                ),
              )
              .onPressed,
          isNotNull,
        );
      });

      testWidgets('Contact us and Back call back; targets are labelled and '
          '48 × 48 (PTS 3)', (tester) async {
        await pumpAuthPage(
          tester,
          page(ready(_layla, const SignInMethods())),
          locale: lang,
        );

        await expectAccessibleTargets(tester);
        final contact = find.widgetWithText(
          AppButton,
          l10n.profileDetailsContactButton,
        );
        await tester.ensureVisible(contact);
        await tester.pumpAndSettle();
        await tester.tap(contact);
        expect(contacts, 1);
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        expect(backs, 1);
      });

      testWidgets('while loading, or with no session, only the title shows', (
        tester,
      ) async {
        await pumpAuthPage(
          tester,
          page(const ProfileState.loading()),
          locale: lang,
        );

        expect(tester.takeException(), isNull);
        expect(find.text(l10n.profileDetailsTitle), findsOneWidget);
        expect(find.byType(AppButton), findsNothing);
        expect(find.byType(AppInitialsAvatar), findsNothing);
      });

      testWidgets('the avatar is the larger one, and is labelled', (
        tester,
      ) async {
        await pumpAuthPage(
          tester,
          page(ready(_layla, const SignInMethods())),
          locale: lang,
        );

        final avatar = tester.widget<AppInitialsAvatar>(
          find.byType(AppInitialsAvatar),
        );
        expect(avatar.large, isTrue);
        expect(avatar.semanticLabel, l10n.profileAvatarLabel('Layla Al-Sayed'));
      });
    });
  }

  testWidgets('PTS: at the design size nothing overflows either', (
    tester,
  ) async {
    await tester.pumpApp(page(ready(_layla, const SignInMethods())));

    expect(tester.takeException(), isNull);
  });
}
