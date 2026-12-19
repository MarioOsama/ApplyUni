import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/widgets/app_bare_icon_button.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const _key = Key('bare');

Widget _button(BuildContext context, {VoidCallback? onPressed}) =>
    AppBareIconButton(
      key: _key,
      icon: AppIcons.heart,
      color: AppColors.raspberry,
      label: context.l10n.actionSave,
      onPressed: onPressed,
    );

Icon _glyph(WidgetTester tester) => tester.widget<Icon>(
  find.descendant(of: find.byKey(_key), matching: find.byType(Icon)),
);

void main() {
  testWidgets('draws the bare glyph at rowLarge in its colour, no circle, '
      'in en and ar', (tester) async {
    await forEachLayout(
      tester,
      (context) => _button(context, onPressed: () {}),
      (
        _,
      ) {
        expectNoOverflow(tester);
        final icon = _glyph(tester);
        expect(icon.icon, AppIcons.heart);
        expect(icon.size, AppIconSizes.rowLarge);
        expect(icon.color, AppColors.raspberry);
        expect(
          find.descendant(
            of: find.byKey(_key),
            matching: find.byType(DecoratedBox),
          ),
          findsNothing,
        );
      },
    );
  });

  testWidgets('takes taps across 48 x 48 at every size and text scale', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => _button(context, onPressed: () {}),
      (
        _,
      ) {
        expectMinTapTarget(tester, find.byKey(_key));
        expect(
          tester.getSize(find.byKey(_key)),
          const Size.square(AppSizes.minTapTarget),
        );
      },
    );
  });

  testWidgets('a tap calls onPressed', (tester) async {
    var taps = 0;
    await pumpComponent(
      tester,
      (context) => _button(context, onPressed: () => taps++),
    );
    await tester.tap(find.byKey(_key));
    expect(taps, 1);
  });

  testWidgets('pressed: the flat navy overlay, with no splash', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (context) => _button(context, onPressed: () {}),
    );
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(_key)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final response = tester.widget<InkResponse>(
      find.descendant(of: find.byKey(_key), matching: find.byType(InkResponse)),
    );
    expect(
      response.overlayColor?.resolve({WidgetState.pressed}),
      AppStateTokens.pressedOverlayOnLight,
    );
    expect(response.splashFactory, NoSplash.splashFactory);
    await gesture.up();
  });

  testWidgets('disabled without onPressed: the glyph at disabledOpacity, '
      'announced disabled, a tap does nothing', (tester) async {
    final semantics = tester.ensureSemantics();
    await forEachLayout(tester, _button, (_) {
      expect(
        _glyph(tester).color,
        AppColors.raspberry.withValues(alpha: AppStateTokens.disabledOpacity),
      );
      expect(
        tester.getSemantics(find.byKey(_key)),
        containsSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
          hasTapAction: false,
        ),
      );
    });
    semantics.dispose();
  });

  testWidgets('announced as one enabled button named by its label, in both '
      'languages', (tester) async {
    final semantics = tester.ensureSemantics();
    await forEachLayout(
      tester,
      (context) => _button(context, onPressed: () {}),
      (
        _,
      ) {
        expect(
          tester.getSemantics(find.byKey(_key)),
          containsSemantics(
            isButton: true,
            hasEnabledState: true,
            isEnabled: true,
            hasTapAction: true,
          ),
        );
        expectLocalizedLabel(
          tester,
          find.byKey(_key),
          en: AppLocalizationsEn().actionSave,
          ar: AppLocalizationsAr().actionSave,
        );
      },
    );
    semantics.dispose();
  });
}
