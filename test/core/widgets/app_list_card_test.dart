import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_card.dart';
import 'package:apply_uni_app/core/widgets/app_list_card.dart';
import 'package:apply_uni_app/core/widgets/app_list_row.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

typedef _RowSample = ({String title, String subtitle});

/// The export's list card (Components.dc.html §3), per language.
const _short = <String, List<_RowSample>>{
  'en': [
    (title: 'جامعة APU', subtitle: 'Malaysia · 5800 / year'),
    (
      title: 'Diploma in Accounting',
      subtitle: '2 Years. · March, July, September, November.',
    ),
    (title: 'MAHSA University', subtitle: '1900 / year'),
    (title: 'Passport', subtitle: 'passport.jpg · 1.1 MB'),
  ],
  'ar': [
    (title: 'Asia Pacific University (APU)', subtitle: 'ماليزيا · 5800 / سنة'),
    (title: 'دبلوم المحاسبة', subtitle: 'سنتان · مارس، يوليو، سبتمبر، نوفمبر'),
    (title: 'جامعة ماهسا', subtitle: '1900 / سنة'),
    (title: 'جواز السفر', subtitle: 'passport.jpg · 1.1 MB'),
  ],
};

const _long = <String, List<_RowSample>>{
  'en': [
    (
      title:
          'Asia Pacific University of Technology and Innovation (APU), Kuala '
          'Lumpur campus',
      subtitle:
          'Diploma in Accounting and Finance with Islamic Banking · 2 years '
          '· March, July, September and November intakes',
    ),
    (
      title: 'Diploma in Accounting and Finance with Islamic Banking',
      subtitle: '2 Years. · March, July, September, November.',
    ),
  ],
  'ar': [
    (
      title: 'جامعة آسيا والمحيط الهادئ للتكنولوجيا والابتكار، حرم كوالالمبور',
      subtitle:
          'دبلوم المحاسبة والمالية مع الصيرفة الإسلامية · سنتان · مواعيد '
          'القبول في مارس ويوليو وسبتمبر ونوفمبر',
    ),
    (
      title: 'دبلوم المحاسبة والمالية مع الصيرفة الإسلامية',
      subtitle: 'سنتان · مارس، يوليو، سبتمبر، نوفمبر',
    ),
  ],
};

const _px = 0.01;
const _cardKey = Key('card');

Key _rowKey(int i) => ValueKey('row$i');

List<_RowSample> _samples(
  BuildContext context,
  Map<String, List<_RowSample>> samples,
) => samples[Localizations.localeOf(context).languageCode]!;

/// The export's mix of leading and trailing options, one per row.
const _options = <(AppRowLeading, AppRowTrailing)>[
  (AppRowLeading.logo(null), AppRowTrailing.chevron),
  (AppRowLeading.none, AppRowTrailing.check),
  (AppRowLeading.checkbox(false), AppRowTrailing.badge('Saved')),
  (AppRowLeading.icon(AppIcons.fileCheck), AppRowTrailing.added('Added')),
];

/// A card of [samples]' rows. [dividers] is what each row is created with,
/// which the card must override.
Widget _card(
  BuildContext context,
  Map<String, List<_RowSample>> samples, {
  bool dividers = false,
  VoidCallback? onTap,
  bool plain = false,
}) {
  final rows = _samples(context, samples);
  return AppListCard(
    key: _cardKey,
    rows: [
      for (var i = 0; i < rows.length; i++)
        AppListRow(
          key: _rowKey(i),
          title: rows[i].title,
          subtitle: rows[i].subtitle,
          leading: _options[i % _options.length].$1,
          trailing: _options[i % _options.length].$2,
          divider: dividers,
          onTap: plain ? null : onTap ?? () {},
        ),
    ],
  );
}

Finder _in(Key key, Finder matching) =>
    find.descendant(of: find.byKey(key), matching: matching);

/// A row's visual box: its divider and padding.
Finder _rowBox(int i) => _in(_rowKey(i), find.byType(Container)).first;

BoxDecoration _rowDecoration(WidgetTester tester, int i) =>
    tester.widget<Container>(_rowBox(i)).decoration! as BoxDecoration;

/// The card's own box: fill and border.
Finder _cardBox() => find
    .descendant(
      of: find.byType(AppCard),
      matching: find.byType(Container),
    )
    .first;

/// The inner corner the end rows take: the card's, inside its hairline.
Radius get _inner => AppRadii.card - Radius.circular(AppStrokes.hairline);

RoundedRectangleBorder _expectedShape(int i, int count) =>
    RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: i == 0 ? _inner : Radius.zero,
        bottom: i == count - 1 ? _inner : Radius.zero,
      ),
    );

