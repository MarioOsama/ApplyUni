import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_notification_row.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// Every look the export draws: tone × read/unread × university on/off.
typedef _Variant = ({AppNotificationTone tone, bool unread, bool named});

final List<_Variant> _variants = [
  for (final tone in AppNotificationTone.values)
    for (final unread in [true, false])
      for (final named in [true, false])
        (tone: tone, unread: unread, named: named),
];

typedef _Sample = ({String title, String body, String time, String university});

/// The export's own copy, and a university name in the other script, so
/// the isolation matters.
const _short = <String, _Sample>{
  'en': (
    title: 'We couldn’t reach you',
    body: 'Please check your phone number',
    time: '1h',
    university: 'جامعة APU',
  ),
  'ar': (
    title: 'لم نتمكن من الوصول إليك',
    body: 'يرجى التحقق من رقم هاتفك',
    time: '1 س',
    university: 'Management & Science University',
  ),
};

/// Far longer than any screen.
const _long = <String, _Sample>{
  'en': (
    title:
        'We couldn’t reach you about your application to the international '
        'foundation programme',
    body:
        'Please check your phone number and your email address so your '
        'counsellor can confirm the entry requirements and the scholarship '
        'deadline with you before the intake closes',
    time: '12 min',
    university: 'جامعة العلوم والتكنولوجيا الماليزية الدولية للإدارة',
  ),
  'ar': (
    title: 'لم نتمكن من الوصول إليك بخصوص طلبك إلى البرنامج التأسيسي الدولي',
    body:
        'يرجى التحقق من رقم هاتفك وبريدك الإلكتروني حتى يتمكن مستشارك من '
        'تأكيد شروط القبول وموعد المنحة معك قبل إغلاق التسجيل',
    time: 'منذ 12 دقيقة',
    university: 'Management & Science University International Campus',
  ),
};

/// Tolerance for positions measured through text layout.
const _px = 0.01;

_Sample _sample(BuildContext context, Map<String, _Sample> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

Key _keyOf(_Variant v) => ValueKey(v);

Widget _row(
  BuildContext context,
  _Variant v, {
  Map<String, _Sample> samples = _short,
  VoidCallback? onTap,
  bool enabled = true,
}) {
  final s = _sample(context, samples);
  return AppNotificationRow(
    key: _keyOf(v),
    title: s.title,
    body: s.body,
    time: s.time,
    icon: AppIcons.phoneMissed,
    tone: v.tone,
    unread: v.unread,
    university: v.named ? s.university : null,
    onTap: enabled ? onTap ?? () {} : null,
  );
}

Widget _all(
  BuildContext context, {
  Map<String, _Sample> samples = _short,
  bool enabled = true,
  Iterable<_Variant>? variants,
}) => SingleChildScrollView(
  child: Column(
    children: [
      for (final v in variants ?? _variants)
        _row(context, v, samples: samples, enabled: enabled),
    ],
  ),
);

Finder _in(_Variant v, Finder matching) =>
    find.descendant(of: find.byKey(_keyOf(v)), matching: matching);

Finder _background(_Variant v) => _in(v, find.byType(ColoredBox));
Finder _bubble(_Variant v) => _in(v, find.byType(IconBubble));
Finder _texts(_Variant v) => _in(v, find.byType(Text));

/// The unread dot: the only circle that is not inside the bubble.
Finder _dot(_Variant v) => _in(
  v,
  find.byWidgetPredicate(
    (w) =>
        w is DecoratedBox &&
        w.decoration is BoxDecoration &&
        (w.decoration as BoxDecoration).shape == BoxShape.circle &&
        (w.decoration as BoxDecoration).color != null &&
        (w.decoration as BoxDecoration).color == AppColors.raspberry,
  ),
);

ShapeDecoration _overlay(WidgetTester tester, _Variant v) {
  final box = tester.widget<DecoratedBox>(
    _in(
      v,
      find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.position == DecorationPosition.foreground,
      ),
    ),
  );
  return box.decoration as ShapeDecoration;
}

String _bodyText(_Sample s, {required bool named}) =>
    named ? '${s.body} · ${isolate(s.university)}' : s.body;

/// What a screen reader announces for [v]: title, time and body, then the
/// localized "Unread" on an unread row only.
String _announcement(AppLocalizations l10n, _Sample s, _Variant v) => [
  s.title,
  s.time,
  _bodyText(s, named: v.named),
  if (v.unread) l10n.notificationUnreadLabel,
].join('\n');

