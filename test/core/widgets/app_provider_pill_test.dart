import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/theme/app_provider_brand.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/app_provider_pill.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

Finder get _pill => find.byType(AppProviderPill);

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find
                  .descendant(of: _pill, matching: find.byType(DecoratedBox))
                  .first,
            )
            .decoration
        as BoxDecoration;

void main() {
  for (final provider in SocialProvider.values) {
    testWidgets('${provider.name}: no overflow in en and ar at every layout, '
        'a long label wraps instead of clipping', (tester) async {
      await forEachLayout(
        tester,
        (context) => Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppProviderPill(
            provider: provider,
            label: Localizations.localeOf(context).languageCode == 'ar'
                ? 'تم الدخول باستخدام ${provider.name}'
                : 'Signed in with ${provider.name} and a rather long label',
          ),
        ),
        (layout) {
          expectNoOverflow(tester);
          expect(
            tester.getSize(_pill).height,
            greaterThanOrEqualTo(AppSizes.providerPillHeight),
          );
        },
      );
    });
  }

  testWidgets('Google is white with a hairline, Apple is black without', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (context) => const Column(
        children: [
          AppProviderPill(provider: SocialProvider.google, label: 'Google'),
        ],
      ),
    );
    final google = _decoration(tester);
    expect(google.color, AppProviderBrand.googleFill);
    expect(google.border, isNotNull);

    await pumpComponent(
      tester,
      (context) => const Column(
        children: [
          AppProviderPill(provider: SocialProvider.apple, label: 'Apple'),
        ],
      ),
    );
    final apple = _decoration(tester);
    expect(apple.color, AppProviderBrand.appleFill);
    expect(apple.border, isNull);
  });

  testWidgets('screen readers hear the label once, and it is not a '
      'button', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (context) => const AppProviderPill(
        provider: SocialProvider.google,
        label: 'Signed in with Google',
      ),
    );

    expect(find.bySemanticsLabel('Signed in with Google'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Signed in with Google')),
      isNot(matchesSemantics(isButton: true)),
    );
    handle.dispose();
  });
}
