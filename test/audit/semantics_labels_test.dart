/// Semantics audit, part 1: icon-only controls announce their localized
/// label (spec 002, T090, US5 #3, FR-044).
///
/// Each check runs in `en` and `ar` (through `forEachLayout`) and compares
/// with the generated localizations, never with a literal. A label
/// hardcoded in English fails the `ar` layouts. Every check first asserts
/// that the control is on screen, so a finder that silently matches
/// nothing can't pass.
library;

import 'package:apply_uni_app/core/auth/social_auth_service.dart';
import 'package:apply_uni_app/core/auth/social_provider_name.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/core/widgets/src/nav_bell_button.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/component_harness.dart';
import 'semantics_cases.dart';

void main() {
  group('icon-only controls announce their localized label', () {
    testWidgets('outlined and floating icon buttons', (tester) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (context) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconButton.outlined(
                icon: AppIcons.plus,
                semanticLabel: context.l10n.actionShare,
                onPressed: () {},
              ),
              AppIconButton.floating(
                icon: AppIcons.x,
                semanticLabel: context.l10n.actionClose,
                onPressed: () {},
              ),
            ],
          ),
          (layout) {
            expectLabel(
              tester,
              controlOf(AppIcons.plus),
              (l) => l.actionShare,
              (l) => l.actionShare,
            );
            expectLabel(
              tester,
              controlOf(AppIcons.x),
              (l) => l.actionClose,
              (l) => l.actionClose,
            );
          },
        );
      });
    });

    testWidgets('back bar: back button', (tester) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (_) => AppAppBar.back(title: 'T', onBack: () {}),
          (layout) => expectLabel(
            tester,
            controlOf(AppIcons.chevronLeft, type: InteractiveSurface),
            (l) => l.actionBack,
            (l) => l.actionBack,
          ),
          gutter: false,
        );
      });
    });

    testWidgets('modal bar: back and close', (tester) async {
      await withSemantics(tester, () async {
        await forEachLayout(
          tester,
          (_) => AppAppBar.modal(title: 'T', onBack: () {}),
          (layout) => expectLabel(
            tester,
            controlOf(AppIcons.chevronLeft, type: InteractiveSurface),
            (l) => l.actionBack,
            (l) => l.actionBack,
          ),
          gutter: false,
        );
        await forEachLayout(
          tester,
          (_) => AppAppBar.modal(title: 'T', onBack: () {}, close: true),
          (layout) => expectLabel(
            tester,
            controlOf(AppIcons.x, type: InteractiveSurface),
            (l) => l.actionClose,
            (l) => l.actionClose,
          ),
          gutter: false,
        );
      });
    });

    for (final unread in [false, true]) {
      testWidgets('root bar: bell ${unread ? 'with' : 'without'} unread and '
          'the language toggle', (tester) async {
        await withSemantics(tester, () {
          return forEachLayout(
            tester,
            (_) => AppAppBar.root(
              title: 'T',
              languageLabel: 'EN · ع',
              hasUnread: unread,
              onBell: () {},
              onLanguage: () {},
            ),
            (layout) {
              expectLabel(
                tester,
                find.byType(NavBellButton),
                (l) =>
                    unread ? l.notificationsUnreadLabel : l.notificationsLabel,
                (l) =>
                    unread ? l.notificationsUnreadLabel : l.notificationsLabel,
              );
              expectLabel(
                tester,
                find.ancestor(
                  of: find.text('EN · ع'),
                  matching: find.byType(InteractiveSurface),
                ),
                (l) => l.switchLanguageLabel,
                (l) => l.switchLanguageLabel,
              );
            },
            gutter: false,
          );
        });
      });
    }

    testWidgets('root bar: the bell with a count says how many are unread '
        '(spec 008 N.5)', (tester) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (_) => AppAppBar.root(
            title: 'T',
            languageLabel: 'EN · ع',
            hasUnread: false,
            unreadCount: 12,
            maxCount: 9,
            onBell: () {},
            onLanguage: () {},
          ),
          (layout) {
            expectLabel(
              tester,
              find.byType(NavBellButton),
              (l) => l.notificationsUnreadCount(12),
              (l) => l.notificationsUnreadCount(12),
            );
          },
          gutter: false,
        );
      });
    });

    testWidgets('hero bar: back, share and save', (tester) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (_) => AppAppBar.hero(onBack: () {}, onShare: () {}, onSave: () {}),
          (layout) {
            expectLabel(
              tester,
              controlOf(AppIcons.chevronLeft),
              (l) => l.actionBack,
              (l) => l.actionBack,
            );
            expectLabel(
              tester,
              controlOf(AppIcons.share),
              (l) => l.actionShare,
              (l) => l.actionShare,
            );
            expectLabel(
              tester,
              controlOf(AppIcons.heart),
              (l) => l.actionSave,
              (l) => l.actionSave,
            );
          },
          gutter: false,
        );
      });
    });

    testWidgets('action bar: the save heart', (tester) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (_) => AppActionBar.primary(
            label: 'Apply',
            onPressed: () {},
            onSave: () {},
          ),
          (layout) => expectLabel(
            tester,
            controlOf(AppIcons.heart),
            (l) => l.actionSave,
            (l) => l.actionSave,
          ),
          gutter: false,
        );
      });
    });

    testWidgets('list row: the trailing heart is announced as Save', (
      tester,
    ) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (_) => const AppListRow(
            title: 'APU',
            leading: AppRowLeading.none,
            trailing: AppRowTrailing.heart,
          ),
          (layout) {
            expect(find.byIcon(AppIcons.heart), findsOneWidget);
            final label = tester.getSemantics(find.byType(AppListRow)).label;
            final save = layout.locale.languageCode == 'ar'
                ? semAr.actionSave
                : semEn.actionSave;
            expect(label, contains(save));
          },
        );
      });
    });
  });

  // Spec 009's own controls and pictures (T076): the provider buttons, the
  // initials avatar and the logo pair announce a localized name, and none of
  // their logos is announced as an image.
  group('spec 009: provider buttons, avatar and logos', () {
    for (final compact in [false, true]) {
      testWidgets('provider button ${compact ? 'compact' : 'full'}: the '
          'label is its name, a button, its logo is silent', (tester) async {
        await withSemantics(tester, () {
          return forEachLayout(
            tester,
            (context) {
              final label = context.l10n.socialContinueWith(
                SocialProvider.google.brandName,
              );
              return compact
                  ? AppProviderButton.compact(
                      provider: SocialProvider.google,
                      label: label,
                      onPressed: () {},
                    )
                  : AppProviderButton(
                      provider: SocialProvider.google,
                      label: label,
                      onPressed: () {},
                    );
            },
            (layout) {
              final button = find.byType(AppProviderButton);
              expectLabel(
                tester,
                button,
                (l) => l.socialContinueWith(SocialProvider.google.brandName),
                (l) => l.socialContinueWith(SocialProvider.google.brandName),
              );
              final data = tester
                  .getSemantics(find.byType(InteractiveSurface))
                  .getSemanticsData();
              expect(data.flagsCollection.isButton, isTrue);
              expect(data.hasAction(SemanticsAction.tap), isTrue);
              expectNoImageNode(tester);
            },
          );
        });
      });
    }

    testWidgets('provider button busy: a disabled button that says it is '
        'signing in', (tester) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (context) => AppProviderButton(
            provider: SocialProvider.apple,
            label: context.l10n.socialContinueWith(
              SocialProvider.apple.brandName,
            ),
            isLoading: true,
            busyLabel: context.l10n.socialSigningIn(
              SocialProvider.apple.brandName,
            ),
            onPressed: () {},
          ),
          animated: true,
          (layout) {
            final button = find.byType(AppProviderButton);
            expectLabel(
              tester,
              button,
              (l) => l.socialSigningIn(SocialProvider.apple.brandName),
              (l) => l.socialSigningIn(SocialProvider.apple.brandName),
            );
            final data = tester
                .getSemantics(find.byType(InteractiveSurface))
                .getSemanticsData();
            expect(data.flagsCollection.isButton, isTrue);
            expect(data.flagsCollection.isEnabled, isFalse);
            expect(data.hasAction(SemanticsAction.tap), isFalse);
          },
        );
      });
    });

    testWidgets('initials avatar: "Profile picture of <name>", not the '
        'letters', (tester) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (context) => AppInitialsAvatar(
            name: 'Layla Al-Sayed',
            semanticLabel: context.l10n.profileAvatarLabel('Layla Al-Sayed'),
          ),
          (layout) {
            final avatar = find.byType(AppInitialsAvatar);
            expectLabel(
              tester,
              avatar,
              (l) => l.profileAvatarLabel('Layla Al-Sayed'),
              (l) => l.profileAvatarLabel('Layla Al-Sayed'),
            );
            expect(
              tester.getSemantics(avatar).getSemanticsData().label,
              isNot(contains('LA')),
              reason: 'the initials are decoration',
            );
          },
        );
      });
    });

    testWidgets('link logos: one announcement naming both, no image '
        'nodes', (tester) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (context) => AppProviderLinkLogos(
            provider: SocialProvider.google,
            label: context.l10n.linkAccountLogosLabel(
              SocialProvider.google.brandName,
            ),
          ),
          (layout) {
            expectLabel(
              tester,
              find.byType(AppProviderLinkLogos),
              (l) => l.linkAccountLogosLabel(SocialProvider.google.brandName),
              (l) => l.linkAccountLogosLabel(SocialProvider.google.brandName),
            );
            expectNoImageNode(tester);
          },
        );
      });
    });

    testWidgets('provider pill: its text is the label, the logo is silent', (
      tester,
    ) async {
      await withSemantics(tester, () {
        return forEachLayout(
          tester,
          (_) => AppProviderPill(
            provider: SocialProvider.apple,
            label: SocialProvider.apple.brandName,
          ),
          (layout) {
            expectLabel(
              tester,
              find.byType(AppProviderPill),
              (l) => SocialProvider.apple.brandName,
              (l) => SocialProvider.apple.brandName,
            );
            expectNoImageNode(tester);
          },
        );
      });
    });
  });
}
