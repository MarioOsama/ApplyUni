// An application in progress when the session ends, or when the account
// changes (spec 006 US6 #5, FR-009, research R5; T059), on the app's real
// router and a real selection store.
import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/apply_form_page.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/review_page.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_bar.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/auth/presentation/pages/sign_in_page.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/explore_page.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../features/auth/auth_samples.dart';
import '../../helpers/apply_flow_harness.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

void main() {
  late ApplyFlowHarness app;

  setUp(() {
    app = ApplyFlowHarness()..setUp();
  });

  tearDown(sl.reset);

  /// A signed-in student with three universities picked, on Review: the
  /// form is open under it, with the student's draft saved.
  Future<void> openReview(WidgetTester tester) async {
    app.startSelection();
    await app.pump(
      tester,
      initial: const AuthState.authenticated(student: sampleStudent),
    );
    await tester.tap(find.byType(SelectionBar));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, _en.applyContinue(3)));
    await tester.pumpAndSettle();
    expect(find.byType(ApplyFormPage), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, _en.applyReview));
    await tester.pumpAndSettle();
    expect(find.byType(ReviewPage), findsOneWidget);
    expect(app.location, AppRoutes.applyReviewPath);
  }

  Finder sendButton() => find.widgetWithText(AppButton, _en.applySendTo(3));

  testWidgets('expiring on Review opens Sign in with Review as the '
      'return, and keeps the selection and the draft', (tester) async {
    await openReview(tester);
    await app.expire(tester);

    expect(find.byType(SignInPage), findsOneWidget);
    expect(
      app.location,
      '/sign-in?reason=expired&from=%2Fapply%2Freview',
    );
    expect(app.repository.current?.count, 3);
    expect(app.store.draft?.ownerUserId, sampleUserId);
  });

  testWidgets('the same student signs back in → Review, with the '
      'selection and their draft (rule 8)', (tester) async {
    await openReview(tester);
    await app.expire(tester);
    await app.signInAs(tester, sampleSession, returning: true);

    expect(find.byType(SignInPage), findsNothing);
    expect(app.location, AppRoutes.applyReviewPath);
    expect(find.byType(ReviewPage), findsOneWidget);
    expect(sendButton(), findsOneWidget);
    expect(app.repository.current?.count, 3);
    expect(app.store.draft?.fullName, 'Test Student');
  });

  testWidgets('a different student signs in → Explore, the selection '
      'kept; the form fills from their account, not the old draft', (
    tester,
  ) async {
    await openReview(tester);
    expect(app.store.draft?.fullName, 'Test Student');
    await app.expire(tester);
    await app.signInAs(tester, otherSession, returning: false);

    expect(find.byType(ReviewPage), findsNothing);
    expect(app.location, AppRoutes.explorePath);
    expect(find.byType(ExplorePage), findsOneWidget);
    expect(find.byType(SelectionBar), findsOneWidget);
    expect(app.repository.current?.count, 3);

    await tester.tap(find.byType(SelectionBar));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, _en.applyContinue(3)));
    await tester.pumpAndSettle();

    expect(find.byType(ApplyFormPage), findsOneWidget);
    expect(app.prefill?.ownerUserId, otherStudent.userId);
    expect(app.prefill?.fullName, 'Other Person');
    expect(find.text('Other Person'), findsOneWidget);
    expect(find.text('Test Student'), findsNothing);
  });

  testWidgets('signing out clears the selection and the draft', (
    tester,
  ) async {
    await openReview(tester);
    app.authBloc.add(const AuthEvent.signOutRequested());
    await tester.pumpAndSettle();

    expect(app.repository.current, isNull);
    expect(app.store.draft, isNull);
    expect(find.byType(ReviewPage), findsNothing);
    expect(find.byType(SelectionBar), findsNothing);
  });
}
