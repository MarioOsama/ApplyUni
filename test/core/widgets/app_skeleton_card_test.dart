import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_skeleton_fractions.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/app_shimmer.dart';
import 'package:apply_uni_app/core/widgets/app_skeleton_card.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';

import '../../helpers/component_harness.dart';

void main() {
  final card = find.byType(AppSkeletonCard);

  // Bars in tree order: the header's two, then two per row.
  final bars = find.descendant(
    of: card,
    matching: find.byType(FractionallySizedBox),
  );

  Finder fillOf(Finder finder) =>
      find.descendant(of: finder, matching: find.byType(DecoratedBox)).first;

  BoxDecoration decorationOf(WidgetTester tester, Finder finder) =>
      tester.widget<DecoratedBox>(finder).decoration as BoxDecoration;

  Finder sized(WidgetTester tester, Size size) => find.descendant(
    of: card,
    matching: find.byWidgetPredicate(
      (w) => w is DecoratedBox && tester.getSize(find.byWidget(w)) == size,
    ),
  );

  /// Wraps [child] in the platform's reduced-motion setting, so the shapes
  /// render static in their own two tones.
  Widget reducedMotion(BuildContext context, Widget child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child,
  );

  group('rows 1–4', () {
    for (var rows = 1; rows <= 4; rows++) {
      testWidgets('$rows row(s): shapes, sizes, widths and tones', (
        tester,
      ) async {
        await forEachLayout(
          tester,
          (context) => reducedMotion(context, AppSkeletonCard(rows: rows)),
          (layout) {
            final isAr = layout.locale.languageCode == 'ar';
            final colors = tester.element(card).appColors;
            final strong = colors.shimmerBase;
            final soft = colors.shimmerHighlight;
            final content = tester.getRect(
              find.descendant(of: card, matching: find.byType(Column)).first,
            );
            final cardRect = tester.getRect(card);
            final inset = AppStrokes.hairline + AppSpacing.s16;
            expect(content.left, moreOrLessEquals(cardRect.left + inset));
            expect(content.right, moreOrLessEquals(cardRect.right - inset));

            // Header: the logo block and two lines.
            final logo = sized(tester, Size.square(AppSizes.logoRow));
            expect(logo, findsOneWidget);
            final logoDecoration = decorationOf(tester, logo);
            expect(logoDecoration.color, strong);
            expect(logoDecoration.borderRadius, AppRadii.logoBorder);
            final logoRect = tester.getRect(logo);
            expect(
              isAr ? logoRect.right : logoRect.left,
              moreOrLessEquals(isAr ? content.right : content.left),
            );

            expect(bars, findsNWidgets(2 + 2 * rows));
            final headerWidth =
                content.width - AppSizes.logoRow - AppSpacing.s12;
            final rowColumnWidth =
                content.width * AppSkeletonFractions.rowColumn;
            final expected = <(double, double, Color)>[
              (
                headerWidth * AppSkeletonFractions.headerTitle,
                AppSizes.skeletonBarTitle,
                strong,
              ),
              (
                headerWidth * AppSkeletonFractions.headerSubtitle,
                AppSizes.skeletonBarSmall,
                soft,
              ),
              for (var i = 0; i < rows; i++) ...[
                (
                  rowColumnWidth * AppSkeletonFractions.rowLineA[i],
                  AppSizes.skeletonBar,
                  strong,
                ),
                (
                  rowColumnWidth * AppSkeletonFractions.rowLineB[i],
                  AppSizes.skeletonBarSmall,
                  soft,
                ),
              ],
            ];
            for (var k = 0; k < expected.length; k++) {
              final (width, height, color) = expected[k];
              final fill = fillOf(bars.at(k));
              final rect = tester.getRect(fill);
              expect(rect.width, moreOrLessEquals(width), reason: 'bar $k');
              expect(rect.height, moreOrLessEquals(height), reason: 'bar $k');
              final decoration = decorationOf(tester, fill);
              expect(decoration.color, color, reason: 'bar $k');
              expect(decoration.borderRadius, AppRadii.pillBorder);
              // Row bars start at their column's start edge, the reading
              // edge, which is the content's start edge.
              if (k >= 2) {
                expect(
                  isAr ? rect.right : rect.left,
                  moreOrLessEquals(isAr ? content.right : content.left),
                  reason: 'bar $k starts at the reading edge',
                );
              }
            }

            // One trailing block per row, at the end edge.
            final trailing = sized(
              tester,
              Size(
                AppSizes.skeletonTrailingWidth,
                AppSizes.skeletonTrailingHeight,
              ),
            );
            expect(trailing, findsNWidgets(rows));
            for (var i = 0; i < rows; i++) {
              final rect = tester.getRect(trailing.at(i));
              expect(
                isAr ? rect.left : rect.right,
                moreOrLessEquals(isAr ? content.left : content.right),
              );
              final decoration = decorationOf(tester, trailing.at(i));
              expect(decoration.color, strong);
              expect(decoration.borderRadius, AppRadii.pillBorder);
            }
            expectNoOverflow(tester);
          },
        );
      });
    }
  });

  testWidgets('card: white, Line hairline, r18, 14 / 16 padding, 14 gaps', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (context) => reducedMotion(context, const AppSkeletonCard(rows: 3)),
    );

    final container = tester.widget<Container>(
      find.descendant(of: card, matching: find.byType(Container)).first,
    );
    final decoration = container.decoration! as BoxDecoration;
    expect(decoration.color, AppColors.white);
    expect(decoration.borderRadius, AppRadii.cardLargeBorder);
    final side = (decoration.border! as Border).top;
    expect(side.color, AppColors.line);
    expect(side.width, AppStrokes.hairline);
    expect(
      container.padding,
      EdgeInsetsDirectional.symmetric(
        horizontal: AppSpacing.s16,
        vertical: AppSpacing.s14,
      ),
    );

    // Header → first row and row → row are s14 apart.
    final logo = tester.getRect(sized(tester, Size.square(AppSizes.logoRow)));
    final rowTops = [
      for (var i = 0; i < 3; i++) tester.getRect(fillOf(bars.at(2 + 2 * i))),
    ];
    final rowBottoms = [
      for (var i = 0; i < 3; i++) tester.getRect(fillOf(bars.at(3 + 2 * i))),
    ];
    expect(rowTops[0].top - logo.bottom, moreOrLessEquals(AppSpacing.s14));
    expect(
      rowTops[1].top - rowBottoms[0].bottom,
      moreOrLessEquals(AppSpacing.s14),
    );
    // The two lines of a row are s6 apart.
    expect(
      rowBottoms[0].top - rowTops[0].bottom,
      moreOrLessEquals(AppSpacing.s6),
    );
  });

  testWidgets('animates with the shimmer inside the white card', (
    tester,
  ) async {
    await forEachLayout(tester, (_) => const AppSkeletonCard(rows: 4), (_) {
      expect(find.byType(Shimmer), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);
      // The card's fill sits outside the shimmer mask.
      expect(
        find.ancestor(
          of: find.byType(AppShimmer),
          matching: find.byType(Container),
        ),
        findsWidgets,
      );
      expect(
        find.descendant(
          of: find.byType(Shimmer),
          matching: find.byType(Container),
        ),
        findsNothing,
      );
      expectNoOverflow(tester);
    }, animated: true);
  });

  testWidgets('reduced motion: static, nothing animates', (tester) async {
    await pumpComponent(
      tester,
      (context) => reducedMotion(context, const AppSkeletonCard()),
    );

    expect(find.byType(Shimmer), findsNothing);
    expect(tester.hasRunningAnimations, isFalse);
    expect(bars, findsNWidgets(2 + 2 * 2));
  });

  testWidgets('announced as "Loading" in EN and AR, shapes excluded', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await forEachLayout(tester, (_) => const AppSkeletonCard(), (_) {
      expectLocalizedLabel(
        tester,
        card,
        en: AppLocalizationsEn().loadingLabel,
        ar: AppLocalizationsAr().loadingLabel,
      );
      final node = tester.getSemantics(
        find.descendant(of: card, matching: find.byType(Container)).first,
      );
      expect(node.label, isNot(isEmpty));
      expect(
        tester
            .widgetList<Semantics>(
              find.descendant(of: card, matching: find.byType(Semantics)),
            )
            .where((s) => s.properties.label != null)
            .single
            .excludeSemantics,
        isTrue,
      );
    }, animated: true);
    semantics.dispose();
  });

  test('rows outside 1–4 are rejected', () {
    for (final rows in [0, 5]) {
      expect(
        () => AppSkeletonCard(rows: rows),
        throwsAssertionError,
        reason: 'rows $rows',
      );
    }
  });
}
