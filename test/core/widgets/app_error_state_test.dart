import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_button.dart';
import 'package:apply_uni_app/core/widgets/app_empty_state.dart';
import 'package:apply_uni_app/core/widgets/app_error_state.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const _title = {
  'en': "We couldn't load programmes",
  'ar': 'تعذّر تحميل البرامج',
};
const _body = {
  'en':
      'Something went wrong on our side. Check your connection and try again '
      'in a moment; your saved programmes are safe.',
  'ar':
      'حدث خطأ من جهتنا. تحقق من اتصالك وحاول مرة أخرى بعد قليل؛ برامجك '
      'المحفوظة في أمان.',
};
const _secondary = {'en': 'Contact us', 'ar': 'تواصل معنا'};

String _s(BuildContext context, Map<String, String> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

void main() {
  testWidgets('renders a neutral cloud-off EmptyState with the caller text '
      'and a localized Retry that calls onRetry', (tester) async {
    var retries = 0;
    await forEachLayout(
      tester,
      (context) => AppErrorState(
        title: _s(context, _title),
        body: _s(context, _body),
        onRetry: () => retries++,
      ),
      (layout) async {
        expectNoOverflow(tester);
        final state = tester.widget<AppEmptyState>(find.byType(AppEmptyState));
        expect(state.tone, AppEmptyTone.neutral);
        expect(state.icon, AppIcons.cloudOff);
        expect(state.secondaryLabel, isNull);
        final bubble = tester.widget<IconBubble>(find.byType(IconBubble));
        expect(bubble.icon, AppIcons.cloudOff);
        expect(bubble.background, AppColors.white);
        expect(bubble.iconColor, AppColors.navy);

        expect(find.text(_title[layout.locale.languageCode]!), findsOneWidget);
        expect(find.text(_body[layout.locale.languageCode]!), findsOneWidget);

        final retry = find.byType(AppButton);
        expect(retry, findsOneWidget);
        expectLocalizedLabel(
          tester,
          retry,
          en: AppLocalizationsEn().actionRetry,
          ar: AppLocalizationsAr().actionRetry,
        );
        expectMinTapTarget(tester, find.byType(InteractiveSurface));
        await tester.tap(retry);
      },
    );
    expect(retries, ComponentLayout.all.length);
  });

  testWidgets('an optional secondary action follows Retry', (tester) async {
    var retries = 0;
    var secondary = 0;
    await forEachLayout(
      tester,
      (context) => AppErrorState(
        title: _s(context, _title),
        body: _s(context, _body),
        onRetry: () => retries++,
        secondaryLabel: _s(context, _secondary),
        onSecondary: () => secondary++,
      ),
      (layout) async {
        expectNoOverflow(tester);
        final buttons = find.byType(AppButton);
        expect(buttons, findsNWidgets(2));
        expectLocalizedLabel(
          tester,
          buttons.at(1),
          en: _secondary['en']!,
          ar: _secondary['ar']!,
        );
        await tester.tap(buttons.at(1));
      },
    );
    expect(secondary, ComponentLayout.all.length);
    expect(retries, 0);
  });

  test('a secondary label needs its callback, and the reverse', () {
    void noop() {}
    expect(
      () => AppErrorState(
        title: 'T',
        body: 'B',
        onRetry: noop,
        secondaryLabel: 'S',
      ),
      throwsAssertionError,
    );
    expect(
      () => AppErrorState(
        title: 'T',
        body: 'B',
        onRetry: noop,
        onSecondary: noop,
      ),
      throwsAssertionError,
    );
  });

  testWidgets('a retryLabel replaces "Retry" (spec 005\'s "Try again")', (
    tester,
  ) async {
    var retries = 0;
    await forEachLayout(
      tester,
      (context) => AppErrorState(
        title: _s(context, _title),
        body: _s(context, _body),
        onRetry: () => retries++,
        retryLabel: Localizations.localeOf(context).languageCode == 'ar'
            ? 'حاول مجدداً'
            : 'Try again',
      ),
      (layout) async {
        expectNoOverflow(tester);
        final button = find.byType(AppButton);
        expectLocalizedLabel(
          tester,
          button,
          en: 'Try again',
          ar: 'حاول مجدداً',
        );
        await tester.tap(button);
      },
    );
    expect(retries, ComponentLayout.all.length);
  });
}