void main() {
  for (final dividers in [false, true]) {
    testWidgets('an AppCard with no padding; every row after the first gets '
        'a Line hairline on top, whatever the caller passed '
        '(divider: $dividers)', (tester) async {
      await forEachLayout(
        tester,
        (context) => _card(context, _short, dividers: dividers),
        (layout) {
          expectNoOverflow(tester);
          final card = tester.widget<AppCard>(find.byType(AppCard));
          expect(card.padding, EdgeInsetsDirectional.zero);
          expect(card.large, isFalse);
          expect(card.onTap, isNull);

          final cardRect = tester.getRect(_cardBox());
          final count = _short['en']!.length;
          for (var i = 0; i < count; i++) {
            final decoration = _rowDecoration(tester, i);
            expect(
              decoration.border,
              i == 0
                  ? isNull
                  : Border(
                      top: BorderSide(
                        color: AppColors.line,
                        width: AppStrokes.hairline,
                      ),
                    ),
              reason: 'row $i',
            );
            // The card's white shows through: rows paint no background.
            expect(decoration.color, isNull, reason: 'row $i');
            // Rows fill the card inside its hairline, edge to edge.
            final row = tester.getRect(_rowBox(i));
            expect(
              row.width,
              moreOrLessEquals(
                cardRect.width - 2 * AppStrokes.hairline,
                epsilon: _px,
              ),
            );
            expect(
              row.left - cardRect.left,
              moreOrLessEquals(AppStrokes.hairline, epsilon: _px),
            );
          }
          // Stacked with no gap, from the top hairline to the bottom one.
          expect(
            tester.getRect(_rowBox(0)).top - cardRect.top,
            moreOrLessEquals(AppStrokes.hairline, epsilon: _px),
          );
          for (var i = 1; i < count; i++) {
            expect(
              tester.getRect(_rowBox(i)).top,
              moreOrLessEquals(
                tester.getRect(_rowBox(i - 1)).bottom,
                epsilon: _px,
              ),
            );
          }
          expect(
            cardRect.bottom - tester.getRect(_rowBox(count - 1)).bottom,
            moreOrLessEquals(AppStrokes.hairline, epsilon: _px),
          );
        },
      );
    });
  }

  testWidgets('the end rows take the card inner corners, so nothing clips', (
    tester,
  ) async {
    await forEachLayout(tester, (context) => _card(context, _short), (_) {
      final count = _short['en']!.length;
      for (var i = 0; i < count; i++) {
        final surface = tester.widget<InteractiveSurface>(
          _in(_rowKey(i), find.byType(InteractiveSurface)),
        );
        expect(surface.shape, _expectedShape(i, count), reason: 'row $i');
      }
      expect(
        find.descendant(
          of: find.byKey(_cardKey),
          matching: find.byWidgetPredicate(
            (w) => w is ClipRRect || w is ClipPath || w is ClipRect,
          ),
        ),
        findsNothing,
      );
    });
  });

  testWidgets('a single row takes all four corners', (tester) async {
    await pumpComponent(
      tester,
      (_) => AppListCard(
        rows: [
          AppListRow(
            key: _rowKey(0),
            title: 'Passport',
            leading: AppRowLeading.none,
            trailing: AppRowTrailing.chevron,
            divider: true,
            onTap: () {},
          ),
        ],
      ),
    );
    final surface = tester.widget<InteractiveSurface>(
      _in(_rowKey(0), find.byType(InteractiveSurface)),
    );
    expect(surface.shape, _expectedShape(0, 1));
    expect(_rowDecoration(tester, 0).border, isNull);
  });

  testWidgets('pressed: the overlay follows the end rows corners', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.pressed},
        child: _card(context, _short),
      ),
      (_) {
        final count = _short['en']!.length;
        for (var i = 0; i < count; i++) {
          final overlay =
              tester
                      .widget<DecoratedBox>(
                        _in(
                          _rowKey(i),
                          find.byWidgetPredicate(
                            (w) =>
                                w is DecoratedBox &&
                                w.position == DecorationPosition.foreground &&
                                w.decoration is ShapeDecoration,
                          ),
                        ),
                      )
                      .decoration
                  as ShapeDecoration;
          expect(overlay.color, AppStateTokens.pressedOverlayOnLight);
          expect(overlay.shape, _expectedShape(i, count), reason: 'row $i');
        }
      },
    );
  });

  testWidgets('focus: each row ring is inset inside the row, the end rows '
      'follow the card corners, and nothing clips it', (tester) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.focused},
        child: _card(context, _short),
      ),
      (_) {
        final count = _short['en']!.length;
        final gap = AppStateTokens.focusRingGap;
        final card = tester.getRect(_cardBox());
        for (var i = 0; i < count; i++) {
          final ring = _in(_rowKey(i), find.byType(PositionedDirectional));
          expect(ring, findsOneWidget, reason: 'row $i');
          final row = tester.getRect(_rowBox(i));
          final ringRect = tester.getRect(ring);
          expect(
            ringRect,
            rectMoreOrLessEquals(row.deflate(gap), epsilon: _px),
            reason: 'row $i',
          );
          // Inside the row, so inside the card, its border and corners.
          expect(row.intersect(ringRect), ringRect, reason: 'row $i');
          expect(card.intersect(ringRect), ringRect, reason: 'row $i');

          final shape =
              (tester
                              .widget<DecoratedBox>(
                                find.descendant(
                                  of: ring,
                                  matching: find.byType(DecoratedBox),
                                ),
                              )
                              .decoration
                          as ShapeDecoration)
                      .shape
                  as RoundedRectangleBorder;
          expect(shape.side.color, AppColors.navy);
          expect(shape.side.width, AppStateTokens.focusRingWidth);
          expect(shape.side.strokeAlign, BorderSide.strokeAlignInside);
          // The end rows' corners shrink by the gap, parallel to the card's.
          final corner = _inner - Radius.circular(gap);
          expect(
            shape.borderRadius,
            BorderRadius.vertical(
              top: i == 0 ? corner : Radius.zero,
              bottom: i == count - 1 ? corner : Radius.zero,
            ),
            reason: 'row $i',
          );
          expect(
            find.ancestor(
              of: ring,
              matching: find.byWidgetPredicate(
                (w) => w is ClipRRect || w is ClipPath || w is ClipRect,
              ),
            ),
            findsNothing,
          );
        }
      },
    );
  });

  testWidgets('long rows wrap without overflow in every layout, and mirror '
      'in ar', (tester) async {
    await forEachLayout(tester, (context) => _card(context, _long), (
      layout,
    ) {
      expectNoOverflow(tester);
      final rtl = layout.locale.languageCode == 'ar';
      final card = tester.getRect(_cardBox());
      final logo = tester.getRect(_in(_rowKey(0), find.byType(AppImage)));
      final start = rtl ? card.right - logo.right : logo.left - card.left;
      expect(
        start,
        moreOrLessEquals(
          AppStrokes.hairline + AppSpacing.rowPaddingX,
          epsilon: _px,
        ),
      );
    });
  });

  testWidgets('each row is its own item for screen readers', (tester) async {
    final handle = tester.ensureSemantics();
    await forEachLayout(tester, (context) => _card(context, _short), (_) {
      final count = _short['en']!.length;
      for (var i = 0; i < count; i++) {
        final en = _short['en']![i];
        final ar = _short['ar']![i];
        final trailing = switch (_options[i].$2) {
          AppRowBadgeTrailing(:final label) ||
          AppRowAddedTrailing(:final label) => '\n$label',
          _ => '',
        };
        expectLocalizedLabel(
          tester,
          find.byKey(_rowKey(i)),
          en: '${isolate(en.title)}\n${en.subtitle}$trailing',
          ar: '${isolate(ar.title)}\n${ar.subtitle}$trailing',
        );
        expect(
          tester.getSemantics(_in(_rowKey(i), find.byType(InteractiveSurface))),
          containsSemantics(hasTapAction: true, isEnabled: true),
        );
      }
    });
    handle.dispose();
  });

  testWidgets('plain rows (no onTap) are each their own item too, with no '
      'tap action and no disabled state', (tester) async {
    final handle = tester.ensureSemantics();
    await forEachLayout(
      tester,
      (context) => _card(context, _short, plain: true),
      (
        _,
      ) {
        expect(find.byType(InteractiveSurface), findsNothing);
        final count = _short['en']!.length;
        for (var i = 0; i < count; i++) {
          final en = _short['en']![i];
          final ar = _short['ar']![i];
          final trailing = switch (_options[i].$2) {
            AppRowBadgeTrailing(:final label) ||
            AppRowAddedTrailing(:final label) => '\n$label',
            _ => '',
          };
          expectLocalizedLabel(
            tester,
            find.byKey(_rowKey(i)),
            en: '${isolate(en.title)}\n${en.subtitle}$trailing',
            ar: '${isolate(ar.title)}\n${ar.subtitle}$trailing',
          );
          expect(
            tester.getSemantics(find.byKey(_rowKey(i))),
            containsSemantics(
              hasTapAction: false,
              hasEnabledState: false,
              isFocusable: false,
            ),
            reason: 'row $i',
          );
        }
      },
    );
    handle.dispose();
  });
}
