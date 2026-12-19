/// RTL and bidi audit, part 2: the mirrored primary gradient and icon
/// mirroring (spec 002, T091, US5 #6, FR-045).
///
/// The gradient is read from the decoration in the rendered tree and a
/// mirrored icon from the transform around it: `AppGradients.primary`
/// alone would pass even if a button stopped using it. The mirroring checks
/// also run in `en` as the negative control, so none can pass vacuously.
library;

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/src/provider_logo.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/component_harness.dart';

const _ar = Locale('ar');
const _en = Locale('en');

/// The gradients of every decoration under [of]: box and shape decorations.
List<Gradient> _gradients(WidgetTester tester, Finder of) {
  final boxes = tester.widgetList<DecoratedBox>(
    find.descendant(of: of, matching: find.byType(DecoratedBox)),
  );
  final gradients = <Gradient>[];
  for (final box in boxes) {
    final decoration = box.decoration;
    final gradient = switch (decoration) {
      BoxDecoration() => decoration.gradient,
      ShapeDecoration() => decoration.gradient,
      _ => null,
    };
    if (gradient != null) gradients.add(gradient);
  }
  return gradients;
}

/// Expects exactly one primary gradient under [of], directional, and
/// resolving to the mirrored corners for the pumped [direction].
void _expectPrimaryGradient(
  WidgetTester tester,
  Finder of,
  TextDirection direction,
) {
  final gradients = _gradients(tester, of);
  expect(gradients, hasLength(1), reason: 'one gradient surface expected');
  final gradient = gradients.single as LinearGradient;
  expect(gradient.begin, AlignmentDirectional.topStart);
  expect(gradient.end, AlignmentDirectional.bottomEnd);
  final (begin, end) = direction == TextDirection.rtl
      ? (Alignment.topRight, Alignment.bottomLeft)
      : (Alignment.topLeft, Alignment.bottomRight);
  expect(gradient.begin.resolve(direction), begin);
  expect(gradient.end.resolve(direction), end);
}

/// Whether [icon] is drawn mirrored inside [of].
///
/// `Icon` wraps its glyph in a `Transform` that scales x by -1 when the
/// glyph has `matchTextDirection` and the text direction is RTL, so the
/// transform is a descendant of the `Icon`, not an ancestor.
bool _mirrored(Finder of, IconData icon) => find
    .descendant(
      of: find.descendant(of: of, matching: find.byIcon(icon)),
      matching: find.byWidgetPredicate(
        (w) => w is Transform && w.transform.storage[0] < 0,
      ),
    )
    .evaluate()
    .isNotEmpty;

