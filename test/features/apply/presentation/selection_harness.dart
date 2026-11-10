import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/apply/domain/entities/programme_labels.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/component_harness.dart';
import '../../../helpers/pump_app.dart';
import '../apply_mocks.dart';
import '../apply_samples.dart';

/// The longest programme name the page tests use.
const String longProgramme = 'Bachelor of Mechanical Engineering with Honours';

/// A selection of [count] universities (ids 1…count), each named [name] when
/// given, of [programme] (by default "Diploma in Accounting").
Selection sampleSelection({
  int count = 3,
  String? name,
  Programme? programme,
  String? fee = '5800',
}) {
  final subject = programme ?? ApplySamples.programme(fee: fee);
  return Selection(
    subject: subject,
    startUniversityId: 1,
    universities: [
      for (var id = 1; id <= count; id++)
        Offering(
          universityId: id,
          universityName: name ?? 'University $id',
          location: 'Malaysia',
          isListed: true,
          programme: ApplySamples.programme(
            id: 100 + id,
            universityId: id,
            name: subject.name,
            fee: fee,
          ),
        ),
    ],
  );
}

/// The selection bar, U.7's card and the sheet over a real store, so a
/// removal flows back to every widget as in the app.
class SelectionHarness {
  /// Creates the harness; [labels] is what the sheet's labels read gives.
  SelectionHarness({ProgrammeLabels labels = ProgrammeLabels.none})
    : _labels = labels;

  final ProgrammeLabels _labels;

  /// The selection.
  final SelectionRepositoryImpl repository = SelectionRepositoryImpl(
    SelectionStore(),
  );

  SelectionCubit? _cubit;

  /// The cubit the widgets read. Made on first use, so inside the test's
  /// body (its fake async zone delivers the selection's changes) and from
  /// the selection as the test set it up.
  SelectionCubit get cubit => _cubit ??= _makeCubit();

  SelectionCubit _makeCubit() {
    final getLabels = MockGetProgrammeLabelsUseCase();
    when(getLabels.call).thenAnswer((_) async => _labels);
    return SelectionCubit(
      watchSelection: WatchSelectionUseCase(repository),
      removeUniversity: RemoveUniversityUseCase(repository),
      clearSelection: ClearSelectionUseCase(repository),
      getLabels: getLabels,
    );
  }

  /// The router of the last [pump].
  late GoRouter router;

  /// Pumps [page] at `/explore` under the cubit, with stand-ins for Pick
  /// universities. [bottomInset] is the phone's home-indicator inset.
  Future<void> pump(
    WidgetTester tester,
    WidgetBuilder page, {
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
    double bottomInset = 0,
  }) async {
    tester.view.padding = FakeViewPadding(bottom: bottomInset);
    addTearDown(tester.view.resetPadding);
    router = GoRouter(
      initialLocation: AppRoutes.explorePath,
      routes: [
        GoRoute(
          path: AppRoutes.explorePath,
          builder: (_, _) => BlocProvider<SelectionCubit>.value(
            value: cubit,
            child: Builder(builder: page),
          ),
          routes: [
            GoRoute(
              path: 'pick-universities',
              builder: (_, _) => const Scaffold(body: Text('Pick')),
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(
      router,
      locale: locale,
      size: size,
      textScale: textScale,
    );
  }

  /// Closes the cubit, if one was made.
  Future<void> dispose() async => _cubit?.close();
}
