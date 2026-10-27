import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_list_card.dart';
import 'package:apply_uni_app/core/widgets/app_list_row.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const _name = 'Layla Al-Sayed';
const _signOut = 'Sign out';

Color? _titleColor(WidgetTester tester, String title) =>
    tester.widget<Text>(find.text(isolate(title))).style?.color;

Icon _glyph(WidgetTester tester) => tester.widget<Icon>(
  find.descendant(of: find.byType(AppListRow), matching: find.byType(Icon)),
);

/// The options spec 003 adds to `AppListRow` for the Profile tab (A.11):
/// the Blush bubble leading and the accent tone.
void main() {
  group('AppRowLeading.bubble', () {
    testWidgets('a Raspberry Deep glyph on a 44 Blush circle', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => const AppListRow(
          title: _name,
          subtitle: 'Signed in as layla@example.com',
          leading: AppRowLeading.bubble(AppIcons.circleUser),
          trailing: AppRowTrailing.none,
        ),
      );

      final bubble = tester.widget<IconBubble>(find.byType(IconBubble));
      expect(bubble.icon, AppIcons.circleUser);
      expect(bubble.size, AppSizes.iconBubble);
      expect(bubble.iconSize, AppIconSizes.rowLarge);
      expect(bubble.background, AppColors.blush);
      expect(bubble.iconColor, AppColors.raspberryDeep);
      expect(bubble.borderRadius, isNull, reason: 'a circle');
      expect(
        tester.getSize(find.byType(IconBubble)),
        Size.square(AppSizes.iconBubble),
      );
    });

    testWidgets('is decorative: the row reads as its texts only', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpComponent(
        tester,
        (_) => const AppListRow(
          title: _name,
          subtitle: 'Signed in',
          leading: AppRowLeading.bubble(AppIcons.circleUser),
          trailing: AppRowTrailing.none,
        ),
      );
      final label = tester.getSemantics(find.byType(AppListRow)).label;
      expect(label, contains(_name));
      expect(label, contains('Signed in'));
      expect(
        find.descendant(
          of: find.byType(IconBubble),
          matching: find.byType(ExcludeSemantics),
        ),
        findsWidgets,
      );
      handle.dispose();
    });
  });

  group('accent', () {
    testWidgets('turns the title and the icon Raspberry Deep', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => const AppListRow(
          title: _signOut,
          leading: AppRowLeading.icon(AppIcons.logOut),
          trailing: AppRowTrailing.none,
          accent: true,
        ),
      );
      expect(_titleColor(tester, _signOut), AppColors.raspberryDeep);
      expect(_glyph(tester).color, AppColors.raspberryDeep);
      expect(_glyph(tester).size, AppIconSizes.rowLarge);
    });

    testWidgets('off by default: the title keeps its style, the icon is '
        'navy', (tester) async {
      await pumpComponent(
        tester,
        (_) => const AppListRow(
          title: _signOut,
          leading: AppRowLeading.icon(AppIcons.logOut),
          trailing: AppRowTrailing.none,
        ),
      );
      expect(_titleColor(tester, _signOut), isNot(AppColors.raspberryDeep));
      expect(_glyph(tester).color, AppColors.navy);
    });

    testWidgets('survives an AppListCard, which copies its rows', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (_) => const AppListCard(
          rows: [
            AppListRow(
              title: _name,
              leading: AppRowLeading.bubble(AppIcons.circleUser),
              trailing: AppRowTrailing.none,
            ),
            AppListRow(
              title: _signOut,
              leading: AppRowLeading.icon(AppIcons.logOut),
              trailing: AppRowTrailing.none,
              accent: true,
            ),
          ],
        ),
      );
      expect(_titleColor(tester, _signOut), AppColors.raspberryDeep);
      expect(_titleColor(tester, _name), isNot(AppColors.raspberryDeep));
    });

    testWidgets('the log-out glyph mirrors in Arabic', (tester) async {
      await pumpComponent(
        tester,
        (_) => const AppListRow(
          title: 'تسجيل الخروج',
          leading: AppRowLeading.icon(AppIcons.logOut),
          trailing: AppRowTrailing.none,
          accent: true,
        ),
        locale: const Locale('ar'),
      );
      expect(_glyph(tester).icon?.matchTextDirection, isTrue);
      expect(
        Directionality.of(tester.element(find.byType(Icon))),
        TextDirection.rtl,
      );
    });
  });

  testWidgets('CTS: no overflow, 48 targets, every layout', (tester) {
    return forEachLayout(
      tester,
      (_) => AppListCard(
        rows: [
          const AppListRow(
            title: 'Layla Al-Sayed bint Mohammed Abdel-Rahman',
            subtitle: 'Signed in as a.very.long.address@example.com',
            leading: AppRowLeading.bubble(AppIcons.circleUser),
            trailing: AppRowTrailing.none,
          ),
          AppListRow(
            title: _signOut,
            leading: const AppRowLeading.icon(AppIcons.logOut),
            trailing: AppRowTrailing.none,
            accent: true,
            onTap: () {},
          ),
        ],
      ),
      (_) {
        expectNoOverflow(tester);
        expectMinTapTarget(tester, find.byType(InteractiveSurface));
      },
    );
  });
}
