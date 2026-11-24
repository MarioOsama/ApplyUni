import 'package:apply_uni_app/features/compare/domain/repositories/comparison_repository.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/add_to_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/remove_from_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/replace_comparison_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/update_compared_programme_usecase.dart';
import 'package:apply_uni_app/features/compare/domain/usecases/watch_comparison_usecase.dart';
import 'package:mocktail/mocktail.dart';

/// Mocks of the compare feature's contract and use cases (spec 006).
class MockComparisonRepository extends Mock implements ComparisonRepository {}

/// See [AddToComparisonUseCase].
class MockAddToComparisonUseCase extends Mock
    implements AddToComparisonUseCase {}

/// See [RemoveFromComparisonUseCase].
class MockRemoveFromComparisonUseCase extends Mock
    implements RemoveFromComparisonUseCase {}

/// See [WatchComparisonUseCase].
class MockWatchComparisonUseCase extends Mock
    implements WatchComparisonUseCase {}

/// See [UpdateComparedProgrammeUseCase].
class MockUpdateComparedProgrammeUseCase extends Mock
    implements UpdateComparedProgrammeUseCase {}

/// See [ReplaceComparisonUseCase].
class MockReplaceComparisonUseCase extends Mock
    implements ReplaceComparisonUseCase {}
