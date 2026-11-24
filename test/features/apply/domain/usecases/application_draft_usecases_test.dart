import 'package:apply_uni_app/features/apply/data/repositories/selection_repository_impl.dart';
import 'package:apply_uni_app/features/apply/data/selection_store.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/get_application_draft_usecase.dart';
import 'package:apply_uni_app/features/apply/domain/usecases/save_application_draft_usecase.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../apply_samples.dart';

const _draft = ApplicationDraft(
  ownerUserId: 'user-1',
  fullName: 'Layla Hassan',
  phoneDigits: '1012345678',
);

void main() {
  late SelectionRepositoryImpl repository;
  late GetApplicationDraftUseCase getDraft;
  late SaveApplicationDraftUseCase saveDraft;

  setUp(() {
    repository = SelectionRepositoryImpl(SelectionStore());
    getDraft = GetApplicationDraftUseCase(repository);
    saveDraft = SaveApplicationDraftUseCase(repository);
  });

  test('with a selection: the saved draft reads back', () {
    repository.start(ApplySamples.selection());
    expect(getDraft(), isNull);
    saveDraft(_draft);
    expect(getDraft(), _draft);
  });

  test('without a selection nothing is kept', () {
    saveDraft(_draft);
    expect(getDraft(), isNull);
  });

  test('clearing the selection drops the draft', () {
    repository.start(ApplySamples.selection());
    saveDraft(_draft);
    repository.clear();
    expect(getDraft(), isNull);
  });
}
