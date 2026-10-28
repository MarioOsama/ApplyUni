import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/forgot_password_placeholder_page.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_page_harness.dart';

void main() {
  for (final locale in authLocales) {
    final l10n = locale.languageCode == 'ar'
        ? AppLocalizationsAr()
        : AppLocalizationsEn();

    group('ForgotPasswordPlaceholderPage (${locale.languageCode})', () {
      testWidgets('PTS 1: the title and note at 360 × 640 × 1.3, with and '
          'without the keyboard', (tester) async {
        for (final keyboard in [false, true]) {
          await pumpAuthPage(
            tester,
            ForgotPasswordPlaceholderPage(onBack: () {}),
            locale: locale,
            keyboard: keyboard,
          );

          expect(tester.takeException(), isNull);
          expect(find.text(l10n.forgotPasswordTitle), findsOneWidget);
          expect(find.text(l10n.forgotPasswordPlaceholderBody), findsOneWidget);
          expect(
            tester
                .widget<Scaffold>(
                  find.descendant(
                    of: find.byType(AppScaffold),
                    matching: find.byType(Scaffold),
                  ),
                )
                .backgroundColor,
            AppColors.white,
          );
        }
      });

      testWidgets('PTS 3: back is labelled and 48 × 48, and goes back', (
        tester,
      ) async {
        var backs = 0;
        await pumpAuthPage(
          tester,
          ForgotPasswordPlaceholderPage(onBack: () => backs++),
          locale: locale,
        );

        await expectAccessibleTargets(tester);
        await tester.tap(find.bySemanticsLabel(l10n.actionBack));
        expect(backs, 1);

        // Back first, then the title, in either direction.
        final back = tester.getRect(find.bySemanticsLabel(l10n.actionBack));
        final title = tester.getRect(find.text(l10n.forgotPasswordTitle));
        expect(back.bottom, lessThanOrEqualTo(title.top));
      });
    });
  }
}
