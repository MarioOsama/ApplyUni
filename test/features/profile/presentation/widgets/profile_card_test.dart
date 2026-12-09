// The profile card and its sign-in method chips (spec 009 T046, PR.1,
// PR.4) against the page test standard (tasks.md, PTS): en and ar at
// 360 x 640, text scale 1.3, long values, labels and 48 x 48 targets.
import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/auth/domain/entities/sign_in_methods.dart';
import 'package:apply_uni_app/features/auth/domain/entities/student.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/profile_card.dart';
import 'package:apply_uni_app/features/profile/presentation/widgets/sign_in_method_chips.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

AppLocalizations _l10n(Locale locale) => lookupAppLocalizations(locale);

final List<ComponentLayout> _small = [
  for (final locale in ComponentLayout.locales)
    ComponentLayout(
      locale: locale,
      size: ComponentLayout.smallSize,
      textScale: ComponentLayout.largeTextScale,
    ),
];

const Student _layla = Student(
  firstName: 'Layla',
  lastName: 'Al-Sayed',
  email: 'layla@example.com',
  phoneNumber: '+201001234567',
  userId: 'u1',
);

final Student _long = Student(
  firstName: 'N'.padRight(30, 'a'),
  lastName: 'S'.padRight(30, 'b'),
  email: '${'x'.padRight(40, 'k')}@privaterelay.appleid.com',
  userId: 'u2',
  hasPassword: false,
);

Widget _card(
  Student student,
  SignInMethods methods, {
  VoidCallback? onTap,
}) => ProfileCard(student: student, methods: methods, onTap: onTap ?? () {});

void main() {
  group('SignInMethodChips', () {
    testWidgets('one chip per known method, in the order Password, Google, '
        'Apple', (tester) {
      return forEachLayout(
        tester,
        (_) => const SignInMethodChips(
          methods: SignInMethods(google: true, apple: true),
        ),
        (layout) {
          final l10n = _l10n(layout.locale);
          expectNoOverflow(tester);
          expect(find.text(l10n.authPasswordLabel), findsOneWidget);
          expect(find.text('Google'), findsOneWidget);
          expect(find.text('Apple'), findsOneWidget);
          expect(find.byType(AppProviderPill), findsNWidgets(2));
          final x = [
            tester.getCenter(find.text(l10n.authPasswordLabel)).dx,
            tester.getCenter(find.text('Google')).dx,
            tester.getCenter(find.text('Apple')).dx,
          ];
          // Wraps at 360 x 1.3, so compare along the reading direction only
          // when they share a row.
          if (tester.getCenter(find.text('Google')).dy ==
              tester.getCenter(find.text(l10n.authPasswordLabel)).dy) {
            expect(
              layout.locale.languageCode == 'ar' ? x[0] > x[1] : x[0] < x[1],
              isTrue,
            );
          }
        },
      );
    });

    testWidgets('a provider-only account has no Password chip, and each chip '
        'is one labelled item', (tester) {
      return forEachLayout(
        tester,
        (_) => const SignInMethodChips(
          methods: SignInMethods(password: false, apple: true),
        ),
        (layout) {
          final l10n = _l10n(layout.locale);
          expect(find.text(l10n.authPasswordLabel), findsNothing);
          expect(find.text('Google'), findsNothing);
          final pill = tester.widget<AppProviderPill>(
            find.byType(AppProviderPill),
          );
          expect(pill.provider, SocialProvider.apple);
          expect(
            tester.getSemantics(find.byType(AppProviderPill)).label,
            'Apple',
          );
        },
      );
    });

    testWidgets('the Password chip reads its label to a screen reader', (
      tester,
    ) {
      return forEachLayout(
        tester,
        (_) => const SignInMethodChips(methods: SignInMethods()),
        (layout) {
          final l10n = _l10n(layout.locale);
          final handle = tester.ensureSemantics();
          expect(find.bySemanticsLabel(l10n.authPasswordLabel), findsOneWidget);
          handle.dispose();
        },
      );
    });
  });

  group('ProfileCard', () {
    testWidgets('PR.1: avatar initials, name, email and chips, no overflow '
        '(PTS 1)', (tester) {
      return forEachLayout(
        tester,
        (_) => _card(_layla, const SignInMethods(google: true)),
        (layout) {
          final l10n = _l10n(layout.locale);
          expectNoOverflow(tester);
          expect(find.byType(AppInitialsAvatar), findsOneWidget);
          expect(find.textContaining('Layla'), findsOneWidget);
          expect(find.textContaining('layla@example.com'), findsOneWidget);
          expect(find.text(l10n.authPasswordLabel), findsOneWidget);
          expect(find.text('Google'), findsOneWidget);
          expect(find.byIcon(AppIcons.chevronRight), findsOneWidget);
        },
      );
    });

    testWidgets('a 60-character name and a 64-character relay email stay in '
        'the card, the email on one line (PTS 2, PR.4)', (tester) {
      return forEachLayout(
        tester,
        (_) => _card(_long, const SignInMethods(password: false, apple: true)),
        (layout) {
          expectNoOverflow(tester);
          final email = find.textContaining('@privaterelay.appleid.com');
          expect(email, findsOneWidget);
          final text = tester.widget<Text>(email);
          expect(text.maxLines, 1);
          expect(text.overflow, TextOverflow.ellipsis);
          expect(
            tester.getRect(find.byType(ProfileCard)).right,
            greaterThanOrEqualTo(tester.getRect(email).right),
          );
        },
        layouts: _small,
      );
    });

    testWidgets('the whole card is one button with the name and email as '
        'its label, and a 48 x 48 target (PTS 3)', (tester) {
      var taps = 0;
      return forEachLayout(
        tester,
        (_) => _card(
          _layla,
          const SignInMethods(),
          onTap: () => taps++,
        ),
        (layout) async {
          final handle = tester.ensureSemantics();
          final node = tester.getSemantics(find.byType(ProfileCard));
          expect(node.label, contains('Layla Al-Sayed'));
          expect(node.label, contains('layla@example.com'));
          expect(
            node.getSemanticsData().hasAction(SemanticsAction.tap),
            isTrue,
          );
          expectMinTapTarget(tester, find.byType(ProfileCard));
          handle.dispose();

          await tester.tap(find.byType(ProfileCard));
          await tester.pump();
          expect(taps, greaterThan(0));
        },
      );
    });

    testWidgets('no name: the email is the title and shows once', (
      tester,
    ) {
      return forEachLayout(
        tester,
        (_) => _card(
          const Student(firstName: '', lastName: '', email: 'only@example.com'),
          const SignInMethods(),
        ),
        (layout) {
          expectNoOverflow(tester);
          expect(find.textContaining('only@example.com'), findsOneWidget);
        },
      );
    });
  });

  test('displayName falls back to the email, then nothing', () {
    expect(ProfileCard.displayName(_layla), 'Layla Al-Sayed');
    expect(
      ProfileCard.displayName(
        const Student(firstName: ' ', lastName: '', email: 'a@b.co'),
      ),
      'a@b.co',
    );
    expect(ProfileCard.displayName(Student.empty), '');
  });
}
