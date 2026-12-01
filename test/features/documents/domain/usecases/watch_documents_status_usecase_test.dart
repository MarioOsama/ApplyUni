import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/repositories/documents_repository.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_documents_status_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements DocumentsRepository {}

void main() {
  test('passes the repository status changes through, in order', () async {
    final repository = _MockRepository();
    final controller = StreamController<DocumentsStatus>.broadcast();
    addTearDown(controller.close);
    when(() => repository.statusChanges).thenAnswer((_) => controller.stream);
    final useCase = WatchDocumentsStatusUseCase(repository);

    final seen = <DocumentsStatus>[];
    final subscription = useCase(const NoParams()).listen(seen.add);
    addTearDown(subscription.cancel);

    const first = DocumentsStatus(complete: false);
    const second = DocumentsStatus(complete: true);
    controller
      ..add(first)
      ..add(second);
    await Future<void>.delayed(Duration.zero);

    expect(seen, [first, second]);
  });

  test('replays nothing to a listener that subscribes late', () async {
    final repository = _MockRepository();
    final controller = StreamController<DocumentsStatus>.broadcast();
    addTearDown(controller.close);
    when(() => repository.statusChanges).thenAnswer((_) => controller.stream);
    final useCase = WatchDocumentsStatusUseCase(repository);

    controller.add(const DocumentsStatus(complete: true));
    await Future<void>.delayed(Duration.zero);
    final seen = <DocumentsStatus>[];
    final subscription = useCase(const NoParams()).listen(seen.add);
    addTearDown(subscription.cancel);
    await Future<void>.delayed(Duration.zero);

    expect(seen, isEmpty);
  });
}
