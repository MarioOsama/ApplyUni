/// Shared setup for the Profile goldens (spec 009, T050): the Profile tab as
/// the shell frames it (PR.1, PR.2, PR.7, ST.1) and Profile details (PR.3,
/// PR.4).
///
/// Linux only, like every golden (research R16). The matrix is the design
/// frame (402 x 874 at text scale 1.0, taller for the full-length frames)
/// and the smallest phone with large text (360 x 640 at 1.3), each in
/// English and Arabic.
library;

import 'dart:async';

import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/language_picker.dart';
import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/config/flavor.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_entry_row.dart';
import 'package:apply_uni_app/features/profile/presentation/bloc/profile_cubit.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_details_page.dart';
import 'package:apply_uni_app/features/profile/presentation/pages/profile_page.dart';
import 'package:apply_uni_app/features/settings/presentation/bloc/settings_cubit.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/about_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/account_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/legal_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/preferences_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_section.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/reach_us_sheet.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/session_actions.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_profile.dart';
import '../../helpers/fake_reach_us.dart';
import '../../helpers/mocks.dart';
import '../../helpers/no_documents.dart';
import '../../helpers/pump_app.dart';
import '../auth_social/auth_social_golden_helpers.dart';

export '../auth_social/auth_social_golden_helpers.dart'
    show GoldenLayout, goldenLayouts, goldenSkip, initGolden;

/// PR.1's student: a password account that also uses Google.
const Student laylaStudent = Student(
  firstName: 'Layla',
  lastName: 'Al-Sayed',
  email: 'layla@example.com',
  phoneNumber: '+20 100 123 4567',
  userId: 'u1',
);

/// PR.4 and ST.1's student: an Apple-only account on a private relay.
const Student appleStudent = Student(
  firstName: 'Layla',
  lastName: 'Al-Sayed',
  email: 'x7k2q9mt4p@privaterelay.appleid.com',
  phoneNumber: '+20 100 123 4567',
  userId: 'u2',
  hasPassword: false,
);

/// [student] with the Arabic frames' name ("ليلى السيد") when [locale] is
/// Arabic, as the AR frames draw it.
Student _named(Student student, Locale locale) => locale.languageCode == 'ar'
    ? Student(
        firstName: 'ليلى',
        lastName: 'السيد',
        email: student.email,
        phoneNumber: student.phoneNumber,
        userId: student.userId,
        hasPassword: student.hasPassword,
      )
    : student;

/// Password and Google, as PR.1 draws them.
const SignInMethods passwordAndGoogle = SignInMethods(google: true);

/// Apple only, as PR.4 and ST.1 draw it.
const SignInMethods appleOnly = SignInMethods(password: false, apple: true);

/// The Profile PNG for [name] is `goldens/<name>_<language>_<suffix>.png`.
///
/// `designSize` is the first layout's size, for the full-length frames; the
/// second layout is always the small phone at 1.3.
void profileGoldenMatrix(
  String name,
  Future<void> Function(WidgetTester tester, Locale locale, GoldenLayout l)
  run, {
  Size designSize = const Size(402, 874),
  String designSuffix = '402x874_1_0',
}) {
  final layouts = <GoldenLayout>[
    (designSize, 1.0, designSuffix),
    goldenLayouts.last,
  ];
  for (final language in ['en', 'ar']) {
    for (final layout in layouts) {
      testWidgets(
        '$name golden ($language, ${layout.$3})',
        (tester) async {
          await run(tester, Locale(language), layout);
          expect(tester.takeException(), isNull, reason: 'overflow or error');
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/${name}_${language}_${layout.$3}.png'),
          );
          await tester.pumpWidget(const SizedBox.shrink());
        },
        skip: goldenSkip,
      );
    }
  }
}

