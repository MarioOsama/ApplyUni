import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_motion.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/app_shimmer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shimmer/shimmer.dart';

import '../../helpers/component_harness.dart';

void main() {
  const probeKey = Key('bar');

  Widget bar() => SizedBox(
    key: probeKey,
    width: AppSizes.skeletonTrailingWidth,
    height: AppSizes.skeletonBar,
    child: const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.line,
        borderRadius: AppRadii.pillBorder,
      ),
    ),
  );

  /// Wraps [child] in the platform's reduced-motion setting.
  Widget reducedMotion(BuildContext context, Widget child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(disableAnimations: true),
    child: child,
  );

  testWidgets('sweeps Line → Skeleton Soft over the child, '
      'in the reading direction', (tester) async {
    await forEachLayout(tester, (_) => AppShimmer(child: bar()), (layout) {
      final colors = tester.element(find.byType(AppShimmer)).appColors;
      final shimmer = tester.widget<Shimmer>(find.byType(Shimmer));
      final gradient = shimmer.gradient as LinearGradient;
      expect(gradient.colors.toSet(), {
        colors.shimmerBase,
        colors.shimmerHighlight,
      });
      expect(colors.shimmerBase, AppColors.line);
      expect(colors.shimmerHighlight, AppColors.skeletonSoft);
      expect(shimmer.period, AppMotion.shimmerPeriod);
      expect(
        shimmer.direction,
        layout.locale.languageCode == 'ar'
            ? ShimmerDirection.rtl
            : ShimmerDirection.ltr,
      );
      expect(
        find.descendant(
          of: find.byType(Shimmer),
          matching: find.byKey(probeKey),
        ),
        findsOneWidget,
      );
      expect(tester.hasRunningAnimations, isTrue);
      expectNoOverflow(tester);
    }, animated: true);
  });

  testWidgets('reduced motion: the child is shown static, unmasked', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => reducedMotion(context, AppShimmer(child: bar())),
      (_) {
        expect(find.byType(Shimmer), findsNothing);
        expect(find.byKey(probeKey), findsOneWidget);
        expect(tester.hasRunningAnimations, isFalse);
      },
    );
  });

  testWidgets('enabled: false shows the child static', (tester) async {
    await pumpComponent(
      tester,
      (_) => AppShimmer(enabled: false, child: bar()),
    );

    expect(find.byType(Shimmer), findsNothing);
    expect(find.byKey(probeKey), findsOneWidget);
    expect(tester.hasRunningAnimations, isFalse);
  });
}
