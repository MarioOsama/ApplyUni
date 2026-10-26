import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final en = lookupAppLocalizations(const Locale('en'));
  final ar = lookupAppLocalizations(const Locale('ar'));

  group('AppTab', () {
    test('lists the tabs in the design TabBar order', () {
      expect(AppTab.values, [
        AppTab.explore,
        AppTab.saved,
        AppTab.applications,
        AppTab.profile,
      ]);
    });

    test('uses the designed icon for each tab', () {
      expect(
        {for (final tab in AppTab.values) tab: tab.icon},
        {
          AppTab.explore: AppIcons.compass,
          AppTab.saved: AppIcons.heart,
          AppTab.applications: AppIcons.fileText,
          AppTab.profile: AppIcons.circleUser,
        },
      );
    });

    test('points each tab at its own AppRoutes path and name', () {
      expect(
        {for (final tab in AppTab.values) tab: (tab.path, tab.routeName)},
        {
          AppTab.explore: (AppRoutes.explorePath, AppRoutes.explore),
          AppTab.saved: (AppRoutes.savedPath, AppRoutes.saved),
          AppTab.applications: (
            AppRoutes.applicationsPath,
            AppRoutes.applications,
          ),
          AppTab.profile: (AppRoutes.profilePath, AppRoutes.profile),
        },
      );
    });

    test('has unique, absolute paths and unique route names', () {
      final paths = AppTab.values.map((tab) => tab.path).toList();
      final names = AppTab.values.map((tab) => tab.routeName).toList();
      expect(paths.toSet(), hasLength(AppTab.values.length));
      expect(names.toSet(), hasLength(AppTab.values.length));
      for (final path in paths) {
        expect(path, startsWith('/'));
        expect(path, isNot(AppRoutes.homePath));
      }
    });

    test('labels each tab in English', () {
      expect(
        {for (final tab in AppTab.values) tab: tab.label(en)},
        {
          AppTab.explore: 'Explore',
          AppTab.saved: 'Saved',
          AppTab.applications: 'Applications',
          AppTab.profile: 'Profile',
        },
      );
    });

    test('labels each tab in Arabic', () {
      expect(
        {for (final tab in AppTab.values) tab: tab.label(ar)},
        {
          AppTab.explore: 'استكشاف',
          AppTab.saved: 'المحفوظة',
          AppTab.applications: 'الطلبات',
          AppTab.profile: 'حسابي',
        },
      );
    });

    test('gives each placeholder its own body in English', () {
      expect(
        {for (final tab in AppTab.values) tab: tab.placeholderBody(en)},
        {
          AppTab.explore: 'Find universities and programmes here.',
          AppTab.saved:
              'Universities and programmes you save will appear here.',
          AppTab.applications:
              'Your applications and their status will appear here.',
          AppTab.profile: 'Your profile and settings will appear here.',
        },
      );
    });

    test('gives each placeholder its own body in Arabic', () {
      expect(
        {for (final tab in AppTab.values) tab: tab.placeholderBody(ar)},
        {
          AppTab.explore: 'ستجد الجامعات والبرامج هنا.',
          AppTab.saved: 'ستظهر هنا الجامعات والبرامج التي تحفظها.',
          AppTab.applications: 'ستظهر هنا طلباتك وحالتها.',
          AppTab.profile: 'سيظهر هنا ملفك الشخصي وإعداداتك.',
        },
      );
    });
  });
}
