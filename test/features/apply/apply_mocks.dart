import 'package:apply_uni_app/features/apply/domain/repositories/apply_repository.dart';
import 'package:apply_uni_app/features/apply/domain/repositories/selection_repository.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/check_duplicates_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/clear_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_arrived_application_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_missing_universities_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/find_offerings_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_past_applications_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_programme_labels_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/preview_switch_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/refresh_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/remove_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/start_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/submit_application_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/switch_programme_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/toggle_university_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/watch_selection_usecase.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/pick_universities_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/catalogue_params.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_lookup.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';

import '../catalogue/catalogue_mocks.dart';
import 'apply_samples.dart';

/// Mocks of the apply feature's contracts and use cases (spec 006).
class MockSelectionRepository extends Mock implements SelectionRepository {}

/// See [ApplyRepository].
class MockApplyRepository extends Mock implements ApplyRepository {}

/// See [FindOfferingsUseCase].
class MockFindOfferingsUseCase extends Mock implements FindOfferingsUseCase {}

/// See [StartSelectionUseCase].
class MockStartSelectionUseCase extends Mock implements StartSelectionUseCase {}

/// See [ToggleUniversityUseCase].
class MockToggleUniversityUseCase extends Mock
    implements ToggleUniversityUseCase {}

/// See [WatchSelectionUseCase].
class MockWatchSelectionUseCase extends Mock implements WatchSelectionUseCase {}

/// See [ClearSelectionUseCase].
class MockClearSelectionUseCase extends Mock implements ClearSelectionUseCase {}

/// See [RefreshSelectionUseCase].
class MockRefreshSelectionUseCase extends Mock
    implements RefreshSelectionUseCase {}

/// See [PickUniversitiesCubit].
class MockPickUniversitiesCubit extends MockCubit<PickUniversitiesState>
    implements PickUniversitiesCubit {}

/// See [RemoveUniversityUseCase].
class MockRemoveUniversityUseCase extends Mock
    implements RemoveUniversityUseCase {}

/// See [GetProgrammeLabelsUseCase].
class MockGetProgrammeLabelsUseCase extends Mock
    implements GetProgrammeLabelsUseCase {}

/// See [SelectionCubit].
class MockSelectionCubit extends MockCubit<SelectionState>
    implements SelectionCubit {}

/// See [SubmitApplicationUseCase].
class MockSubmitApplicationUseCase extends Mock
    implements SubmitApplicationUseCase {}

/// See [FindMissingUniversitiesUseCase].
class MockFindMissingUniversitiesUseCase extends Mock
    implements FindMissingUniversitiesUseCase {}

/// See [PreviewSwitchUseCase].
class MockPreviewSwitchUseCase extends Mock implements PreviewSwitchUseCase {}

/// See [SwitchProgrammeUseCase].
class MockSwitchProgrammeUseCase extends Mock
    implements SwitchProgrammeUseCase {}

/// See [GetPastApplicationsUseCase].
class MockGetPastApplicationsUseCase extends Mock
    implements GetPastApplicationsUseCase {}

/// See [CheckDuplicatesUseCase].
class MockCheckDuplicatesUseCase extends Mock
    implements CheckDuplicatesUseCase {}

/// See [FindArrivedApplicationUseCase].
class MockFindArrivedApplicationUseCase extends Mock
    implements FindArrivedApplicationUseCase {}

/// A programme lookup for Review (FR-034) that finds every programme, so a
/// test that isn't about a programme leaving the catalogue is unaffected.
MockGetProgrammeUseCase programmeStillListed() {
  registerFallbackValue(const ProgrammeParams(programmeId: 0));
  final getProgramme = MockGetProgrammeUseCase();
  when(() => getProgramme(any())).thenAnswer(
    (_) async => Right(ProgrammeFound(ApplySamples.programme(), null)),
  );
  return getProgramme;
}
