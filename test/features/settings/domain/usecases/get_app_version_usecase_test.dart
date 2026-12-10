import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/usecase/usecase.dart';
import 'package:apply_uni_app/features/settings/data/app_version_reader.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/get_app_version_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../../helpers/mocks.dart';

PackageInfo _info({String version = '1.0.0', String build = '12'}) =>
    PackageInfo(
      appName: 'ApplyUni',
      packageName: 'com.example.app',
      version: version,
      buildNumber: build,
    );

/// About's Version row (spec 009 T071, FR-049, research R14): the use case
/// over a reader, and the `package_info_plus` reader.
void main() {
  group('GetAppVersionUseCase', () {
    late MockAppVersionReader reader;
    late GetAppVersionUseCase useCase;

    setUp(() {
      reader = MockAppVersionReader();
      useCase = GetAppVersionUseCase(reader);
    });

    test('answers what the reader read', () async {
      when(() => reader.read()).thenAnswer((_) async => '1.0.0 (12)');

      expect(
        await useCase(const NoParams()),
        const Right<Failure, String>('1.0.0 (12)'),
      );
    });

    test(
      'a phone that cannot answer is an unknown failure, not a throw',
      () async {
        when(() => reader.read()).thenThrow(Exception('no platform'));

        expect(
          await useCase(const NoParams()),
          const Left<Failure, String>(Failure.unknown()),
        );
      },
    );
  });

  group('PackageInfoAppVersionReader', () {
    test('writes "version (build)"', () async {
      final reader = PackageInfoAppVersionReader(load: () async => _info());

      expect(await reader.read(), '1.0.0 (12)');
    });

    test('keeps a version with a suffix as it is', () async {
      final reader = PackageInfoAppVersionReader(
        load: () async => _info(version: '1.2.0-beta.1', build: '347'),
      );

      expect(await reader.read(), '1.2.0-beta.1 (347)');
    });

    test(
      'shows the version alone when the platform has no build number',
      () async {
        final reader = PackageInfoAppVersionReader(
          load: () async => _info(build: ''),
        );

        expect(await reader.read(), '1.0.0');
      },
    );

    test('a platform failure reaches the use case as a failure', () async {
      final useCase = GetAppVersionUseCase(
        PackageInfoAppVersionReader(load: () async => throw Exception('x')),
      );

      final result = await useCase(const NoParams());

      expect(result.isLeft(), isTrue);
    });
  });
}
