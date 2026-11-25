import 'package:apply_uni_app/app/di/applications_dependencies.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  test('registers nothing yet, and does not throw (user story 1 fills it)', () {
    final locator = GetIt.asNewInstance();
    addTearDown(locator.reset);

    expect(() => registerApplicationsDependencies(locator), returnsNormally);
    // Calling it twice is harmless too: nothing is registered to clash.
    expect(() => registerApplicationsDependencies(locator), returnsNormally);
  });
}