/// Pumps the Profile tab for [student], with the settings sections as the
/// app layer composes them, over the tab bar.
///
/// [notificationsOn], [version] and [rate] are what the later stories supply
/// (T069, T071); the frames draw them, so the golden sets them. With
/// [languageSheet] the Language row is tapped, so ST.3's sheet is open over
/// the tab. With [reachSheet] the WhatsApp or Call us row is tapped instead,
/// so ST.9's or ST.10's sheet is open (T064).
Future<void> pumpProfileGolden(
  WidgetTester tester, {
  required Student student,
  required SignInMethods methods,
  required Locale locale,
  required GoldenLayout layout,
  bool offline = false,
  bool? notificationsOn = true,
  String? version = '1.0.0 (12)',
  bool rate = true,
  bool languageSheet = false,
  ReachUsKind? reachSheet,
}) async {
  final profile = fakeProfileCubit(
    student: _named(student, locale),
    methods: methods,
    connectivity: Stream.value(
      offline ? ConnectivityStatus.offline : ConnectivityStatus.online,
    ),
  );
  addTearDown(profile.close);
  unawaited(profile.load());
  final localeCubit = MockLocaleCubit();
  whenListen(
    localeCubit,
    const Stream<LocaleState>.empty(),
    initialState: LocaleState(
      language: locale.languageCode == 'ar' ? AppLanguage.ar : AppLanguage.en,
    ),
  );
  final documents = noDocumentsCubit();
  addTearDown(documents.close);

  await tester.pumpApp(
    MultiBlocProvider(
      providers: [
        BlocProvider<ProfileCubit>.value(value: profile),
        BlocProvider<LocaleCubit>.value(value: localeCubit),
        BlocProvider<DocumentsSummaryCubit>.value(value: documents),
        BlocProvider<SettingsCubit>(
          create: (context) => SettingsCubit(
            localeCubit: context.read<LocaleCubit>(),
            getAppVersion: MockGetAppVersionUseCase(),
          ),
        ),
      ],
      child: Builder(
        builder: (context) {
          final l10n = context.l10n;
          return AppShellScaffold(
            currentIndex: AppTab.profile.index,
            onTabSelected: (_) {},
            tabs: [
              for (final tab in AppTab.values)
                AppTabItem(icon: tab.icon, label: tab.label(l10n)),
            ],
            child: ProfilePage(
              flavor: Flavor.dev,
              errorReporter: MockErrorReporter(),
              onOpenDetails: () {},
              sectionsBuilder: (context, student, methods) => [
                AccountSection(
                  documentsEntry: DocumentsEntryRow(
                    inCard: true,
                    onOpen: () {},
                  ),
                  methods: methods,
                  onConnectedAccounts: () {},
                  onChangePassword: () {},
                ),
                PreferencesSection(
                  language: locale.languageCode == 'ar'
                      ? l10n.languageArabic
                      : ltr(l10n.languageEnglish),
                  onLanguage: () => unawaited(pickAppLanguage(context)),
                  notificationsOn: notificationsOn,
                  onNotifications: () {},
                ),
                ReachUsSection(
                  onContact: () {},
                  onWhatsApp: () => unawaited(
                    _openReachSheet(context, ReachUsKind.whatsApp, locale),
                  ),
                  onCall: () => unawaited(
                    _openReachSheet(context, ReachUsKind.call, locale),
                  ),
                  onEmail: () {},
                ),
                LegalSection(onPrivacyPolicy: () {}, onTermsOfUse: () {}),
                AboutSection(showRate: rate, onRate: () {}, version: version),
                SessionActions(onSignOut: () {}, onDeleteAccount: () {}),
              ],
            ),
          );
        },
      ),
    ),
    locale: locale,
    size: layout.$1,
    textScale: layout.$2,
  );
  if (languageSheet) {
    final row = find.byWidgetPredicate(
      (w) =>
          w is AppListRow &&
          w.leading is AppRowIconLeading &&
          (w.leading as AppRowIconLeading).icon == AppIcons.globe,
    );
    // Below the fold on a short screen: scroll it in, as a student would.
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
  }
  if (reachSheet != null) {
    final icon = reachSheet == ReachUsKind.whatsApp
        ? AppIcons.messageCircle
        : AppIcons.phone;
    final row = find.byWidgetPredicate(
      (w) =>
          w is AppListRow &&
          w.leading is AppRowIconLeading &&
          (w.leading as AppRowIconLeading).icon == icon,
    );
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
  }
}

/// The app layer's sheet (`ReachUs`) over a fixed set of country names, so a
/// golden never reads get_it or the asset bundle.
Future<void> _openReachSheet(
  BuildContext context,
  ReachUsKind kind,
  Locale locale,
) async {
  final names = CountryCatalog.fromJson(reachUsCountriesJson);
  await showReachUsSheet(
    context,
    kind: kind,
    points: kind == ReachUsKind.whatsApp
        ? AppContacts.defaultWhatsApp
        : AppContacts.defaultPhones,
    countryName: (iso) => names.byIso(iso)?.name(locale) ?? iso,
  );
}

/// Pumps Profile details for [student].
Future<void> pumpDetailsGolden(
  WidgetTester tester, {
  required Student student,
  required SignInMethods methods,
  required Locale locale,
  required GoldenLayout layout,
}) async {
  final profile = fakeProfileCubit(
    student: _named(student, locale),
    methods: methods,
  );
  addTearDown(profile.close);
  unawaited(profile.load());
  await tester.pumpApp(
    BlocProvider<ProfileCubit>.value(
      value: profile,
      child: ProfileDetailsPage(onBack: () {}, onContact: () {}),
    ),
    locale: locale,
    size: layout.$1,
    textScale: layout.$2,
  );
}
