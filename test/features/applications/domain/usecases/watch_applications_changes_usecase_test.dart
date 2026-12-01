import 'dart:async';

import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/applications/domain/usecases/watch_applications_changes_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../applications_mocks.dart';

void main() {
  test("is the repository's changes stream", () async {
    final repository = MockApplicationsRepository();
    final controller = StreamController<void>.broadcast();
    when(() => repository.changes).thenAnswer((_) => controller.stream);
    final useCase = WatchApplicationsChangesUseCase(repository);

    var heard = 0;
    final sub = useCase(const NoParams()).listen((_) => heard++);
    controller.add(null);
    await Future<void>.delayed(Duration.zero);

    expect(heard, 1);
    await sub.cancel();
    await controller.close();
  });
}
