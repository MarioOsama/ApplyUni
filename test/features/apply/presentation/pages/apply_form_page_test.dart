// The application form (AP.7 / AP.8; spec 006 US4, T045) against the page
// test standard (tasks.md, PTS).
import 'dart:async';

import 'package:apply_uni_app/core/extensions/step_counter_l10n.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/country_catalog.dart';
import 'package:apply_uni_app/core/utils/country_option.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/applicant_prefill.dart';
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
import '../../../../helpers/step_counter_expect.dart';
import '../../apply_mocks.dart';
import '../../apply_samples.dart';
import '../selection_harness.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));
final AppLocalizations _ar = lookupAppLocalizations(const Locale('ar'));

const _prefill = ApplicantPrefill(
  ownerUserId: 'user-1',
  fullName: 'Layla Al-Sayed',
  countryIso: 'EG',
  phoneDigits: '1012345678',
);

final CountryCatalog _catalog = CountryCatalog(const [
  CountryOption(iso: 'EG', dialCode: '20', nameEn: 'Egypt', nameAr: 'مصر'),
  CountryOption(iso: 'JO', dialCode: '962', nameEn: 'Jordan', nameAr: 'الأردن'),
]);

Finder _field(String label) => find.ancestor(
  of: find.text(label),
  matching: find.byWidgetPredicate(
    (w) => w is AppTextField || w is AppPhoneField,
  ),
);

Finder _input(String label) =>
    find.descendant(of: _field(label), matching: find.byType(EditableText));