void main() {
  bool isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

  testWidgets('every variant draws its background, bubble, text styles and '
      'dot, in en and ar', (tester) async {
    // One row per pump, so no row is scrolled off a small screen.
    for (final v in _variants) {
      await forEachLayout(
        tester,
        (context) => _row(context, v),
        gutter: false,
        background: AppColors.white,
        (layout) {
          final reason = '$v';
          expectNoOverflow(tester, reason: reason);
          final context = tester.element(_background(v));
          final colors = context.appColors;
          final text = context.appText;
          final s = _sample(context, _short);

          expect(
            tester.widget<ColoredBox>(_background(v)).color,
            v.unread ? AppColors.blush : AppColors.white,
            reason: reason,
          );

          final bubble = tester.widget<IconBubble>(_bubble(v));
          expect(bubble.icon, AppIcons.phoneMissed, reason: reason);
          expect(bubble.size, AppSizes.iconBubble, reason: reason);
          expect(bubble.iconSize, AppIconSizes.bubble, reason: reason);
          expect(bubble.iconColor, AppColors.navy, reason: reason);
          // Circles: no radius.
          expect(bubble.borderRadius, isNull, reason: reason);
          switch (v.tone) {
            case AppNotificationTone.apricot:
              expect(bubble.background, AppColors.plumage2, reason: reason);
              expect(bubble.background, colors.warning, reason: reason);
              expect(bubble.borderColor, isNull, reason: reason);
            case AppNotificationTone.plain:
              expect(
                bubble.background,
                v.unread ? AppColors.white : AppColors.ghost,
                reason: reason,
              );
              expect(
                bubble.borderColor,
                v.unread ? AppColors.blushLine : null,
                reason: reason,
              );
              expect(bubble.borderWidth, isNull, reason: reason);
          }

          final texts = tester.widgetList<Text>(_texts(v)).toList();
          expect(texts, hasLength(3), reason: reason);
          final [title, time, body] = texts;
          expect(title.data, s.title, reason: reason);
          expect(
            title.style,
            text.rowTitle.copyWith(color: colors.textPrimary),
            reason: reason,
          );
          expect(time.data, s.time, reason: reason);
          expect(
            time.style,
            text.caption.copyWith(
              color: v.unread
                  ? colors.textSecondaryOnTint
                  : colors.textSecondary,
            ),
            reason: reason,
          );
          expect(body.data, _bodyText(s, named: v.named), reason: reason);
          expect(
            body.style,
            text.bodyNotification.copyWith(color: AppColors.navy),
            reason: reason,
          );

          expect(_dot(v), v.unread ? findsOneWidget : findsNothing);
          if (v.unread) {
            expect(
              tester.getSize(_dot(v)),
              Size.square(AppSizes.unreadDot),
              reason: reason,
            );
            expect(colors.primary, AppColors.raspberry);
          }
        },
      );
    }
  });

  testWidgets('padding 20 × 14, gap 12, the time at the end, and the dot 8 '
      'below the top, mirrored in ar', (tester) async {
    // One row per pump, so no row is scrolled off a small screen.
    for (final v in _variants) {
      await forEachLayout(
        tester,
        (context) => _row(context, v),
        gutter: false,
        (layout) {
          final reason = '$v';
          final rtl = isRtl(layout);
          final row = tester.getRect(find.byKey(_keyOf(v)));
          final bubble = tester.getRect(_bubble(v));
          final texts = _texts(v);
          final title = tester.getRect(texts.at(0));
          final time = tester.getRect(texts.at(1));
          final body = tester.getRect(texts.at(2));

          // Full bleed: the row spans the screen.
          expect(row.width, moreOrLessEquals(layout.size.width));

          double startGap(Rect outer, Rect inner) =>
              rtl ? outer.right - inner.right : inner.left - outer.left;
          double endGap(Rect outer, Rect inner) =>
              rtl ? inner.left - outer.left : outer.right - inner.right;
          // From the near edge of [a] to the far edge of [b], in reading
          // order: positive when [b] comes after [a].
          double between(Rect a, Rect b) =>
              rtl ? a.left - b.right : b.left - a.right;

          expect(
            startGap(row, bubble),
            moreOrLessEquals(AppSpacing.screenMargin),
            reason: reason,
          );
          expect(
            bubble.top - row.top,
            moreOrLessEquals(AppSpacing.s14),
            reason: reason,
          );
          expect(
            between(bubble, title),
            moreOrLessEquals(AppSpacing.s12),
            reason: reason,
          );
          expect(title.top, moreOrLessEquals(bubble.top), reason: reason);
          expect(body.top, moreOrLessEquals(title.bottom), reason: reason);
          expect(
            row.bottom - body.bottom,
            moreOrLessEquals(AppSpacing.s14, epsilon: _px),
            reason: reason,
          );
          // The time sits at the end of the title line, s8 after the title.
          expect(time.top, moreOrLessEquals(title.top), reason: reason);
          expect(
            between(title, time),
            moreOrLessEquals(AppSpacing.s8),
            reason: reason,
          );
          // The body starts where the title does.
          expect(
            startGap(row, body),
            moreOrLessEquals(startGap(row, title)),
            reason: reason,
          );

          if (v.unread) {
            final dot = tester.getRect(_dot(v));
            expect(
              endGap(row, dot),
              moreOrLessEquals(AppSpacing.screenMargin),
              reason: reason,
            );
            expect(
              dot.top - row.top,
              moreOrLessEquals(AppSpacing.s14 + AppSpacing.s8),
              reason: reason,
            );
            expect(
              between(time, dot),
              moreOrLessEquals(AppSpacing.s12),
              reason: reason,
            );
          } else {
            // No dot and no gap kept for it.
            expect(
              endGap(row, time),
              moreOrLessEquals(AppSpacing.screenMargin),
              reason: reason,
            );
          }
        },
      );
    }
  });

  testWidgets('a name in the other script is isolated, so it cannot flip the '
      'body', (tester) async {
    await forEachLayout(
      tester,
      (context) => _row(
        context,
        (tone: AppNotificationTone.plain, unread: true, named: true),
      ),
      (layout) {
        final body = tester
            .widgetList<Text>(
              _texts(
                (tone: AppNotificationTone.plain, unread: true, named: true),
              ),
            )
            .last
            .data!;
        final s = _sample(tester.element(find.byType(Text).first), _short);
        // FSI (U+2068) … PDI (U+2069), as `isolate()` writes them.
        expect(body, endsWith(isolate(s.university)));
        expect(body.codeUnitAt(body.length - s.university.length - 2), 0x2068);
        expect(body.codeUnitAt(body.length - 1), 0x2069);
      },
    );
  });

  testWidgets('an empty university counts as none: no stray separator', (
    tester,
  ) async {
    await pumpComponent(
      tester,
      (context) => const AppNotificationRow(
        title: 'Title',
        body: 'Body',
        time: '1h',
        icon: AppIcons.bell,
        tone: AppNotificationTone.plain,
        unread: false,
        university: '',
      ),
    );
    expect(find.text('Body'), findsOneWidget);
  });

  testWidgets('long titles, bodies and names wrap without overflow in every '
      'variant and layout', (tester) async {
    // One row per pump, so no row is scrolled off a small screen.
    for (final v in _variants) {
      await forEachLayout(
        tester,
        (context) => _row(context, v, samples: _long),
        gutter: false,
        (layout) {
          expectNoOverflow(tester, reason: '$v');
          final [title, time, body] = tester
              .widgetList<Text>(_texts(v))
              .toList();
          for (final t in [title, time, body]) {
            expect(t.maxLines, isNull, reason: '$v');
            expect(t.overflow, isNull, reason: '$v');
          }
          expect(
            tester.getSize(find.byKey(_keyOf(v))).width,
            moreOrLessEquals(layout.size.width),
          );
        },
      );
    }
  });

  testWidgets('takes taps across the whole row and calls onTap', (
    tester,
  ) async {
    var taps = 0;
    const v = (tone: AppNotificationTone.apricot, unread: true, named: false);
    await forEachLayout(
      tester,
      (context) => _row(context, v, onTap: () => taps++),
      gutter: false,
      (layout) async {
        expectMinTapTarget(tester, find.byType(InteractiveSurface));
        // Even on the padding beside the bubble.
        final row = tester.getRect(find.byKey(_keyOf(v)));
        await tester.tapAt(row.topLeft + const Offset(2, 2));
      },
    );
    expect(taps, ComponentLayout.all.length);
  });

  testWidgets('reads as one item: title, time and body with the isolated '
      'name, then "Unread" on unread rows only; not a button', (tester) async {
    final semantics = tester.ensureSemantics();
    // One row per pump, so no row is scrolled off a small screen.
    for (final v in _variants) {
      await forEachLayout(
        tester,
        (context) => _row(context, v),
        gutter: false,
        (layout) {
          final en = AppLocalizationsEn();
          final ar = AppLocalizationsAr();
          expectLocalizedLabel(
            tester,
            find.byKey(_keyOf(v)),
            en: _announcement(en, _short['en']!, v),
            ar: _announcement(ar, _short['ar']!, v),
          );
          final label = tester
              .getSemantics(_in(v, find.byType(InteractiveSurface)))
              .label;
          final unreadLabel = isRtl(layout)
              ? ar.notificationUnreadLabel
              : en.notificationUnreadLabel;
          if (v.unread) {
            expect(label, endsWith('\n$unreadLabel'), reason: '$v');
          } else {
            expect(label, isNot(contains(unreadLabel)), reason: '$v');
          }
          expect(
            tester.getSemantics(_in(v, find.byType(InteractiveSurface))),
            containsSemantics(
              isButton: false,
              hasEnabledState: true,
              isEnabled: true,
              hasTapAction: true,
            ),
            reason: '$v',
          );
        },
      );
    }
    semantics.dispose();
  });

  testWidgets('pressed: a navy overlay over the square row', (tester) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.pressed},
        child: _all(context),
      ),
      gutter: false,
      (layout) {
        for (final v in _variants) {
          final overlay = _overlay(tester, v);
          expect(
            overlay.color,
            AppStateTokens.pressedOverlayOnLight,
            reason: '$v',
          );
          expect(overlay.shape, const RoundedRectangleBorder());
        }
      },
    );
  });

  testWidgets('at rest there is no overlay', (tester) async {
    await pumpComponent(tester, _all, gutter: false);
    for (final v in _variants) {
      expect(_overlay(tester, v).color, isNull, reason: '$v');
    }
  });

  testWidgets('focused: a navy ring inset inside the row, so it stays on '
      'screen and off the next row', (tester) async {
    for (final v in _variants) {
      await forEachLayout(
        tester,
        (context) => ForcedInteractionState(
          states: const {WidgetState.focused},
          child: _row(context, v),
        ),
        gutter: false,
        (layout) {
          final ring = _in(v, find.byType(PositionedDirectional));
          expect(ring, findsOneWidget, reason: '$v');
          final row = tester.getRect(_background(v));
          final expected = row.deflate(AppStateTokens.focusRingGap);
          final actual = tester.getRect(ring);
          expect(actual.topLeft, offsetMoreOrLessEquals(expected.topLeft));
          expect(
            actual.bottomRight,
            offsetMoreOrLessEquals(expected.bottomRight),
          );
          // Full width: the row spans the screen, the ring stays on it.
          expect(row.width, moreOrLessEquals(layout.size.width));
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
                  .shape;
          final side = (shape as RoundedRectangleBorder).side;
          expect(side.width, AppStateTokens.focusRingWidth);
          expect(side.color, AppColors.navy);
          // Stroked inward from the inset edge, so none of it leaves the
          // row.
          expect(side.strokeAlign, BorderSide.strokeAlignInside);
          expect(shape.borderRadius, BorderRadius.zero);
        },
      );
    }
  });

  testWidgets('without onTap it is plain content: not dimmed, not '
      'announced disabled, no tap action, still one item', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final v in _variants) {
      await forEachLayout(
        tester,
        (context) => ForcedInteractionState(
          // Forced states must not show on content that can't be pressed.
          states: const {WidgetState.pressed, WidgetState.focused},
          child: _row(context, v, enabled: false),
        ),
        gutter: false,
        (layout) {
          expectNoOverflow(tester, reason: '$v');
          expect(_in(v, find.byType(InteractiveSurface)), findsNothing);
          expect(
            find.ancestor(
              of: _background(v),
              matching: find.byWidgetPredicate(
                (w) => w is Opacity && w.opacity < 1,
              ),
            ),
            findsNothing,
            reason: '$v',
          );
          expect(_in(v, find.byType(PositionedDirectional)), findsNothing);
          expect(_in(v, find.byType(GestureDetector)), findsNothing);
          // The designed background is kept: Blush unread, White read.
          expect(
            tester.widget<ColoredBox>(_background(v)).color,
            v.unread ? AppColors.blush : AppColors.white,
            reason: '$v',
          );
          expectLocalizedLabel(
            tester,
            find.byKey(_keyOf(v)),
            en: _announcement(AppLocalizationsEn(), _short['en']!, v),
            ar: _announcement(AppLocalizationsAr(), _short['ar']!, v),
          );
          expect(
            tester.getSemantics(_in(v, find.byType(Semantics)).first),
            containsSemantics(
              isButton: false,
              hasEnabledState: false,
              isEnabled: false,
              hasTapAction: false,
              isFocusable: false,
            ),
            reason: '$v',
          );
        },
      );
    }
    semantics.dispose();
  });

  group('highlighted (spec 008, N.3)', () {
    const v = (tone: AppNotificationTone.plain, unread: true, named: false);

    Widget row(
      BuildContext context, {
      required bool highlighted,
      bool unread = true,
      bool tappable = true,
    }) {
      final s = _sample(context, _short);
      return AppNotificationRow(
        key: _keyOf(v),
        title: s.title,
        body: s.body,
        time: s.time,
        icon: AppIcons.bell,
        tone: AppNotificationTone.plain,
        unread: unread,
        highlighted: highlighted,
        onTap: tappable ? () {} : null,
      );
    }

    /// The ring: the one foreground box with a plain border.
    Finder ring() => _in(
      v,
      find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            w.position == DecorationPosition.foreground &&
            w.decoration is BoxDecoration,
      ),
    );

    testWidgets('draws a 2 pt Raspberry ring inside the row, and not by '
        'default', (tester) async {
      for (final unread in [true, false]) {
        await forEachLayout(
          tester,
          (context) => row(context, highlighted: true, unread: unread),
          gutter: false,
          (layout) {
            expectNoOverflow(tester);
            final box = tester.widget<DecoratedBox>(ring());
            final border = (box.decoration as BoxDecoration).border! as Border;
            for (final side in [
              border.top,
              border.bottom,
              border.left,
              border.right,
            ]) {
              expect(side.color, AppColors.raspberry);
              expect(side.width, AppStrokes.highlightRing);
            }
            // A foreground border takes no room: the ring is inside the
            // row's own bounds, which still span the screen.
            expect(
              tester.getRect(ring()),
              tester.getRect(find.byKey(_keyOf(v))),
            );
            expect(
              tester.getSize(find.byKey(_keyOf(v))).width,
              moreOrLessEquals(layout.size.width),
            );
          },
        );
      }
      await pumpComponent(
        tester,
        (c) => row(c, highlighted: false),
        gutter: false,
      );
      expect(ring(), findsNothing);
    });

    testWidgets('the ring does not change the row height, and the fill '
        'stays', (tester) async {
      await pumpComponent(
        tester,
        (c) => row(c, highlighted: false),
        gutter: false,
      );
      final plain = tester.getSize(find.byKey(_keyOf(v)));
      await pumpComponent(
        tester,
        (c) => row(c, highlighted: true),
        gutter: false,
      );
      expect(tester.getSize(find.byKey(_keyOf(v))), plain);
      expect(tester.widget<ColoredBox>(_background(v)).color, AppColors.blush);
    });

    testWidgets('still takes taps, and works without onTap', (tester) async {
      var taps = 0;
      await pumpComponent(
        tester,
        (c) => AppNotificationRow(
          key: _keyOf(v),
          title: 'T',
          body: 'B',
          time: '1h',
          icon: AppIcons.bell,
          tone: AppNotificationTone.plain,
          unread: true,
          highlighted: true,
          onTap: () => taps++,
        ),
        gutter: false,
      );
      await tester.tap(find.byKey(_keyOf(v)));
      expect(taps, 1);
      await pumpComponent(
        tester,
        (c) => row(c, highlighted: true, tappable: false),
        gutter: false,
      );
      expect(ring(), findsOneWidget);
      expect(_in(v, find.byType(InteractiveSurface)), findsNothing);
    });

    testWidgets('screen readers hear the same as an unhighlighted row', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await forEachLayout(
        tester,
        (context) => row(context, highlighted: true),
        gutter: false,
        (layout) {
          expectLocalizedLabel(
            tester,
            find.byKey(_keyOf(v)),
            en: _announcement(AppLocalizationsEn(), _short['en']!, v),
            ar: _announcement(AppLocalizationsAr(), _short['ar']!, v),
          );
        },
      );
      semantics.dispose();
    });
  });
}
