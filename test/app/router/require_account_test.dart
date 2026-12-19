import 'package:apply_uni_app/app/router/account_prompt.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/require_account.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_samples.dart';
import '../../helpers/pump_app.dart';

final AppLocalizations _en = lookupAppLocalizations(const Locale('en'));

/// The screen that needs an account.
const _screen = '/explore/programme/7';

/// Where the action leads, with a query, as Apply's location carries one:
/// not the current screen (005 FR-027).
const _returnTo = '/explore/programme/7/apply?university=3';

const _prompt = AccountPrompt(
  title: 'Sign in to save',
  message: 'An account keeps your list.',
);

/// `requireAccount` (spec 005 T058, FR-026; was 003 FR-043).
void main() {
  late GoRouter router;
  late List<bool> answers;
  late AccountPrompt prompt;

  setUp(() {
    answers = [];
    prompt = _prompt;
  });

  /// A screen with a button that asks for an account, and Sign in and
  /// Create account stand-ins that show their location.
  Future<void> pumpScreen(WidgetTester tester, AuthState authState) async {
    Widget location(BuildContext _, GoRouterState state) =>
        Scaffold(body: Text('at ${state.uri}'));
    router = GoRouter(
      initialLocation: _screen,
      routes: [
        GoRoute(
          path: '/explore/programme/:id',
          builder: (context, _) => Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async => answers.add(
                  await requireAccount(
                    context,
                    returnTo: _returnTo,
                    prompt: prompt,
                  ),
                ),
                child: const Text('Save'),
              ),
            ),
          ),
        ),
        GoRoute(path: AppRoutes.signInPath, builder: location),
        GoRoute(path: AppRoutes.signUpPath, builder: location),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpRouterApp(router, authState: authState);
  }

  String top() => router.routerDelegate.state.uri.toString();

  Future<void> tapSave(WidgetTester tester) async {
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  testWidgets('signed in → true, with no sheet and nothing opened', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const AuthState.authenticated(student: sampleStudent),
    );
    await tapSave(tester);

    expect(answers, [true]);
    expect(find.byType(AppAccountPromptSheet), findsNothing);
    expect(top(), _screen);
    expect(router.canPop(), isFalse);
  });

  testWidgets("a guest → the sheet with the prompt's copy and the three "
      'actions; no answer until it closes', (tester) async {
    await pumpScreen(tester, const AuthState.guest());
    await tapSave(tester);

    expect(find.byType(AppAccountPromptSheet), findsOneWidget);
    expect(find.text(_prompt.title), findsOneWidget);
    expect(find.text(_prompt.message), findsOneWidget);
    for (final label in [
      _en.guestPromptSignIn,
      _en.accountPromptCreateAccount,
      _en.accountPromptStay,
    ]) {
      expect(find.widgetWithText(AppButton, label), findsOneWidget);
    }
    expect(answers, isEmpty);
    expect(top(), _screen);
  });

  for (final (label, path) in [
    (_en.guestPromptSignIn, AppRoutes.signInPath),
    (_en.accountPromptCreateAccount, AppRoutes.signUpPath),
  ]) {
    testWidgets('"$label" → false, and $path is pushed with the return '
        'location; back returns to the screen', (tester) async {
      await pumpScreen(tester, const AuthState.guest());
      await tapSave(tester);
      await tester.tap(find.widgetWithText(AppButton, label));
      await tester.pumpAndSettle();

      expect(answers, [false]);
      expect(find.byType(AppAccountPromptSheet), findsNothing);
      final pushed = AppRoutes.withFrom(path, _returnTo);
      expect(top(), pushed);
      expect(find.text('at $pushed'), findsOneWidget);

      router.pop();
      await tester.pumpAndSettle();
      expect(top(), _screen);
      expect(find.text('Save'), findsOneWidget);
    });
  }

  testWidgets('"Stay as a guest" → false, and nothing opens', (tester) async {
    await pumpScreen(tester, const AuthState.guest());
    await tapSave(tester);
    await tester.tap(find.widgetWithText(AppButton, _en.accountPromptStay));
    await tester.pumpAndSettle();

    expect(answers, [false]);
    expect(find.byType(AppAccountPromptSheet), findsNothing);
    expect(top(), _screen);
    expect(router.canPop(), isFalse);
  });

  testWidgets('a tap on the dimmed page → false, and nothing opens', (
    tester,
  ) async {
    await pumpScreen(tester, const AuthState.guest());
    await tapSave(tester);
    await tester.tapAt(const Offset(200, 20));
    await tester.pumpAndSettle();

    expect(answers, [false]);
    expect(find.byType(AppAccountPromptSheet), findsNothing);
    expect(top(), _screen);
    expect(router.canPop(), isFalse);
  });

  testWidgets("the prompt's icon, emphasis and last label reach the sheet "
      '(F.9); the last label closes it like "Stay as a guest"', (
    tester,
  ) async {
    prompt = AccountPrompt(
      title: _en.savedPromptTitle,
      message: _en.savedPromptMessage('Diploma'),
      icon: AppIcons.heart,
      emphasis: 'Diploma',
      stayLabel: _en.savedPromptNotNow,
    );
    await pumpScreen(tester, const AuthState.guest());
    await tapSave(tester);

    final sheet = tester.widget<AppAccountPromptSheet>(
      find.byType(AppAccountPromptSheet),
    );
    expect(sheet.icon, AppIcons.heart);
    expect(sheet.emphasis, 'Diploma');
    expect(sheet.stayLabel, _en.savedPromptNotNow);
    expect(find.widgetWithText(AppButton, _en.accountPromptStay), findsNothing);

    await tester.tap(find.widgetWithText(AppButton, _en.savedPromptNotNow));
    await tester.pumpAndSettle();
    expect(answers, [false]);
    expect(top(), _screen);
    expect(router.canPop(), isFalse);
  });

  testWidgets('a prompt without them gets the sign-in glyph and "Stay as a '
      'guest"', (tester) async {
    await pumpScreen(tester, const AuthState.guest());
    await tapSave(tester);
    final sheet = tester.widget<AppAccountPromptSheet>(
      find.byType(AppAccountPromptSheet),
    );
    expect(sheet.icon, AppIcons.logIn);
    expect(sheet.emphasis, isNull);
    expect(sheet.stayLabel, _en.accountPromptStay);
  });

  test('AccountPrompt compares by all its parts', () {
    const base = AccountPrompt(title: 't', message: 'm');
    expect(base, const AccountPrompt(title: 't', message: 'm'));
    expect(
      base,
      isNot(const AccountPrompt(title: 't', message: 'm', emphasis: 'm')),
    );
    expect(
      base,
      isNot(const AccountPrompt(title: 't', message: 'm', stayLabel: 's')),
    );
    expect(
      base,
      isNot(
        const AccountPrompt(title: 't', message: 'm', icon: AppIcons.heart),
      ),
    );
  });
}
