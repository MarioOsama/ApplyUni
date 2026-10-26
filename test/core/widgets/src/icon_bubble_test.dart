import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/component_harness.dart';

BoxDecoration _decoration(WidgetTester tester) =>
    tester
            .widget<DecoratedBox>(
              find.descendant(
                of: find.byType(IconBubble),
                matching: find.byType(DecoratedBox),
              ),
            )
            .decoration
        as BoxDecoration;

void main() {
  testWidgets('a circle of the given size, fill and centred icon', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (_) => IconBubble(
        icon: AppIcons.heart,
        size: AppSizes.emptyBubble,
        iconSize: AppIconSizes.empty,
        background: AppColors.blush,
        iconColor: AppColors.raspberryDeep,
      ),
      (_) {
        final bubble = find.byType(IconBubble);
        expect(tester.getSize(bubble), Size.square(AppSizes.emptyBubble));
        final decoration = _decoration(tester);
        expect(decoration.shape, BoxShape.circle);
        expect(decoration.color, AppColors.blush);
        expect(decoration.border, isNull);
        expect(decoration.borderRadius, isNull);

        final iconFinder = find.byType(Icon);
        final icon = tester.widget<Icon>(iconFinder);
        expect(icon.icon, AppIcons.heart);
        expect(icon.size, AppIconSizes.empty);
        expect(icon.color, AppColors.raspberryDeep);
        final iconCentre = tester.getCenter(iconFinder);
        final bubbleCentre = tester.getCenter(bubble);
        expect(iconCentre.dx, moreOrLessEquals(bubbleCentre.dx, epsilon: 0.01));
        expect(iconCentre.dy, moreOrLessEquals(bubbleCentre.dy, epsilon: 0.01));
      },
    );
  });

  testWidgets('a border colour draws a hairline inside the size; a width '
      'overrides it', (tester) async {
    await pumpComponent(
      tester,
      (_) => IconBubble(
        icon: AppIcons.bell,
        size: AppSizes.iconBubble,
        iconSize: AppIconSizes.bubble,
        background: AppColors.white,
        iconColor: AppColors.navy,
        borderColor: AppColors.blushLine,
      ),
    );
    expect(
      _decoration(tester).border,
      Border.all(color: AppColors.blushLine, width: AppStrokes.hairline),
    );
    expect(
      tester.getSize(find.byType(IconBubble)),
      Size.square(AppSizes.iconBubble),
    );

    await pumpComponent(
      tester,
      (_) => IconBubble(
        icon: AppIcons.bell,
        size: AppSizes.iconBubble,
        iconSize: AppIconSizes.bubble,
        background: AppColors.white,
        iconColor: AppColors.navy,
        borderColor: AppColors.line,
        borderWidth: AppStrokes.outline,
      ),
    );
    expect(
      _decoration(tester).border,
      Border.all(color: AppColors.line, width: AppStrokes.outline),
    );
  });

  testWidgets('a border radius gives a rounded square', (tester) async {
    await pumpComponent(
      tester,
      (_) => IconBubble(
        icon: AppIcons.fileText,
        size: AppSizes.fieldTileBubble,
        iconSize: AppIconSizes.bubble,
        background: AppColors.ghost,
        iconColor: AppColors.navy,
        borderRadius: AppRadii.bubbleBorder,
      ),
    );
    final decoration = _decoration(tester);
    expect(decoration.shape, BoxShape.rectangle);
    expect(decoration.borderRadius, AppRadii.bubbleBorder);
    expect(
      tester.getSize(find.byType(IconBubble)),
      Size.square(AppSizes.fieldTileBubble),
    );
  });

  testWidgets('is decorative: no semantics node of its own', (tester) async {
    await pumpComponent(
      tester,
      (_) => Semantics(
        container: true,
        label: 'row',
        child: IconBubble(
          icon: AppIcons.heart,
          size: AppSizes.iconBubble,
          iconSize: AppIconSizes.bubble,
          background: AppColors.blush,
          iconColor: AppColors.raspberryDeep,
        ),
      ),
    );
    final exclude = tester.widget<ExcludeSemantics>(
      find
          .descendant(
            of: find.byType(IconBubble),
            matching: find.byType(ExcludeSemantics),
          )
          .first,
    );
    expect(exclude.excluding, isTrue);
    expect(
      tester.getSemantics(find.byType(IconBubble)),
      containsSemantics(label: 'row'),
    );
  });
}
