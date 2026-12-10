import 'package:apply_uni_app/core/config/app_links.dart';
import 'package:apply_uni_app/features/settings/data/link_launcher.dart';
import 'package:apply_uni_app/features/settings/domain/entities/link_target.dart';
import 'package:apply_uni_app/features/settings/domain/usecases/open_link_usecase.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import '../../../../helpers/fake_url_launcher.dart';

/// Privacy policy, Terms of use and Rate (spec 009 T070, T071, FR-047,
/// FR-048): the use case over the real `url_launcher` adapter and a fake
/// platform, so the URLs and modes are the ones a phone would get.
void main() {
  late FakeUrlLauncher platform;
  late OpenLinkUseCase useCase;

  setUp(() {
    platform = installFakeUrlLauncher();
    useCase = const OpenLinkUseCase(UrlLinkLauncher());
  });

  test('Privacy policy opens in the in-app browser', () async {
    final opened = await useCase(LinkTarget.inApp(AppLinks.privacyPolicy));

    expect(opened, isTrue);
    final (url, options) = platform.launches.single;
    expect(url, AppLinks.privacyPolicy.toString());
    expect(options.mode, PreferredLaunchMode.inAppBrowserView);
  });

  test('Terms of use opens in the in-app browser', () async {
    final opened = await useCase(LinkTarget.inApp(AppLinks.terms));

    expect(opened, isTrue);
    final (url, options) = platform.launches.single;
    expect(url, AppLinks.terms.toString());
    expect(options.mode, PreferredLaunchMode.inAppBrowserView);
  });

  test('the store page opens outside the app', () async {
    final page = Uri.parse('https://play.google.com/store/apps/details?id=x');

    final opened = await useCase(LinkTarget.external(page));

    expect(opened, isTrue);
    final (url, options) = platform.launches.single;
    expect(url, page.toString());
    expect(options.mode, PreferredLaunchMode.externalApplication);
  });

  test('a page nobody can open answers false', () async {
    platform.result = false;

    expect(await useCase(LinkTarget.inApp(AppLinks.terms)), isFalse);
  });

  test('a launcher that throws answers false, never throws', () async {
    platform.launchError = Exception('no browser');

    expect(await useCase(LinkTarget.inApp(AppLinks.terms)), isFalse);
  });

  test('LinkTarget compares by address and mode', () {
    expect(
      LinkTarget.inApp(AppLinks.terms),
      LinkTarget.inApp(AppLinks.terms),
    );
    expect(
      LinkTarget.inApp(AppLinks.terms),
      isNot(LinkTarget.external(AppLinks.terms)),
    );
  });
}