void main() {
  group('the primary gradient is mirrored in RTL', () {
    final surfaces = <String, Widget Function()>{
      'AppButton.primary': () =>
          AppButton.primary(label: 'Go', onPressed: () {}),
      'AppActionBar.primary': () =>
          AppActionBar.primary(label: 'Go', onPressed: () {}),
      'AppEmptyState primary': () => AppEmptyState(
        icon: AppIcons.search,
        title: 'T',
        body: 'B',
        primaryLabel: 'Go',
        onPrimary: () {},
      ),
    };
    for (final MapEntry(:key, :value) in surfaces.entries) {
      testWidgets('$key: top-right to bottom-left in ar, mirrored in en', (
        tester,
      ) async {
        for (final locale in [_ar, _en]) {
          await pumpComponent(
            tester,
            (_) => value(),
            locale: locale,
            gutter: false,
          );
          final direction = locale == _ar
              ? TextDirection.rtl
              : TextDirection.ltr;
          _expectPrimaryGradient(tester, find.byType(Scaffold), direction);
        }
      });
    }
  });

  group('icon mirroring', () {
    testWidgets('directional chevrons mirror in ar and not in en', (
      tester,
    ) async {
      final cases = <String, (Widget Function(), IconData)>{
        'back bar': (
          () => AppAppBar.back(title: 'T', onBack: () {}),
          AppIcons.chevronLeft,
        ),
        'row chevron': (
          () => const AppListRow(
            title: 'T',
            leading: AppRowLeading.none,
            trailing: AppRowTrailing.chevron,
          ),
          AppIcons.chevronRight,
        ),
        'university card chevron': (
          () => const AppUniversityCard.full(
            name: 'APU',
            country: 'UK',
            stats: [
              (label: 'a', value: '1'),
              (label: 'b', value: '2'),
              (label: 'c', value: '3'),
            ],
          ),
          AppIcons.chevronRight,
        ),
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        final (build, icon) = value;
        for (final locale in [_ar, _en]) {
          await pumpComponent(
            tester,
            (_) => build(),
            locale: locale,
            gutter: false,
          );
          expect(find.byIcon(icon), findsOneWidget, reason: key);
          expect(
            _mirrored(find.byType(Scaffold), icon),
            locale == _ar,
            reason: '$key in ${locale.languageCode}',
          );
        }
      }
    });

    testWidgets('non-directional icons never mirror', (tester) async {
      final cases = <String, (Widget Function(), IconData)>{
        'trailing heart': (
          () => const AppListRow(
            title: 'T',
            leading: AppRowLeading.none,
            trailing: AppRowTrailing.heart,
          ),
          AppIcons.heart,
        ),
        'action bar heart': (
          () => AppActionBar.primary(
            label: 'Go',
            onPressed: () {},
            onSave: () {},
          ),
          AppIcons.heart,
        ),
        'root bar bell': (
          () => const AppAppBar.root(
            title: 'T',
            languageLabel: 'EN',
            hasUnread: true,
          ),
          AppIcons.bell,
        ),
        // Spec 009 (T076): the mark of a row that leaves the app, and the
        // link between the two logos of Link account, point nowhere.
        'external row mark': (
          () => const AppListRow(
            title: 'T',
            leading: AppRowLeading.none,
            trailing: AppRowTrailing.external,
          ),
          AppIcons.externalLink,
        ),
        'external value row mark': (
          () => const AppListRow(
            title: 'T',
            leading: AppRowLeading.none,
            trailing: AppRowTrailing.externalValue('On'),
          ),
          AppIcons.externalLink,
        ),
        'link logos link icon': (
          () => const AppProviderLinkLogos(
            provider: SocialProvider.google,
            label: 'Google and ApplyUni',
          ),
          AppIcons.link2,
        ),
        'phone field chevron down': (
          () => AppPhoneField(
            label: 'P',
            countryCode: '+20',
            onCountryCodeTap: () {},
          ),
          AppIcons.chevronDown,
        ),
      };
      for (final MapEntry(:key, :value) in cases.entries) {
        final (build, icon) = value;
        for (final locale in [_ar, _en]) {
          await pumpComponent(
            tester,
            (_) => build(),
            locale: locale,
            gutter: false,
          );
          expect(find.byIcon(icon), findsOneWidget, reason: key);
          expect(
            _mirrored(find.byType(Scaffold), icon),
            isFalse,
            reason: '$key in ${locale.languageCode}',
          );
        }
      }
    });
  });

  // Spec 009 (T076): the provider's logo leads the label of a button, and
  // the provider's tile leads the pair of Link account, on the start side.
  group('provider logos sit on the start side', () {
    testWidgets('the logo leads the label of a provider button', (
      tester,
    ) async {
      for (final provider in SocialProvider.values) {
        for (final locale in [_ar, _en]) {
          await pumpComponent(
            tester,
            (_) => AppProviderButton(
              provider: provider,
              label: 'Continue with ${provider.name}',
              onPressed: () {},
            ),
            locale: locale,
            gutter: false,
          );
          final logo = tester.getCenter(find.byType(ProviderLogo)).dx;
          final label = tester.getCenter(find.textContaining('Continue')).dx;
          expect(
            locale == _ar ? logo > label : logo < label,
            isTrue,
            reason: '${provider.name} in ${locale.languageCode}',
          );
        }
      }
    });

    testWidgets('the provider tile comes first in the link logos, the mark '
        'last', (tester) async {
      for (final locale in [_ar, _en]) {
        await pumpComponent(
          tester,
          (_) => const AppProviderLinkLogos(
            provider: SocialProvider.google,
            label: 'Google and ApplyUni',
          ),
          locale: locale,
          gutter: false,
        );
        final provider = tester.getCenter(find.byType(ProviderLogo)).dx;
        final mark = tester
            .getCenter(find.byWidgetPredicate((w) => w is Image))
            .dx;
        expect(
          locale == _ar ? provider > mark : provider < mark,
          isTrue,
          reason: locale.languageCode,
        );
      }
    });
  });
}
