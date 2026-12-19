// The shell's bottom slot on the Saved tab (spec 006 US8, F.2): the Compare
// bar in place of the tab bar while picking, the tab bar otherwise, and the
// SavedCubit read only for a signed-in student.
import 'dart:async';

import 'package:apply_uni_app/app/router/saved_pick_bottom.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_compare_bar.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../features/auth/auth_samples.dart';
import '../../helpers/component_harness.dart';
import '../../helpers/pump_app.dart';

class _MockAuthBloc extends MockBloc<AuthEvent, AuthState>
    implements AuthBloc {}

class _MockSavedCubit extends MockCubit<SavedListState> implements SavedCubit {}

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

const AuthState _signedIn = AuthState.authenticated(student: sampleStudent);

const SavedListState _picking = SavedListState(
  status: SavedListStatus.loaded,
  picking: true,
);

void main() {
  late _MockAuthBloc auth;
  late StreamController<AuthState> authStates;
  late _MockSavedCubit saved;
  late StreamController<SavedListState> savedStates;
  late int created;

  setUp(() {
    authStates = StreamController<AuthState>.broadcast();
    savedStates = StreamController<SavedListState>.broadcast();
    addTearDown(authStates.close);
    addTearDown(savedStates.close);
    auth = _MockAuthBloc();
    saved = _MockSavedCubit();
    created = 0;
  });

  /// The slot as the shell builds it, with the auth state and the Saved
  /// list state it starts from. [created] counts how often the lazy
  /// SavedCubit is made.
  Future<void> pumpSlot(
    WidgetTester tester, {
    required AuthState signedAs,
    SavedListState list = const SavedListState(status: SavedListStatus.loaded),
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
  }) async {
    whenListen(auth, authStates.stream, initialState: signedAs);
    whenListen(saved, savedStates.stream, initialState: list);
    await tester.pumpApp(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>.value(value: auth),
          BlocProvider<SavedCubit>(
            create: (_) {
              created++;
              return saved;
            },
          ),
        ],
        child: const Scaffold(
          bottomNavigationBar: SavedPickBottom(
            tabBar: SizedBox(key: Key('tabs'), height: 80),
          ),
        ),
      ),
      locale: locale,
      size: size,
      textScale: textScale,
    );
  }

  final tabs = find.byKey(const Key('tabs'));

  testWidgets('a guest sees the tab bar and the SavedCubit is never made', (
    tester,
  ) async {
    await pumpSlot(tester, signedAs: const AuthState.guest());

    expect(tabs, findsOneWidget);
    expect(find.byType(SavedCompareBar), findsNothing);
    expect(created, 0);
  });

  testWidgets('a signed-in student who is not picking sees the tab bar', (
    tester,
  ) async {
    await pumpSlot(tester, signedAs: _signedIn);

    expect(tabs, findsOneWidget);
    expect(find.byType(AppActionBar), findsNothing);
  });

  testWidgets('picking swaps the tab bar for the Compare bar, and ending it '
      'swaps it back', (tester) async {
    await pumpSlot(tester, signedAs: _signedIn);

    savedStates.add(_picking);
    await tester.pumpAndSettle();
    expect(tabs, findsNothing);
    expect(find.byType(SavedCompareBar), findsOneWidget);
    expect(find.text(_en.savedCompareCount(0)), findsOneWidget);

    savedStates.add(_picking.copyWith(picked: [1, 2]));
    await tester.pumpAndSettle();
    expect(find.text(_en.savedCompareCount(2)), findsOneWidget);
    expect(
      tester.widget<AppButton>(find.byType(AppButton)).onPressed,
      isNotNull,
    );

    savedStates.add(const SavedListState(status: SavedListStatus.loaded));
    await tester.pumpAndSettle();
    expect(tabs, findsOneWidget);
    expect(find.byType(SavedCompareBar), findsNothing);
  });

  testWidgets('signing out while picking puts the tab bar back', (
    tester,
  ) async {
    await pumpSlot(tester, signedAs: _signedIn, list: _picking);
    expect(tabs, findsNothing);

    authStates.add(const AuthState.unauthenticated());
    await tester.pumpAndSettle();

    expect(tabs, findsOneWidget);
    expect(find.byType(SavedCompareBar), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the bar presses through to SavedCubit.compare', (tester) async {
    await pumpSlot(
      tester,
      signedAs: _signedIn,
      list: _picking.copyWith(picked: [1, 2]),
    );
    var called = 0;
    when(() => saved.compare(any())).thenAnswer((_) async => called++);

    await tester.tap(find.byType(AppButton));
    await tester.pump();

    expect(called, 1);
  });

  for (final locale in const [Locale('en'), Locale('ar')]) {
    testWidgets('${locale.languageCode}: no overflow at 360 x 640 @1.3', (
      tester,
    ) async {
      await pumpSlot(
        tester,
        signedAs: _signedIn,
        list: _picking.copyWith(picked: [1, 2, 3]),
        locale: locale,
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );

      expectNoOverflow(tester);
      expect(
        tester.getRect(find.byType(AppActionBar)).bottom,
        moreOrLessEquals(ComponentLayout.smallSize.height),
      );
    });
  }
}