void main() {
  late SelectionRepositoryImpl repository;
  late MockLoadCountriesUseCase loadCountries;
  late FakeApplyCountriesRepository countries;
  late List<int> closed;
  late int reviews;
  late Set<ApplyField>? reviewAnswer;
  // While set, Review stays open: the push hasn't completed.
  Completer<Set<ApplyField>?>? reviewOpen;

  setUpAll(() => registerFallbackValue(const NoParams()));

  setUp(() {
    repository = SelectionRepositoryImpl(SelectionStore())
      ..start(sampleSelection());
    loadCountries = MockLoadCountriesUseCase();
    countries = FakeApplyCountriesRepository();
    when(() => loadCountries(any())).thenAnswer((_) async => Right(_catalog));
    closed = [];
    reviews = 0;
    reviewAnswer = null;
    reviewOpen = null;
  });

  Future<ApplyFormCubit> pumpForm(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    ApplicantPrefill prefill = _prefill,
  }) async {
    // Made in the test's body, so its fake async zone delivers the
    // selection's changes.
    final cubit = ApplyFormCubit(
      prefill: prefill,
      watchSelection: WatchSelectionUseCase(repository),
      getDraft: GetApplicationDraftUseCase(repository),
      saveDraft: SaveApplicationDraftUseCase(repository),
      loadCountries: loadCountries,
      getApplyCountries: GetApplyCountriesUseCase(countries),
    );
    addTearDown(cubit.close);
    await cubit.init();
    await tester.pumpApp(
      BlocProvider<ApplyFormCubit>.value(
        value: cubit,
        child: ApplyFormPage(
          onClose: () => closed.add(1),
          onReview: () async {
            reviews++;
            return reviewOpen?.future ?? reviewAnswer;
          },
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
    );
    return cubit;
  }

  Future<void> tapReview(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(AppButton, _en.applyReview));
    await tester.pumpAndSettle();
  }

  testWidgets('AP.7: "Your application", step 1 / 2, the programme card, '
      "the account's name and phone, the note and Review (FR-011)", (
    tester,
  ) async {
    await pumpForm(tester);
    expect(find.text(_en.applyYourApplication), findsOneWidget);
    expect(find.text(_en.stepCounterLtr(1, 2)), findsOneWidget);
    expect(find.text(ltr('Diploma in Accounting')), findsOneWidget);
    expect(find.text(_en.applySendingTo(3)), findsOneWidget);
    expect(find.text(_en.applyYourDetails), findsOneWidget);
    expect(find.text('Layla Al-Sayed'), findsOneWidget);
    expect(find.text(ltr('+20')), findsOneWidget);
    expect(find.text('1012345678'), findsOneWidget);
    expect(find.text(_en.applyAccountNote), findsOneWidget);
    // No message before Review is tapped.
    expect(find.byType(AppBanner), findsNothing);
    expectMinTapTarget(tester, find.byType(AppButton));
  });

  testWidgets('AP.8: an empty phone shows its message and the phone-only '
      "banner; Review doesn't open (US4 #2)", (tester) async {
    await pumpForm(tester);
    await tester.enterText(_input(_en.applyPhone), '');
    await tapReview(tester);
    expect(find.text(_en.applyFixCount(1)), findsOneWidget);
    expect(find.text(_en.applyFixPhoneEmpty), findsOneWidget);
    expect(find.text(_en.applyErrorPhoneEmpty), findsOneWidget);
    expect(reviews, 0);
  });

  testWidgets('an empty name and a bad number: "2 things to fix" and both '
      'messages', (tester) async {
    await pumpForm(tester);
    await tester.enterText(_input(_en.applyFullName), '   ');
    await tester.enterText(_input(_en.applyPhone), '12');
    await tapReview(tester);
    expect(find.text(_en.applyFixCount(2)), findsOneWidget);
    expect(find.text(_en.applyFixFields), findsOneWidget);
    expect(find.text(_en.applyErrorNameEmpty), findsOneWidget);
    expect(find.text(_en.errorPhoneInvalid), findsOneWidget);
    expect(reviews, 0);
  });

  testWidgets('a name of 102 characters is too long', (tester) async {
    await pumpForm(tester);
    await tester.enterText(_input(_en.applyFullName), 'a' * 102);
    await tapReview(tester);
    expect(find.text(_en.applyErrorNameTooLong), findsOneWidget);
  });

  testWidgets('fixing the field takes its message and the banner away', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.enterText(_input(_en.applyPhone), '');
    await tapReview(tester);
    await tester.enterText(_input(_en.applyPhone), '1012345678');
    await tester.pump();
    expect(find.byType(AppBanner), findsNothing);
    expect(find.text(_en.applyErrorPhoneEmpty), findsNothing);
  });

  testWidgets('valid: Review opens once, even on a quick double tap, and the '
      'values are kept for it', (tester) async {
    await pumpForm(tester);
    await tester.enterText(_input(_en.applyFullName), 'Layla A.');
    final review = find.widgetWithText(AppButton, _en.applyReview);
    reviewOpen = Completer();
    await tester.tap(review);
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(reviews, 1);
    reviewOpen?.complete(null);
    await tester.pumpAndSettle();
    expect(repository.draft?.fullName, 'Layla A.');
    expect(repository.draft?.phoneDigits, '1012345678');
  });

  testWidgets('Review sent the student back for the phone: it says to check '
      "it, in the app's words (FR-016)", (tester) async {
    await pumpForm(tester);
    reviewAnswer = {ApplyField.phone};
    await tapReview(tester);
    expect(find.text(_en.errorFieldRejected), findsOneWidget);
    expect(find.text(_en.applyFixCount(1)), findsOneWidget);
    expect(find.text(_en.applyFixFields), findsOneWidget);
  });

  testWidgets('× closes', (tester) async {
    await pumpForm(tester);
    await tester.tap(find.bySemanticsLabel(_en.actionClose));
    expect(closed, [1]);
  });

  testWidgets('the country code opens A.13; the pick shows and is kept', (
    tester,
  ) async {
    await pumpForm(tester);
    await tester.tap(find.text(ltr('+20')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jordan'));
    await tester.pumpAndSettle();
    expect(find.text(ltr('+962')), findsOneWidget);
    expect(repository.draft?.countryIso, 'JO');
  });

  testWidgets('a draft of the same student is shown as typed', (tester) async {
    await pumpForm(tester);
    await tester.enterText(_input(_en.applyFullName), 'Layla Kept');
    // The page goes and comes back, as after closing and Continue.
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpForm(tester);
    expect(find.text('Layla Kept'), findsOneWidget);
  });

  group('PTS 1: a long name at 360 x 640 @1.3 with both messages', () {
    for (final locale in ComponentLayout.locales) {
      testWidgets('no overflow, and Review stays on screen in '
          '${locale.languageCode}', (tester) async {
        repository.start(
          sampleSelection(
            count: 5,
            programme: ApplySamples.programme(name: longProgramme),
          ),
        );
        await pumpForm(
          tester,
          locale: locale,
          size: ComponentLayout.smallSize,
          textScale: ComponentLayout.largeTextScale,
        );
        final l10n = locale.languageCode == 'ar' ? _ar : _en;
        await tester.enterText(_input(l10n.applyFullName), '');
        await tester.enterText(_input(l10n.applyPhone), '');
        await tester.tap(find.widgetWithText(AppButton, l10n.applyReview));
        await tester.pumpAndSettle();
        expectNoOverflow(tester);
        expect(find.text(l10n.applyFixCount(2)), findsOneWidget);
        expect(find.text(ltr(longProgramme)), findsOneWidget);
        expect(
          tester.getRect(find.byType(AppButton)).bottom,
          lessThanOrEqualTo(ComponentLayout.smallSize.height),
        );
        expectMinTapTarget(tester, find.byType(AppButton));
      });
    }
  });

  testWidgets('ar: the × at the right, the step at the left', (tester) async {
    await pumpForm(tester, locale: const Locale('ar'));
    final close = tester.getCenter(find.bySemanticsLabel(_ar.actionClose)).dx;
    final step = tester.getCenter(find.text(_ar.stepCounterLtr(1, 2))).dx;
    expect(close, greaterThan(step));
  });

  testWidgets('ar: the step reads 1 / 2 left to right, with a clean label '
      '(T115)', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpForm(tester, locale: const Locale('ar'));
    expectCounterDrawnLeftToRight(
      tester,
      find.byType(AppAppBar),
      first: 1,
      second: 2,
    );
    expect(find.bySemanticsLabel('1 / 2'), findsOneWidget);
    handle.dispose();
  });
}
