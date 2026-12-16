import 'package:apply_uni_app/core/config/crash_test_build.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/native_crash_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  test('the crash-test switch is off unless a build turns it on', () {
    expect(kCrashTestBuild, isFalse);
  });

  group('NativeCrashButton', () {
    testWidgets('shows its label with a 48 x 48 target and crashes on tap', (
      tester,
    ) async {
      var crashes = 0;
      await tester.pumpApp(
        Center(child: NativeCrashButton(crash: () => crashes++)),
      );

      final button = find.byType(NativeCrashButton);
      expect(find.text(NativeCrashButton.label), findsOneWidget);
      expect(
        tester.getSize(button).height,
        greaterThanOrEqualTo(AppSizes.minTapTarget),
      );

      await tester.tap(button);
      await tester.pump();

      expect(crashes, 1);
    });
  });
}
