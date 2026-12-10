import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/guest_profile_tab_page.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/l10n/app_language.dart';
import 'package:apply_uni_app/core/l10n/locale_cubit.dart';
import 'package:apply_uni_app/core/l10n/locale_state.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/guest_account_card.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_bloc_setup.dart';
import '../../features/auth/presentation/pages/auth_page_harness.dart';
import '../../helpers/mocks.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

/// ST.2 as the app layer wires it, a guest's Profile, and its language sheet
/// (spec 005 T062, spec 009 T058): the language flow, and Sign in and Create
/// an account pushed with Profile to return to.
void main() {
  late GoRouter router;
  late LocaleCubit localeCubit;
  late MockSetLanguageUseCase setLanguage;
  late AuthBloc authBloc;

  setUpAll(() => registerFallbackValue(AppLanguage.en));

  /// ST.2 at `/profile`, with Sign in and Create account stand-ins, in an
  /// app whose locale follows a real [LocaleCubit] starting in [language],
  /// as `App` builds it.
  Future<void> pumpPage(
    WidgetTester tester, {
    AppLanguage language = AppLanguage.en,
    Size size = const Size(402, 874),
    double textScale = 1,
    ConnectivityStatus status = ConnectivityStatus.online,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    setLanguage = MockSetLanguageUseCase();
    when(() => setLanguage(any())).thenAnswer((_) async => right(unit));
    final resolveInitialLanguage = MockResolveInitialLanguageUseCase();
    when(
      () => resolveInitialLanguage(any()),
    ).thenAnswer((_) async => language);
    localeCubit = LocaleCubit(
      resolveInitialLanguage: resolveInitialLanguage,
      setLanguage: setLanguage,
      logger: MockAppLogger(),
    );
    addTearDown(localeCubit.close);
    // The start language, as a launch resolves it (nothing is saved).
    await localeCubit.init([language.locale]);
    authBloc = testAuthBloc(const AuthState.guest());
    addTearDown(authBloc.close);
    final connectivity = MockConnectivityCubit();
    whenListen(
      connectivity,
      const Stream<ConnectivityState>.empty(),
      initialState: ConnectivityState(status: status),
    );

    router = GoRouter(
      initialLocation: AppTab.profile.path,
      routes: [
        GoRoute(
          path: AppTab.profile.path,
          builder: (_, _) => const GuestProfileTabPage(),
        ),
        for (final path in [AppRoutes.signInPath, AppRoutes.signUpPath])
          GoRoute(
            path: path,
            builder: (_, state) => Scaffold(body: Text(state.uri.toString())),
          ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<LocaleCubit>.value(value: localeCubit),
          BlocProvider<AuthBloc>.value(value: authBloc),
          BlocProvider<ConnectivityCubit>.value(value: connectivity),
        ],
        child: ScreenUtilInit(
          designSize: const Size(402, 874),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (_, _) => BlocBuilder<LocaleCubit, LocaleState>(
            builder: (_, state) => MaterialApp.router(
              theme: AppTheme.light(state.language.locale),
              locale: state.language.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: TextScaler.linear(textScale)),
                // Safe: MaterialApp.router always passes the router's
                // widget as the child.
                child: child!,
              ),
              routerConfig: router,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String top() => router.routerDelegate.state.uri.toString();

  Finder languageRow() => find.byWidgetPredicate(
    (w) =>
        w is AppListRow &&
        w.leading is AppRowIconLeading &&
        (w.leading as AppRowIconLeading).icon == AppIcons.globe,
  );

  /// The value the Language row shows.
  String rowValue(WidgetTester tester) {
    final trailing = tester.widget<AppListRow>(languageRow()).trailing;
    return (trailing as AppRowValueTrailing).value;
  }

  /// The sheet's card for [label].
  Finder sheetRow(String label) => find.descendant(
    of: find.byType(AppOptionCardSheet<AppLanguage>),
    matching: find.text(label),
  );

  Future<void> openSheet(WidgetTester tester) async {
    await tester.tap(languageRow());
    await tester.pumpAndSettle();
    expect(find.byType(AppOptionCardSheet<AppLanguage>), findsOneWidget);
  }

  for (final (language, l10n) in [
    (AppLanguage.en, _en),
    (AppLanguage.ar, _ar),
  ]) {
    final code = language.name;

    testWidgets('$code: the frame — the guest line, the card with both '
        'buttons, Settings and the Language row in the current language', (
      tester,
    ) async {
      await pumpPage(tester, language: language);

      final bar = tester.widget<AppAppBar>(find.byType(AppAppBar));
      expect(bar.title, l10n.tabProfile);
      expect(bar.subtitle, l10n.guestPromptTitle);
      final card = tester.widget<AppListRow>(
        find.descendant(
          of: find.byType(GuestAccountCard),
          matching: find.byType(AppListRow),
        ),
      );
      expect(card.title, l10n.guestProfileCardTitle);
      expect(card.subtitle, l10n.guestProfileCardBody);
      expect(
        find.widgetWithText(AppButton, l10n.guestPromptSignIn),
        findsOneWidget,
      );
      expect(
        find.widgetWithText(AppButton, l10n.accountPromptCreateAccount),
        findsOneWidget,
      );
      expect(find.text(l10n.settingsSectionPreferences), findsOneWidget);
      expect(
        tester.widget<AppListRow>(languageRow()).title,
        l10n.languageRowLabel,
      );
      expect(
        rowValue(tester),
        language == AppLanguage.en
            ? ltr(l10n.languageEnglish)
            : l10n.languageArabic,
      );
      // A guest has nothing to sign out of (003 FR-042).
      expect(find.text(l10n.profileSignOut), findsNothing);
    });

    testWidgets('$code: PTS 1, 3 and 4 — no overflow at 360 × 640 × 1.3, '
        'offline too; 48 × 48 labelled targets; no empty or "null" text', (
      tester,
    ) async {
      await pumpPage(
        tester,
        language: language,
        size: authSmallPhone,
        textScale: authLargeTextScale,
        status: ConnectivityStatus.offline,
      );
      expect(tester.takeException(), isNull);
      expect(find.byType(OfflineBanner), findsOneWidget);
      await tester.ensureVisible(languageRow());
      await tester.pumpAndSettle();
      expectVisible(tester, languageRow());
      await expectAccessibleTargets(tester);
      expect(find.textContaining('null'), findsNothing);
      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '');
      expect(texts.where((t) => t.trim().isEmpty), isEmpty);

      // The sheet fits too.
      await openSheet(tester);
      expect(tester.takeException(), isNull);
      await expectAccessibleTargets(tester);
    });
  }

  testWidgets('ST.3: the sheet has the title, the note, both languages in '
      'their own names over their English names, and the current one '
      'selected', (tester) async {
    await pumpPage(tester);
    await openSheet(tester);

    final sheet = tester.widget<AppOptionCardSheet<AppLanguage>>(
      find.byType(AppOptionCardSheet<AppLanguage>),
    );
    expect(sheet.title, _en.languageRowLabel);
    expect(sheet.note, _en.settingsLanguageSheetNote);
    expect(sheet.items.map((i) => (i.label, i.subLabel, i.value)), [
      (ltr(_en.languageEnglish), _en.languageEnglish, AppLanguage.en),
      (_en.languageArabic, _en.languageArabicEnglishName, AppLanguage.ar),
    ]);
    expect(sheet.selected, AppLanguage.en);
  });

  testWidgets('picking العربية switches the app at once, closes the sheet, '
      'saves the choice, and the student stays a guest on Profile', (
    tester,
  ) async {
    await pumpPage(tester);
    await openSheet(tester);

    await tester.tap(sheetRow(_en.languageArabic));
    await tester.pumpAndSettle();

    expect(find.byType(AppOptionCardSheet<AppLanguage>), findsNothing);
    expect(localeCubit.state.language, AppLanguage.ar);
    verify(() => setLanguage(AppLanguage.ar)).called(1);
    // The page is now in Arabic, right to left.
    expect(find.text(_ar.guestPromptTitle), findsOneWidget);
    expect(find.text(_ar.settingsSectionPreferences), findsOneWidget);
    expect(rowValue(tester), _ar.languageArabic);
    expect(
      Directionality.of(tester.element(find.byType(GuestProfileTabPage))),
      TextDirection.rtl,
    );
    expect(authBloc.state, const AuthState.guest());
    expect(top(), AppTab.profile.path);

    // And back to English the same way.
    await openSheet(tester);
    await tester.tap(sheetRow(ltr(_ar.languageEnglish)));
    await tester.pumpAndSettle();
    expect(localeCubit.state.language, AppLanguage.en);
    expect(find.text(_en.guestPromptTitle), findsOneWidget);
  });

  testWidgets('picking the current language or dismissing the sheet '
      'changes nothing', (tester) async {
    await pumpPage(tester);

    await openSheet(tester);
    await tester.tap(sheetRow(ltr(_en.languageEnglish)));
    await tester.pumpAndSettle();
    expect(find.byType(AppOptionCardSheet<AppLanguage>), findsNothing);

    await openSheet(tester);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();
    expect(find.byType(AppOptionCardSheet<AppLanguage>), findsNothing);

    verifyNever(() => setLanguage(any()));
    expect(localeCubit.state.language, AppLanguage.en);
    expect(find.text(_en.guestPromptTitle), findsOneWidget);
  });

  testWidgets('Sign in and Create an account are pushed with Profile to '
      'return to, and back returns to it', (tester) async {
    await pumpPage(tester);

    for (final (label, path) in [
      (_en.guestPromptSignIn, AppRoutes.signInPath),
      (_en.accountPromptCreateAccount, AppRoutes.signUpPath),
    ]) {
      await tester.tap(find.widgetWithText(AppButton, label));
      await tester.pumpAndSettle();
      final pushed = AppRoutes.withFrom(path, AppTab.profile.path);
      expect(top(), pushed);
      expect(find.text(pushed), findsOneWidget);
      expect(router.canPop(), isTrue, reason: 'pushed, not gone to');

      router.pop();
      await tester.pumpAndSettle();
      expect(top(), AppTab.profile.path);
      expect(find.byType(GuestProfileTabPage), findsOneWidget);
    }
  });
}
