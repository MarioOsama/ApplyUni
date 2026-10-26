import 'package:apply_uni_app/app/dev/gallery/gallery_frame.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_section.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_state.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_theme.dart';
import 'package:apply_uni_app/core/theme/app_typography.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/pump_app.dart';

void main() {
  group('GalleryFrame', () {
    for (final (locale, direction) in const [
      (Locale('en'), TextDirection.ltr),
      (Locale('ar'), TextDirection.rtl),
    ]) {
      testWidgets('shows ${locale.languageCode} as $direction, with that '
          "locale's theme and the text scale", (tester) async {
        late BuildContext inner;
        // The app itself stays English at scale 1.0.
        await tester.pumpApp(
          GalleryFrame(
            state: GalleryState(locale: locale, textScale: 1.3),
            child: Builder(
              builder: (context) {
                inner = context;
                return const SizedBox();
              },
            ),
          ),
        );

        expect(Directionality.of(inner), direction);
        expect(Localizations.localeOf(inner), locale);
        expect(
          Theme.of(inner).textTheme.bodyMedium?.fontFamily,
          AppTheme.light(locale).textTheme.bodyMedium?.fontFamily,
        );
        expect(
          Theme.of(inner).extension<AppColorsExtension>(),
          isNotNull,
        );
        expect(AppTypography.fontFamily, 'Cairo');
        expect(MediaQuery.textScalerOf(inner), const TextScaler.linear(1.3));
      });
    }
  });

  group('GallerySection and GallerySpecimen', () {
    testWidgets('the section shows its title and children', (tester) async {
      await tester.pumpApp(
        const GallerySection(
          title: 'Things',
          children: [Text('one'), Text('two')],
        ),
      );

      expect(find.text('Things'), findsOneWidget);
      expect(find.text('one'), findsOneWidget);
      expect(find.text('two'), findsOneWidget);
    });

    testWidgets('a specimen with no tag shows no tag chip', (tester) async {
      await tester.pumpApp(
        const GallerySpecimen(label: 'plain', child: Text('x')),
      );

      expect(find.text('plain'), findsOneWidget);
      expect(find.byType(AppChip), findsNothing);
    });

    for (final tag in GalleryTag.values) {
      testWidgets('a ${tag.name} specimen shows the "${tag.label}" chip', (
        tester,
      ) async {
        await tester.pumpApp(
          GallerySpecimen(label: 'cap', tag: tag, child: const Text('x')),
        );

        expect(find.text('cap'), findsOneWidget);
        expect(find.widgetWithText(AppChip, tag.label), findsOneWidget);
      });
    }

    test('the tags read "derived" and "Δ"', () {
      expect(GalleryTag.derived.label, 'derived');
      expect(GalleryTag.deviation.label, 'Δ');
    });
  });
}
