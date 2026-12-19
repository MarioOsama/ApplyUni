import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'pump_app.dart';

/// Shows what the helper provides: the title, the direction and the scale.
class _Probe extends StatelessWidget {
  const _Probe();

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context).name;
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return Text('${context.l10n.appTitle} $direction $scale');
  }
}

void main() {
  group('pumpApp', () {
    testWidgets('provides English and LTR by default', (tester) async {
      await tester.pumpApp(const _Probe());

      expect(find.text('ApplyUni ltr 1.0'), findsOneWidget);
    });

    testWidgets('provides RTL for Arabic', (tester) async {
      await tester.pumpApp(const _Probe(), locale: const Locale('ar'));

      expect(find.text('ApplyUni rtl 1.0'), findsOneWidget);
    });

    testWidgets('applies the requested text scale', (tester) async {
      await tester.pumpApp(const _Probe(), textScale: 1.3);

      expect(find.text('ApplyUni ltr 1.3'), findsOneWidget);
    });

    testWidgets('sets the logical screen size', (tester) async {
      await tester.pumpApp(const _Probe(), size: const Size(360, 640));

      expect(tester.view.physicalSize, const Size(360, 640));
      expect(tester.view.devicePixelRatio, 1);
    });

    // An indeterminate spinner never settles, so pumpAndSettle would time
    // out; settle: false pumps one frame and returns.
    testWidgets('pumps one frame with settle: false', (tester) async {
      await tester.pumpApp(
        const Center(child: CircularProgressIndicator()),
        settle: false,
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(tester.hasRunningAnimations, isTrue);
    });
  });
}
