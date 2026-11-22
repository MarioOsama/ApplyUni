// The application form's Country field and its sheet (AP.7 / AP.8; spec 006
// FR-012a, T107) against the page test standard (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/widgets/src/country_row.dart';
import 'package:apply_uni_app/core/widgets/src/country_row_skeleton.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/applicant_prefill.dart';
import 'package:apply_uni_app/features/apply/domain/entities/apply_country.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_apply_countries_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/save_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/apply_form_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../apply_mocks.dart';
import '../selection_harness.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

ApplicantPrefill _prefillOf(String iso, [String digits = '1012345678']) =>
    ApplicantPrefill(
      ownerUserId: 'user-1',
      fullName: 'Layla Al-Sayed',
      countryIso: iso,
      phoneDigits: digits,
    );

final CountryCatalog _catalog = CountryCatalog(const [
  CountryOption(iso: 'EG', dialCode: '20', nameEn: 'Egypt', nameAr: 'مصر'),
  CountryOption(iso: 'JO', dialCode: '962', nameEn: 'Jordan', nameAr: 'الأردن'),
  CountryOption(
    iso: 'SA',
    dialCode: '966',
    nameEn: 'Saudi Arabia',
    nameAr: 'المملكة العربية السعودية',
  ),
  CountryOption(iso: 'RS', dialCode: '381', nameEn: 'Serbia', nameAr: 'صربيا'),
]);

// Serbia is missing: a +381 phone is a country the server doesn't list.
const List<ApplyCountry> _server = [
  ApplyCountry(code: 'EG', serverName: 'EGYPT'),
  ApplyCountry(code: 'JO', serverName: 'JORDAN'),
  ApplyCountry(code: 'SA', serverName: 'SAUDI ARABIA'),
];

final Finder _selectField = find.byType(AppSelectField);
final Finder _rows = find.byType(CountryRow);
final Finder _sheet = find.byType(AppCountryCodeSheet<String>);
final Finder _search = find.descendant(
  of: _sheet,
  matching: find.byType(TextField),
);

Finder _rowNamed(String name) =>
    find.ancestor(of: find.text(name), matching: _rows);

