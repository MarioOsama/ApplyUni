import 'package:apply_uni_app/app/di/settings_dependencies.dart';
import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/features/settings/domain/entities/contact_target.dart';
import 'package:apply_uni_app/features/settings/domain/repositories/contact_launcher.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_contact_point_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

import '../../helpers/fake_url_launcher.dart';
import '../../helpers/mocks.dart';

void main() {
  test('the reach-us launcher and use case are lazy singletons over '
      'the logger', () async {
    final platform = installFakeUrlLauncher();
    final locator = GetIt.asNewInstance();
    addTearDown(locator.reset);
    locator.registerLazySingleton<AppLogger>(MockAppLogger.new);

    registerSettingsDependencies(locator);

    expect(locator<ContactLauncher>(), same(locator<ContactLauncher>()));
    final useCase = locator<OpenContactPointUseCase>();
    expect(useCase, same(locator<OpenContactPointUseCase>()));
    expect(
      await useCase(const ContactTarget.call('+97145850528')),
      const ContactOpened(),
    );
    expect(platform.launches, hasLength(1));
  });
}
