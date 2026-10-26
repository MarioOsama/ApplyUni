import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/app_language_pill.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

final Finder _pill = find.byType(AppLanguagePill);
final Finder _surface = find.descendant(
  of: _pill,
  matching: find.byType(InteractiveSurface),
);

void main() {
  testWidgets('tapping it switches the language once', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      (_) => AppLanguagePill(label: 'العربية', onTap: () => taps++),
    );

    await tester.tap(_pill);
    expect(taps, 1);
  });

  testWidgets('draws a globe, the label and a Line Strong pill border', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (_) => AppLanguagePill(label: 'العربية', onTap: () {}),
    );

    expect(
      find.descendant(
        of: _pill,
        matching: find.byWidgetPredicate(
          (w) => w is Icon && w.icon == AppIcons.globe,
        ),
      ),
      findsOneWidget,
    );
    expect(find.text('العربية'), findsOneWidget);
    final container = tester.widget<Container>(
      find.descendant(of: _pill, matching: find.byType(Container)),
    );
    expect(
      container.decoration,
      isA<BoxDecoration>().having(
        (d) => d.border,
        'border',
        isA<Border>().having((b) => b.top.color, 'color', AppColors.lineStrong),
      ),
    );
    expect(
      tester.getSize(_surface).height,
      greaterThanOrEqualTo(AppSizes.minTapTarget),
    );
  });

  testWidgets('CTS: no overflow, 48 target, "Switch language" then the '
      'target language', (tester) {
    return forEachLayout(
      tester,
      (context) => AppLanguagePill(
        label: Localizations.localeOf(context).languageCode == 'ar'
            ? 'English'
            : 'العربية',
        onTap: () {},
      ),
      (layout) {
        expectNoOverflow(tester);
        expectMinTapTarget(tester, _surface);
        final rtl = layout.locale.languageCode == 'ar';
        expectLocalizedLabel(
          tester,
          _surface,
          en: '${AppLocalizationsEn().switchLanguageLabel}\nالعربية',
          ar: '${AppLocalizationsAr().switchLanguageLabel}\nEnglish',
        );
        // The globe leads: left of the label in LTR, right of it in RTL.
        final globe = tester.getCenter(
          find.byWidgetPredicate((w) => w is Icon && w.icon == AppIcons.globe),
        );
        final label = tester.getCenter(find.text(rtl ? 'English' : 'العربية'));
        expect(globe.dx < label.dx, !rtl);
      },
    );
  });

  testWidgets('a long label is cut off, not overflowing, in a narrow slot', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (_) => SizedBox(
        width: 120,
        child: AppLanguagePill(
          label: 'A language with a very long name',
          onTap: () {},
        ),
      ),
    );
    expectNoOverflow(tester);
  });
}
