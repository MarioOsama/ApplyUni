import 'dart:async';

import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/heart_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/heart_button.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';
import '../../../catalogue/catalogue_samples.dart';

class _MockHeartCubit extends MockCubit<HeartState> implements HeartCubit {}

/// A long programme name, to stress the label and the layout.
const String _longName = 'Bachelor of Mechanical Engineering with Honours';

final AppLocalizationsEn _en = AppLocalizationsEn();
final AppLocalizationsAr _ar = AppLocalizationsAr();

void main() {
  late _MockHeartCubit cubit;
  late StreamController<HeartState> states;
  late Programme programme;
  var viewed = 0;

  setUpAll(() => registerFallbackValue(CatalogueSamples.programme()));

  setUp(() {
    viewed = 0;
    cubit = _MockHeartCubit();
    states = StreamController<HeartState>.broadcast();
    addTearDown(states.close);
    final base = CatalogueSamples.programme();
    programme = Programme(
      id: base.id,
      name: _longName,
      university: base.university,
      level: base.level,
      departmentId: base.departmentId,
      departmentName: base.departmentName,
    );
    when(() => cubit.toggle(any())).thenAnswer((_) async {});
  });

  void emit(HeartState state) => whenListen(
    cubit,
    states.stream,
    initialState: state,
  );

  Widget heart(BuildContext context) => BlocProvider<HeartCubit>.value(
    value: cubit,
    child: HeartButton(programme: programme, onViewSaved: () => viewed++),
  );

  Future<void> pump(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
  }) => pumpComponent(tester, heart, locale: locale);

  AppIconButton button(WidgetTester tester) =>
      tester.widget<AppIconButton>(find.byType(AppIconButton));

  group('a signed-in student', () {
    testWidgets('empty: a tap toggles the programme', (tester) async {
      emit(const HeartState(enabled: true));
      await pump(tester);

      expect(button(tester).selected, isFalse);
      await tester.tap(find.byType(AppIconButton));
      verify(() => cubit.toggle(programme)).called(1);
    });

    testWidgets('filled: the button is selected', (tester) async {
      emit(const HeartState(saved: true, enabled: true));
      await pump(tester);
      expect(button(tester).selected, isTrue);
    });

    testWidgets('disabled until the list loads and while a change is in '
        'flight: no tap reaches the cubit', (tester) async {
      for (final state in const [
        HeartState(),
        HeartState(saved: true),
      ]) {
        emit(state);
        await pump(tester);
        expect(button(tester).onPressed, isNull);
        await tester.tap(find.byType(AppIconButton), warnIfMissed: false);
        verifyNever(() => cubit.toggle(any()));
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });

    testWidgets('follows the cubit: it fills when the list says so', (
      tester,
    ) async {
      emit(const HeartState(enabled: true));
      await pump(tester);
      states.add(const HeartState(saved: true, enabled: true));
      await tester.pumpAndSettle();
      expect(button(tester).selected, isTrue);
    });

    testWidgets('EN and AR at 360 × 640 × 1.3 and the design size: no '
        'overflow, a 48 target, the announced label, empty and '
        'filled', (tester) async {
      for (final saved in [false, true]) {
        emit(HeartState(saved: saved, enabled: true));
        await forEachLayout(tester, heart, (layout) {
          expectNoOverflow(tester);
          expectMinTapTarget(tester, find.byType(AppIconButton));
          final name = ltr(_longName);
          expectLocalizedLabel(
            tester,
            find.byType(AppIconButton),
            en: saved ? _en.savedHeartRemove(name) : _en.savedHeartAdd(name),
            ar: saved ? _ar.savedHeartRemove(name) : _ar.savedHeartAdd(name),
          );
        });
      }
    });

    testWidgets('semantics: a toggle that says whether it is on, and the '
        'disabled one is not tappable', (tester) async {
      final handle = tester.ensureSemantics();
      emit(const HeartState(saved: true, enabled: true));
      await pump(tester);
      var data = tester
          .getSemantics(find.byType(AppIconButton))
          .getSemanticsData();
      expect(data.flagsCollection.isSelected, isTrue);
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);

      await tester.pumpWidget(const SizedBox.shrink());
      emit(const HeartState());
      await pump(tester);
      data = tester.getSemantics(find.byType(AppIconButton)).getSemanticsData();
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      handle.dispose();
    });
  });

  group('its messages go through the root messenger', () {
    Future<void> show(WidgetTester tester, HeartEffect effect) async {
      emit(const HeartState(enabled: true));
      await pump(tester);
      states.add(HeartState(enabled: true, effect: effect));
      await tester.pumpAndSettle();
    }

    testWidgets('F.7: "Saved to your programmes" with View, which calls '
        'onViewSaved once', (tester) async {
      await show(tester, HeartSaved());
      expect(find.text(_en.savedAdded), findsOneWidget);
      await tester.tap(find.text(_en.savedView));
      await tester.pumpAndSettle();
      expect(viewed, 1);
      expect(find.text(_en.savedAdded), findsNothing);
    });

    testWidgets('F.8 for a save: the message and Retry', (tester) async {
      var retried = 0;
      await show(tester, HeartFailed(removing: false, retry: () => retried++));
      expect(find.text(_en.savedSaveFailed), findsOneWidget);
      await tester.tap(find.text(_en.savedRetry));
      await tester.pumpAndSettle();
      expect(retried, 1);
    });

    testWidgets('F.8 for a removal reads as a removal', (tester) async {
      await show(tester, HeartFailed(removing: true, retry: () {}));
      expect(find.text(_en.savedRemoveFailed), findsOneWidget);
      expect(find.text(_en.savedSaveFailed), findsNothing);
    });

    testWidgets('offline: the offline line, with no action', (tester) async {
      await show(tester, HeartOffline());
      expect(find.text(_en.offlineBanner), findsOneWidget);
      expect(find.text(_en.savedRetry), findsNothing);
      expect(find.text(_en.savedView), findsNothing);
    });

    testWidgets('the programme left the catalogue: the notice names it', (
      tester,
    ) async {
      await show(tester, HeartProgrammeGone(_longName));
      expect(
        find.text(_en.leftCatalogueNotice(ltr(_longName))),
        findsOneWidget,
      );
    });

    testWidgets('a second effect of the same kind shows again', (
      tester,
    ) async {
      var retried = 0;
      await show(tester, HeartFailed(removing: false, retry: () => retried++));
      await tester.tap(find.text(_en.savedRetry));
      await tester.pumpAndSettle();
      expect(find.text(_en.savedSaveFailed), findsNothing);

      states.add(
        HeartState(
          enabled: true,
          effect: HeartFailed(removing: false, retry: () => retried += 10),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(_en.savedSaveFailed), findsOneWidget);
    });

    testWidgets('a state that only keeps the last effect shows nothing '
        'new', (tester) async {
      final effect = HeartSaved();
      emit(const HeartState(enabled: true));
      await pump(tester);
      states.add(HeartState(saved: true, enabled: true, effect: effect));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_en.savedView));
      await tester.pumpAndSettle();
      states.add(HeartState(saved: true, effect: effect));
      await tester.pumpAndSettle();
      expect(find.text(_en.savedAdded), findsNothing);
    });

    testWidgets('in Arabic, at 360 × 640 × 1.3: the messages fit', (
      tester,
    ) async {
      emit(const HeartState(enabled: true));
      await pumpComponent(
        tester,
        heart,
        locale: const Locale('ar'),
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      states.add(HeartState(enabled: true, effect: HeartSaved()));
      await tester.pumpAndSettle();
      expect(find.text(_ar.savedAdded), findsOneWidget);
      expectNoOverflow(tester);
      expectMinTapTarget(
        tester,
        find.widgetWithText(TextButton, _ar.savedView),
      );
    });
  });

  group('a guest', () {
    Future<void> pumpGuest(
      WidgetTester tester, {
      required VoidCallback onTap,
      Locale locale = const Locale('en'),
    }) => pumpComponent(
      tester,
      // No cubit above it: a guest's heart never reads one.
      (_) => HeartButton.guest(programme: programme, onGuestTap: onTap),
      locale: locale,
    );

    testWidgets('an empty heart that is enabled, and its tap asks '
        '(onGuestTap), with no cubit anywhere', (tester) async {
      var taps = 0;
      await pumpGuest(tester, onTap: () => taps++);
      expect(button(tester).selected, isFalse);
      expect(button(tester).onPressed, isNotNull);
      await tester.tap(find.byType(AppIconButton));
      expect(taps, 1);
    });

    testWidgets('EN and AR at 360 × 640 × 1.3: a 48 target and the "save" '
        'label', (tester) async {
      await forEachLayout(
        tester,
        (_) => HeartButton.guest(programme: programme, onGuestTap: () {}),
        (layout) {
          expectNoOverflow(tester);
          expectMinTapTarget(tester, find.byType(AppIconButton));
          expectLocalizedLabel(
            tester,
            find.byType(AppIconButton),
            en: _en.savedHeartAdd(ltr(_longName)),
            ar: _ar.savedHeartAdd(ltr(_longName)),
          );
        },
      );
    });
  });
}
