import 'package:apply_uni_app/features/settings/data/contact_launcher.dart';
import 'package:apply_uni_app/features/settings/domain/entities/contact_target.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_contact_point_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../../helpers/fake_url_launcher.dart';
import '../../../../helpers/mocks.dart';

/// Reach us (spec 009 US8, T063): the use case over the real `url_launcher`
/// adapter and a fake platform, so the URIs and modes are the ones a phone
/// would get.
void main() {
  late FakeUrlLauncher platform;
  late MockAppLogger logger;
  late OpenContactPointUseCase useCase;

  setUp(() {
    platform = installFakeUrlLauncher();
    logger = MockAppLogger();
    useCase = OpenContactPointUseCase(UrlContactLauncher(logger: logger));
  });

  test('WhatsApp opens wa.me with the digits, in a non-browser app', () async {
    final outcome = await useCase(
      const ContactTarget.whatsApp('+966535233261'),
    );

    expect(outcome, const ContactOpened());
    expect(platform.launches, hasLength(1));
    final (url, options) = platform.launches.single;
    expect(url, 'https://wa.me/966535233261');
    expect(options.mode, PreferredLaunchMode.externalNonBrowserApplication);
  });

  test('Call opens tel: with the E.164 number, externally', () async {
    final outcome = await useCase(const ContactTarget.call('+97145850528'));

    expect(outcome, const ContactOpened());
    final (url, options) = platform.launches.single;
    expect(url, 'tel:+97145850528');
    expect(options.mode, PreferredLaunchMode.externalApplication);
  });

  test('Email opens mailto: with the address, externally', () async {
    final outcome = await useCase(
      const ContactTarget.email('contact@applyuni.com'),
    );

    expect(outcome, const ContactOpened());
    final (url, options) = platform.launches.single;
    expect(url, 'mailto:contact@applyuni.com');
    expect(options.mode, PreferredLaunchMode.externalApplication);
  });

  test('it never asks canLaunchUrl, so no query entries decide', () async {
    await useCase(const ContactTarget.call('+97145850528'));

    expect(platform.checks, isEmpty);
  });

  for (final target in const [
    ContactTarget.whatsApp('+201118555757'),
    ContactTarget.call('+201118555757'),
    ContactTarget.email('contact@applyuni.com'),
  ]) {
    test(
      'a false answer for ${target.channel.name} is could-not-open',
      () async {
        platform.result = false;

        expect(await useCase(target), ContactCouldNotOpen(target));
      },
    );

    test('a throw for ${target.channel.name} is could-not-open, and only '
        'its type is logged', () async {
      platform.launchError = Exception('+201118555757 secret');

      expect(await useCase(target), ContactCouldNotOpen(target));
      final logged = verify(() => logger.warning(captureAny())).captured;
      expect(logged.single, isNot(contains('secret')));
      expect(logged.single, isNot(contains('+2011')));
    });
  }
}
