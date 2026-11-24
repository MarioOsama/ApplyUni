import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/compare/data/comparison_store.dart';
import 'package:apply_uni_app/features/compare/data/repositories/comparison_repository_impl.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/add_to_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/remove_from_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/watch_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_button_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_button.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../../catalogue/catalogue_samples.dart';
import '../../compare_samples.dart';

/// A long programme name, to stress the label and the layout.
const String _longName = 'Bachelor of Mechanical Engineering with Honours';

final AppLocalizationsEn _en = AppLocalizationsEn();
final AppLocalizationsAr _ar = AppLocalizationsAr();

/// The button over the real cubit, use cases and store: a tap changes the
/// comparison, and the button and its messages follow it. A guest and a
/// signed-in student are the same here: nothing in the button reads the
/// session.
void main() {
  late ComparisonStore store;
  late CompareButtonCubit cubit;
  late Programme programme;
  var viewed = 0;

  setUp(() {
    viewed = 0;
    store = ComparisonStore();
    final base = CatalogueSamples.programme();
    programme = Programme(
      id: base.id,
      name: _longName,
      university: base.university,
      level: base.level,
      departmentId: base.departmentId,
      departmentName: base.departmentName,
    );
  });

  /// The cubit is made inside the test body: its streams must live in the
  /// test's fake-async zone, or its states arrive after the test pumps.
  void makeCubit() {
    final repository = ComparisonRepositoryImpl(store);
    cubit = CompareButtonCubit(
      addToComparison: AddToComparisonUseCase(repository),
      removeFromComparison: RemoveFromComparisonUseCase(repository),
      watchComparison: WatchComparisonUseCase(repository),
    );
    addTearDown(cubit.close);
  }

  Widget button(BuildContext context) => BlocProvider<CompareButtonCubit>.value(
    value: cubit,
    child: CompareButton(
      programme: programme,
      onViewComparison: () => viewed++,
    ),
  );

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) async {
    makeCubit();
    await pumpComponent(tester, button, locale: locale);
  }

  AppIconButton iconButton(WidgetTester tester) =>
      tester.widget<AppIconButton>(find.byType(AppIconButton));

  Future<void> tap(WidgetTester tester) async {
    await tester.tap(find.byType(AppIconButton));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the columns glyph, empty, and enabled', (tester) async {
    await pump(tester);
    expect(iconButton(tester).icon, AppIcons.columns3);
    expect(iconButton(tester).selected, isFalse);
    expect(iconButton(tester).onPressed, isNotNull);
  });

  testWidgets('starts filled when the programme is in the comparison', (
    tester,
  ) async {
    store.set(CompareSamples.comparison([programme.id]));
    await pump(tester);
    expect(iconButton(tester).selected, isTrue);
  });

  group('a guest (no session anywhere) adds and removes', () {
    testWidgets('a tap adds it: the button fills and C.4 shows "1 of 3" with '
        'View', (tester) async {
      await pump(tester);
      await tap(tester);

      expect(store.current.contains(programme.id), isTrue);
      expect(iconButton(tester).selected, isTrue);
      expect(find.text(_en.compareAdded(1)), findsOneWidget);
      expect(find.text(_en.compareView), findsOneWidget);
    });

    testWidgets('C.4 counts what is in: "3 of 3" for the third', (
      tester,
    ) async {
      store.set(CompareSamples.comparison([1, 2]));
      await pump(tester);
      await tap(tester);
      expect(find.text(_en.compareAdded(3)), findsOneWidget);
    });

    testWidgets('View calls onViewComparison once and hides the message', (
      tester,
    ) async {
      await pump(tester);
      await tap(tester);
      await tester.tap(find.text(_en.compareView));
      await tester.pumpAndSettle();

      expect(viewed, 1);
      expect(find.text(_en.compareAdded(1)), findsNothing);
    });

    testWidgets('a tap again removes it: the button empties and the removal '
        'note shows, with no View', (tester) async {
      await pump(tester);
      await tap(tester);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tap(tester);

      expect(store.current.contains(programme.id), isFalse);
      expect(iconButton(tester).selected, isFalse);
      expect(find.text(_en.compareRemoved), findsOneWidget);
      expect(find.text(_en.compareView), findsNothing);
    });

    testWidgets('adding again shows C.4 again (a new effect each time)', (
      tester,
    ) async {
      await pump(tester);
      await tap(tester);
      await tap(tester);
      await tap(tester);
      expect(find.text(_en.compareAdded(1)), findsOneWidget);
    });

    testWidgets('at 3: C.5 shows with View, nothing is added and the button '
        'stays empty', (tester) async {
      store.set(CompareSamples.comparison([1, 2, 3]));
      await pump(tester);
      await tap(tester);

      expect(find.text(_en.compareFull), findsOneWidget);
      expect(find.text(_en.compareView), findsOneWidget);
      expect(find.text(_en.compareAdded(3)), findsNothing);
      expect(store.current, CompareSamples.comparison([1, 2, 3]));
      expect(iconButton(tester).selected, isFalse);

      await tester.tap(find.text(_en.compareView));
      await tester.pumpAndSettle();
      expect(viewed, 1);
    });

    testWidgets('follows another change of the comparison (the Compare '
        "page's remove)", (tester) async {
      await pump(tester);
      await tap(tester);
      expect(iconButton(tester).selected, isTrue);

      store.set(CompareSamples.comparison([1, 2]));
      await tester.pumpAndSettle();
      expect(iconButton(tester).selected, isFalse);
    });
  });

  group('layout and semantics', () {
    testWidgets('EN and AR at 360 × 640 × 1.3 and the design size: no '
        'overflow, a 48 target, the announced label, in both states', (
      tester,
    ) async {
      for (final inComparison in [false, true]) {
        store.set(
          inComparison
              ? CompareSamples.comparison([programme.id])
              : CompareSamples.comparison([]),
        );
        makeCubit();
        await forEachLayout(tester, button, (layout) {
          expectNoOverflow(tester);
          expectMinTapTarget(tester, find.byType(AppIconButton));
          final name = ltr(_longName);
          final university = isolate(programme.university.name);
          expectLocalizedLabel(
            tester,
            find.byType(AppIconButton),
            en: inComparison
                ? _en.compareRemove(name, university)
                : _en.compareAdd(name),
            ar: inComparison
                ? _ar.compareRemove(name, university)
                : _ar.compareAdd(name),
          );
        });
      }
    });

    testWidgets('semantics: a tappable toggle that says whether it is on', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester);
      var data = tester
          .getSemantics(find.byType(AppIconButton))
          .getSemanticsData();
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isSelected, isFalse);
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      expect(data.label, contains(_en.compareAdd(ltr(_longName))));

      await tap(tester);
      data = tester.getSemantics(find.byType(AppIconButton)).getSemanticsData();
      expect(data.flagsCollection.isSelected, isTrue);
      expect(
        data.label,
        contains(
          _en.compareRemove(
            ltr(_longName),
            isolate(programme.university.name),
          ),
        ),
      );
      handle.dispose();
    });

    testWidgets('in Arabic at 360 × 640 × 1.3: C.4 and C.5 fit, and View '
        'is a 48 target', (tester) async {
      store.set(CompareSamples.comparison([1, 2]));
      makeCubit();
      await pumpComponent(
        tester,
        button,
        locale: const Locale('ar'),
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      await tap(tester);
      expect(find.text(_ar.compareAdded(3)), findsOneWidget);
      expectNoOverflow(tester);
      expectMinTapTarget(
        tester,
        find.widgetWithText(TextButton, _ar.compareView),
      );

      // Full now: C.5 replaces C.4.
      await tester.tap(find.text(_ar.compareView));
      await tester.pumpAndSettle();
      store.set(CompareSamples.comparison([1, 2, 3]));
      await tester.pumpAndSettle();
      await tap(tester);
      expect(find.text(_ar.compareFull), findsOneWidget);
      expectNoOverflow(tester);
    });
  });
}
