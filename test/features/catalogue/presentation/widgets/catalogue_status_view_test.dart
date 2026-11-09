import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_state_layout.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_status_view.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  final en = AppLocalizationsEn();
  final ar = AppLocalizationsAr();

  AppLocalizations l10nOf(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar' ? ar : en;

  testWidgets("loading shows the caller's skeleton", (tester) async {
    await pumpComponent(
      tester,
      (_) => const CatalogueStatusView.loading(
        skeleton: AppSkeletonCard(),
      ),
      animated: true,
    );

    expect(find.byType(AppSkeletonCard), findsOneWidget);
    expect(find.byType(AppErrorState), findsNothing);
    expect(find.byType(AppOfflineState), findsNothing);
  });

  testWidgets('offline: the shared title, the screen body and Try again', (
    tester,
  ) async {
    var retries = 0;
    await forEachLayout(
      tester,
      (context) => CatalogueStatusView.offline(
        body: l10nOf(context).fieldOfflineBody,
        onRetry: () => retries++,
      ),
      (layout) async {
        expectNoOverflow(tester);
        expect(find.byType(AppOfflineState), findsOneWidget);
        final l10n = layout.locale.languageCode == 'ar' ? ar : en;
        expect(find.text(l10n.catalogueOfflineTitle), findsOneWidget);
        expect(find.text(l10n.fieldOfflineBody), findsOneWidget);
        expectLocalizedLabel(
          tester,
          find.byType(AppButton),
          en: en.catalogueTryAgain,
          ar: ar.catalogueTryAgain,
        );
        // Nothing about Saved (FR-036): one action only.
        expect(find.byType(AppButton), findsOneWidget);
        await tester.tap(find.byType(AppButton));
      },
      gutter: false,
    );
    expect(retries, ComponentLayout.all.length);
  });

  testWidgets('failure: the screen title and body, Try again once', (
    tester,
  ) async {
    var retries = 0;
    await forEachLayout(
      tester,
      (context) => CatalogueStatusView.failure(
        failure: const Failure.server(statusCode: 503, message: 'raw text'),
        title: l10nOf(context).exploreLoadErrorTitle,
        body: l10nOf(context).exploreLoadErrorBody,
        onRetry: () => retries++,
      ),
      (layout) async {
        expectNoOverflow(tester);
        expect(find.byType(AppErrorState), findsOneWidget);
        final l10n = layout.locale.languageCode == 'ar' ? ar : en;
        expect(find.text(l10n.exploreLoadErrorTitle), findsOneWidget);
        expect(find.text(l10n.exploreLoadErrorBody), findsOneWidget);
        expect(find.textContaining('raw text'), findsNothing);
        expect(find.byType(AppButton), findsOneWidget);
        await tester.tap(find.byType(AppButton));
      },
      gutter: false,
    );
    expect(retries, ComponentLayout.all.length);
  });

  testWidgets('failure with no title or body: the shared title and the '
      'failure message', (tester) async {
    await pumpComponent(
      tester,
      (_) => CatalogueStatusView.failure(
        failure: const Failure.network(),
        onRetry: () {},
      ),
      gutter: false,
    );

    expect(find.text(en.catalogueErrorTitle), findsOneWidget);
    expect(find.text(en.errorNetwork), findsOneWidget);
    expect(find.text(en.catalogueTryAgain), findsOneWidget);
  });

  testWidgets("offline takes the screen's own title", (tester) async {
    await pumpComponent(
      tester,
      (_) => CatalogueStatusView.offline(
        title: en.exploreLoadErrorTitle,
        body: en.exploreLoadErrorBody,
        onRetry: () {},
      ),
      gutter: false,
    );

    expect(find.text(en.exploreLoadErrorTitle), findsOneWidget);
    expect(find.text(en.catalogueOfflineTitle), findsNothing);
  });

  group('placement', () {
    for (final (name, view) in [
      (
        'offline',
        CatalogueStatusView.offline(body: 'body', onRetry: () {}),
      ),
      (
        'failure',
        CatalogueStatusView.failure(
          failure: const Failure.unknown(),
          onRetry: () {},
        ),
      ),
    ]) {
      testWidgets('$name: on its own it scrolls, even when it fits, so a '
          'pull reaches the page', (tester) async {
        await tester.pumpApp(SizedBox.expand(child: view));

        expect(find.byType(CatalogueStateLayout), findsOneWidget);
        final scroll = tester.widget<SingleChildScrollView>(
          find.byType(SingleChildScrollView),
        );
        expect(scroll.physics, isA<AlwaysScrollableScrollPhysics>());
      });
    }

    testWidgets('embedded: only the inset, in the page that scrolls', (
      tester,
    ) async {
      await tester.pumpApp(
        CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: CatalogueStatusView.offline(
                body: 'body',
                onRetry: () {},
                embedded: true,
              ),
            ),
          ],
        ),
      );

      expect(find.byType(CatalogueStateLayout), findsNothing);
      expect(find.byType(SingleChildScrollView), findsNothing);
      final inset = tester.widget<Padding>(
        find
            .ancestor(
              of: find.byType(AppOfflineState),
              matching: find.byType(Padding),
            )
            .first,
      );
      expect(inset.padding, CatalogueStateLayout.padding);
    });
  });
}
