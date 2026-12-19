import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/not_found_view.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/component_harness.dart';

class _MockGoRouter extends Mock implements GoRouter {}

void main() {
  final en = AppLocalizationsEn();
  final ar = AppLocalizationsAr();
  late _MockGoRouter router;

  setUp(() => router = _MockGoRouter());

  Widget withRouter(Widget child) =>
      InheritedGoRouter(goRouter: router, child: child);

  for (final (subject, icon, enTitle, arTitle) in [
    (
      NotFoundSubject.university,
      AppIcons.building2,
      en.universityNotFoundTitle,
      ar.universityNotFoundTitle,
    ),
    (
      NotFoundSubject.programme,
      AppIcons.graduationCap,
      en.programmeNotFoundTitle,
      ar.programmeNotFoundTitle,
    ),
  ]) {
    testWidgets('${subject.name}: U.10 with its copy, EN and AR at 1.3', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (_) => withRouter(NotFoundView(subject: subject)),
        (layout) {
          expectNoOverflow(tester);
          final state = tester.widget<AppEmptyState>(
            find.byType(AppEmptyState),
          );
          expect(state.icon, icon);
          expect(state.tone, AppEmptyTone.blush);
          final isAr = layout.locale.languageCode == 'ar';
          expect(find.text(isAr ? arTitle : enTitle), findsOneWidget);
          expect(
            find.text(
              isAr ? ar.catalogueNotFoundBody : en.catalogueNotFoundBody,
            ),
            findsOneWidget,
          );
          final buttons = find.byType(AppButton);
          expect(buttons, findsNWidgets(2));
          expectLocalizedLabel(
            tester,
            buttons.at(0),
            en: en.catalogueBrowseUniversities,
            ar: ar.catalogueBrowseUniversities,
          );
          expectLocalizedLabel(
            tester,
            buttons.at(1),
            en: en.catalogueBackToExplore,
            ar: ar.catalogueBackToExplore,
          );
        },
        gutter: false,
      );
    });
  }

  testWidgets('"Browse universities" goes to the universities list', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (_) => withRouter(const NotFoundView(subject: NotFoundSubject.programme)),
      gutter: false,
    );

    await tester.tap(find.text(en.catalogueBrowseUniversities));

    verify(() => router.go(AppRoutes.universitiesPath)).called(1);
    verifyNever(() => router.go(AppRoutes.explorePath));
  });

  testWidgets('"Back to Explore" goes to Explore', (tester) async {
    await pumpComponent(
      tester,
      (_) =>
          withRouter(const NotFoundView(subject: NotFoundSubject.university)),
      gutter: false,
    );

    await tester.tap(find.text(en.catalogueBackToExplore));

    verify(() => router.go(AppRoutes.explorePath)).called(1);
  });
}