void main() {
  late SelectionRepositoryImpl repository;
  late MockLoadCountriesUseCase loadCountries;
  late FakeApplyCountriesRepository countries;
  late int reviews;
  late Set<ApplyField>? reviewAnswer;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    repository = SelectionRepositoryImpl(SelectionStore())
      ..start(sampleSelection());
    loadCountries = MockLoadCountriesUseCase();
    when(() => loadCountries(any())).thenAnswer((_) async => Right(_catalog));
    countries = FakeApplyCountriesRepository(const Right(_server));
    reviews = 0;
    reviewAnswer = null;
  });

  Future<ApplyFormCubit> pumpForm(
    WidgetTester tester, {
    ApplicantPrefill? prefill,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    bool awaitInit = true,
  }) async {
    final cubit = ApplyFormCubit(
      prefill: prefill ?? _prefillOf('EG'),
      watchSelection: WatchSelectionUseCase(repository),
      getDraft: GetApplicationDraftUseCase(repository),
      saveDraft: SaveApplicationDraftUseCase(repository),
      loadCountries: loadCountries,
      getApplyCountries: GetApplyCountriesUseCase(countries),
    );
    addTearDown(cubit.close);
    if (awaitInit) {
      await cubit.init();
    } else {
      unawaited(cubit.init());
    }
    await tester.pumpApp(
      BlocProvider<ApplyFormCubit>.value(
        value: cubit,
        child: ApplyFormPage(
          onClose: () {},
          onReview: () async {
            reviews++;
            return reviewAnswer;
          },
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
    );
    return cubit;
  }

  Future<void> openSheet(WidgetTester tester) async {
    await tester.ensureVisible(_selectField);
    await tester.tap(_selectField);
    await tester.pumpAndSettle();
  }

  Future<void> tapReview(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(AppButton, _en.applyReview));
    await tester.pumpAndSettle();
  }

  String? valueOf(WidgetTester tester) {
    final field = tester.widget<AppSelectField>(_selectField);
    return field.value;
  }

  group('the field', () {
    testWidgets('sits after the phone and starts on the phone’s country '
        '(EG)', (tester) async {
      await pumpForm(tester);
      expect(find.text(_en.applyCountry), findsOneWidget);
      expect(valueOf(tester), 'Egypt');
      expect(
        tester.getTopLeft(_selectField).dy,
        greaterThan(tester.getBottomLeft(find.byType(AppPhoneField)).dy),
      );
      expect(find.byType(AppBanner), findsNothing);
    });

    testWidgets('names the country at once, before the server answers', (
      tester,
    ) async {
      countries.hold = Completer<void>();
      await pumpForm(tester, awaitInit: false);
      await tester.pump();
      expect(valueOf(tester), 'Egypt');
      countries.hold?.complete();
      await tester.pumpAndSettle();
      expect(valueOf(tester), 'Egypt');
    });

    testWidgets('a +381 account shows an empty field, and the error once '
        'Review is tapped', (tester) async {
      await pumpForm(tester, prefill: _prefillOf('RS', '601234567'));
      expect(valueOf(tester), isNull);
      expect(find.text(_en.applyErrorCountry), findsNothing);

      await tapReview(tester);
      expect(find.text(_en.applyErrorCountry), findsOneWidget);
      expect(find.text(_en.applyFixCount(1)), findsOneWidget);
      expect(find.text(_en.applyFixFields), findsOneWidget);
      expect(reviews, 0);
    });

    testWidgets('follows the phone until picked, then keeps the pick', (
      tester,
    ) async {
      await pumpForm(tester);
      // The phone moves to Jordan: the field follows.
      await tester.tap(find.text(ltr('+20')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jordan'));
      await tester.pumpAndSettle();
      expect(valueOf(tester), 'Jordan');

      // A pick of its own: Saudi Arabia.
      await openSheet(tester);
      await tester.tap(_rowNamed('Saudi Arabia'));
      await tester.pumpAndSettle();
      expect(valueOf(tester), 'Saudi Arabia');
      expect(repository.draft?.homeCountryIso, 'SA');

      // The phone moves back: the field stays.
      await tester.tap(find.text(ltr('+962')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Egypt').last);
      await tester.pumpAndSettle();
      expect(find.text(ltr('+20')), findsOneWidget);
      expect(valueOf(tester), 'Saudi Arabia');
    });

    testWidgets('the pick shows and is kept after Review and back', (
      tester,
    ) async {
      await pumpForm(tester);
      await openSheet(tester);
      await tester.tap(_rowNamed('Jordan'));
      await tester.pumpAndSettle();
      await tapReview(tester);
      expect(reviews, 1);
      expect(valueOf(tester), 'Jordan');
      expect(repository.draft?.homeCountryIso, 'JO');
    });

    testWidgets('an empty list still lets Review open', (tester) async {
      countries.result = const Right([]);
      await pumpForm(tester, prefill: _prefillOf('RS', '601234567'));
      await tapReview(tester);
      expect(reviews, 1);
      expect(find.text(_en.applyErrorCountry), findsNothing);
      expect(valueOf(tester), 'Serbia');
    });

    testWidgets('the server rejected the country: "Choose your country '
        'again", and an edit clears it', (tester) async {
      await pumpForm(tester);
      reviewAnswer = {ApplyField.country};
      await tapReview(tester);
      expect(find.text(_en.applyErrorCountryRejected), findsOneWidget);
      expect(find.text(_en.applyFixCount(1)), findsOneWidget);

      await openSheet(tester);
      await tester.tap(_rowNamed('Jordan'));
      await tester.pumpAndSettle();
      expect(find.text(_en.applyErrorCountryRejected), findsNothing);
      expect(find.byType(AppBanner), findsNothing);
    });

    testWidgets('Review scrolls the country into view when it is the field '
        'to fix', (tester) async {
      await pumpForm(
        tester,
        prefill: _prefillOf('RS', '601234567'),
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      await tester.tap(find.widgetWithText(AppButton, _en.applyReview));
      await tester.pumpAndSettle();
      final rect = tester.getRect(_selectField);
      expect(rect.top, greaterThanOrEqualTo(0));
      expect(rect.bottom, lessThanOrEqualTo(ComponentLayout.smallSize.height));
    });
  });

  group('the sheet', () {
    testWidgets('shows names only, the server’s countries, with search in '
        'EN', (tester) async {
      await pumpForm(tester);
      await openSheet(tester);
      expect(find.text(_en.applyCountrySheetTitle), findsOneWidget);
      expect(find.text(_en.countrySheetSelected), findsOneWidget);
      // The selected row, then Egypt, Jordan and Saudi Arabia: no Serbia.
      expect(_rowNamed('Serbia'), findsNothing);
      expect(_rowNamed('Jordan'), findsOneWidget);
      expect(_rowNamed('Saudi Arabia'), findsOneWidget);
      expect(
        find.descendant(of: _sheet, matching: find.textContaining('+')),
        findsNothing,
      );

      await tester.enterText(_search, 'jor');
      await tester.pump();
      expect(_rows, findsOneWidget);
      expect(_rowNamed('Jordan'), findsOneWidget);

      await tester.enterText(_search, 'zzz');
      await tester.pump();
      expect(find.text(_en.countrySheetNoResultsTitle), findsOneWidget);
      expect(find.text(_en.countrySheetNoResults), findsOneWidget);
    });

    testWidgets('shows Arabic names, sorted, with search in AR', (
      tester,
    ) async {
      await pumpForm(tester, locale: const Locale('ar'));
      expect(valueOf(tester), 'مصر');
      await openSheet(tester);
      expect(find.text(_ar.applyCountrySheetTitle), findsOneWidget);
      expect(_rowNamed('المملكة العربية السعودية'), findsOneWidget);

      await tester.enterText(_search, 'الأردن');
      await tester.pump();
      expect(_rows, findsOneWidget);
      expect(_rowNamed('الأردن'), findsOneWidget);
      await tester.tap(_rowNamed('الأردن'));
      await tester.pumpAndSettle();
      expect(valueOf(tester), 'الأردن');
    });

    testWidgets('while the list loads it shows the loading state, then the '
        'list arrives in the open sheet', (tester) async {
      countries.hold = Completer<void>();
      await pumpForm(tester, awaitInit: false);
      await tester.pump();
      await tester.ensureVisible(_selectField);
      await tester.tap(_selectField);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CountryRowSkeletons), findsOneWidget);
      expect(_rows, findsNothing);

      countries.hold?.complete();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CountryRowSkeletons), findsNothing);
      expect(_rowNamed('Jordan'), findsOneWidget);
    });

    testWidgets('a failed list shows the error, and Try again loads it', (
      tester,
    ) async {
      countries.result = const Left(Failure.server(statusCode: 500));
      await pumpForm(tester);
      await openSheet(tester);
      expect(find.byType(AppErrorState), findsOneWidget);
      expect(find.text(_en.applyCountriesLoadError), findsOneWidget);
      expect(_rows, findsNothing);

      countries.result = const Right(_server);
      await tester.tap(find.text(_en.catalogueTryAgain));
      await tester.pumpAndSettle();
      expect(find.byType(AppErrorState), findsNothing);
      expect(_rowNamed('Jordan'), findsOneWidget);
      expect(countries.reads, 2);
    });

    testWidgets('no connection shows the offline state, and Try again '
        'works', (tester) async {
      countries.result = const Left(Failure.network());
      await pumpForm(tester);
      await openSheet(tester);
      expect(find.byType(AppOfflineState), findsOneWidget);
      expect(find.text(_en.offlineBanner), findsOneWidget);

      countries.result = const Right(_server);
      await tester.tap(find.text(_en.catalogueTryAgain));
      await tester.pumpAndSettle();
      expect(find.byType(AppOfflineState), findsNothing);
      expect(_rowNamed('Saudi Arabia'), findsOneWidget);
    });

    testWidgets('closing it with the X changes nothing', (tester) async {
      await pumpForm(tester);
      await openSheet(tester);
      await tester.tap(find.bySemanticsLabel(_en.actionClose).last);
      await tester.pumpAndSettle();
      expect(valueOf(tester), 'Egypt');
      expect(repository.draft?.homeCountryIso, isNull);
    });
  });

  group('PTS: 360 x 640 at 1.3, with the error shown', () {
    for (final locale in ComponentLayout.locales) {
      final l10n = locale.languageCode == 'ar' ? _ar : _en;
      testWidgets('${locale.languageCode}: no overflow, a 48 target, the '
          'label and the message', (tester) async {
        await pumpForm(
          tester,
          prefill: _prefillOf('RS', '601234567'),
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        await tester.tap(find.widgetWithText(AppButton, l10n.applyReview));
        await tester.pumpAndSettle();
        expectNoOverflow(tester);
        expect(find.text(l10n.applyCountry), findsOneWidget);
        expect(find.text(l10n.applyErrorCountry), findsOneWidget);
        expectMinTapTarget(
          tester,
          find.descendant(
            of: _selectField,
            matching: find.byType(InteractiveSurface),
          ),
        );
      });

      testWidgets('${locale.languageCode}: the sheet, in every state, '
          'without overflow', (tester) async {
        for (final result in <Either<Failure, List<ApplyCountry>>>[
          const Right(_server),
          const Left(Failure.network()),
          const Left(Failure.server(statusCode: 500)),
        ]) {
          countries.result = result;
          await tester.pumpWidget(const SizedBox.shrink());
          await pumpForm(
            tester,
            locale: locale,
            size: ComponentLayout.smallSize,
            textScale: ComponentLayout.largeTextScale,
          );
          await openSheet(tester);
          expectNoOverflow(tester);
          expect(find.text(l10n.applyCountrySheetTitle), findsOneWidget);
          await tester.tap(find.bySemanticsLabel(l10n.actionClose).last);
          await tester.pumpAndSettle();
        }
      });
    }
  });
}
