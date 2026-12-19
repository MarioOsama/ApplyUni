import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/widgets/app_text_link.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

final Finder _link = find.byType(AppTextLink);
final Finder _surface = find.descendant(
  of: _link,
  matching: find.byType(InteractiveSurface),
);

void main() {
  testWidgets('a tap follows the link once', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      (_) => AppTextLink(label: 'Forgot password?', onTap: () => taps++),
    );

    await tester.tap(_link);
    expect(taps, 1);
  });

  testWidgets('Raspberry Deep text', (tester) async {
    await pumpComponent(
      tester,
      (_) => AppTextLink(label: 'Forgot password?', onTap: () {}),
    );

    final text = tester.widget<Text>(find.text('Forgot password?'));
    expect(text.style?.color, AppColors.raspberryDeep);
  });

  testWidgets('CTS: no overflow, 48 target, read as its text', (tester) {
    return forEachLayout(
      tester,
      (context) => AppTextLink(
        label: Localizations.localeOf(context).languageCode == 'ar'
            ? 'نسيت كلمة المرور؟'
            : 'Forgot password?',
        onTap: () {},
      ),
      (_) {
        expectNoOverflow(tester);
        expectMinTapTarget(tester, _surface);
        expectLocalizedLabel(
          tester,
          _surface,
          en: 'Forgot password?',
          ar: 'نسيت كلمة المرور؟',
        );
      },
    );
  });

  testWidgets('a semantic label is read instead of the visible text', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (_) => AppTextLink(
        label: 'See all 40',
        semanticLabel: 'See all 40 fields',
        onTap: () {},
      ),
    );

    expect(tester.getSemantics(_surface).label, 'See all 40 fields');
    expect(find.text('See all 40'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('a long label wraps without overflow in a narrow slot', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (_) => SizedBox(
        width: 120,
        child: AppTextLink(
          label: 'A link with a label long enough to wrap twice',
          onTap: () {},
        ),
      ),
    );
    expectNoOverflow(tester);
  });

  testWidgets('no onTap: dimmed, a tap does nothing, announced as disabled '
      '(spec 006 AP.10)', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (_) => const AppTextLink(label: 'Edit', onTap: null),
    );
    await tester.tap(_link, warnIfMissed: false);
    final opacity = tester.widget<Opacity>(
      find.descendant(of: _link, matching: find.byType(Opacity)),
    );
    expect(opacity.opacity, lessThan(1));
    expect(
      tester.getSemantics(_surface),
      containsSemantics(label: 'Edit', isButton: true, isEnabled: false),
    );
    semantics.dispose();
  });
}
