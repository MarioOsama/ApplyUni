import 'dart:convert';

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_state_tokens.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_university_card.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// A provider whose load always fails, standing in for a broken URL.
class _FailingImage extends ImageProvider<_FailingImage> {
  @override
  Future<_FailingImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_FailingImage key, ImageDecoderCallback _) =>
      OneFrameImageStreamCompleter(
        Future<ImageInfo>.error(StateError('image failed to load')),
      );
}

enum _Variant { full, compact }

typedef _Sample = ({
  String name,
  String country,
  String fee,
  List<AppUniversityStat> stats,
});

/// The export's own values. The English sample keeps the export's Arabic
/// default name, so a mixed-script name sits in an English card.
const _short = <String, _Sample>{
  'en': (
    name: 'جامعة APU',
    country: 'Malaysia',
    fee: '7000',
    stats: [
      (label: 'Fees from', value: '7000'),
      (label: 'Students', value: '423'),
      (label: 'Programmes', value: '30'),
    ],
  ),
  'ar': (
    name: 'Asia Pacific University',
    country: 'ماليزيا',
    // Latin letters and a comma, which an Arabic sentence would reorder
    // without the LTR isolate.
    fee: 'USD 7,000',
    stats: [
      (label: 'الرسوم من', value: '7000'),
      (label: 'الطلاب', value: '423'),
      (label: 'البرامج', value: '30'),
    ],
  ),
};

/// Far longer than any card.
const _long = <String, _Sample>{
  'en': (
    name:
        'Asia Pacific University of Technology and Innovation, Kuala Lumpur '
        'International Campus',
    country: 'Malaysia, Federal Territory of Kuala Lumpur',
    fee: '7,000 – 9,500 USD before scholarships and the registration deposit',
    stats: [
      (label: 'Tuition fees from', value: '7,000 – 9,500 USD'),
      (label: 'International students', value: '12,423'),
      (label: 'Undergraduate programmes', value: '130'),
    ],
  ),
  'ar': (
    name: 'جامعة آسيا والمحيط الهادئ للتكنولوجيا والابتكار، الحرم الدولي',
    country: 'ماليزيا، الإقليم الاتحادي كوالالمبور',
    fee: '7,000 – 9,500 USD before scholarships and the registration deposit',
    stats: [
      (label: 'الرسوم الدراسية من', value: '7,000 – 9,500 USD'),
      (label: 'الطلاب الدوليون', value: '12,423'),
      (label: 'برامج البكالوريوس', value: '130'),
    ],
  ),
};

/// Tolerance for positions measured through text layout.
const _px = 0.01;

_Sample _sample(BuildContext context, Map<String, _Sample> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

/// The compact card's line under the name, as the card should print it.
String _feeLine(AppLocalizations l10n, _Sample s) =>
    l10n.universityFeeLine(ltr(s.fee));

Key _keyOf(_Variant v) => ValueKey(v);

Widget _card(
  BuildContext context,
  _Variant v, {
  Map<String, _Sample> samples = _short,
  ImageProvider? photo,
  ImageProvider? logo,
  VoidCallback? onTap,
  bool enabled = true,
}) {
  final s = _sample(context, samples);
  final callback = enabled ? onTap ?? () {} : null;
  return switch (v) {
    _Variant.full => AppUniversityCard.full(
      key: _keyOf(v),
      name: s.name,
      country: s.country,
      stats: s.stats,
      photo: photo,
      logo: logo,
      onTap: callback,
    ),
    _Variant.compact => AppUniversityCard.compact(
      key: _keyOf(v),
      name: s.name,
      fee: s.fee,
      photo: photo,
      logo: logo,
      onTap: callback,
    ),
  };
}

Finder _in(_Variant v, Finder matching) =>
    find.descendant(of: find.byKey(_keyOf(v)), matching: matching);

/// The card's own box: the only Container with a foreground decoration.
Finder _frame(_Variant v) => _in(
  v,
  find.byWidgetPredicate(
    (w) => w is Container && w.foregroundDecoration != null,
  ),
);

Finder _photo(_Variant v) => _in(v, find.byType(AppImage)).first;
Finder _logo(_Variant v) => _in(v, find.byType(AppImage)).last;
Finder _text(_Variant v, String data) => _in(v, find.text(data));

/// The stat cells: Ghost containers inside the full card.
Finder _cells() => _in(
  _Variant.full,
  find.byWidgetPredicate(
    (w) =>
        w is Container &&
        w.decoration is BoxDecoration &&
        (w.decoration! as BoxDecoration).color == AppColors.ghost,
  ),
);

ShapeDecoration _overlay(WidgetTester tester, _Variant v) {
  final box = tester.widget<DecoratedBox>(
    _in(
      v,
      find.byWidgetPredicate(
        (w) => w is DecoratedBox && w.position == DecorationPosition.foreground,
      ),
    ).first,
  );
  return box.decoration as ShapeDecoration;
}

BorderRadius _radiusOf(_Variant v) =>
    v == _Variant.full ? AppRadii.cardLargeBorder : AppRadii.cardBorder;

void main() {
  bool isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

  // A valid 1 x 1 PNG.
  final pngBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAC0lEQVR4nGP4DwQACfsD/fteaysA'
    'AAAASUVORK5CYII=',
  );

  setUp(() {
    // A decode cached by an earlier test would skip the loading state.
    imageCache
      ..clear()
      ..clearLiveImages();
  });

  for (final v in _Variant.values) {
    testWidgets('$v: white card, line hairline in front, radius, photo and '
        'logo tokens, in en and ar', (tester) async {
      await forEachLayout(tester, (context) => _card(context, v), (layout) {
        expectNoOverflow(tester);
        final frame = tester.widget<Container>(_frame(v));
        final radius = _radiusOf(v);
        expect(
          frame.decoration,
          BoxDecoration(color: AppColors.white, borderRadius: radius),
        );
        expect(
          frame.foregroundDecoration,
          BoxDecoration(
            border: Border.all(
              color: AppColors.line,
              width: AppStrokes.hairline,
            ),
            borderRadius: radius,
          ),
        );
        // The photo is clipped to the card's corners.
        expect(frame.clipBehavior, isNot(Clip.none));

        final card = tester.getRect(_frame(v));
        final photo = tester.getRect(_photo(v));
        final full = v == _Variant.full;
        expect(
          photo.height,
          moreOrLessEquals(full ? AppSizes.photoFull : AppSizes.photoCompact),
        );
        expect(photo.width, moreOrLessEquals(card.width));
        expect(photo.top, card.top);
        expect(
          tester.widget<AppImage>(_photo(v)).semanticLabel,
          isNull,
          reason: 'decorative (FR-044)',
        );

        final logoSize = full ? AppSizes.logoFull : AppSizes.logoCompact;
        final logoRadius = BorderRadius.all(
          full ? AppRadii.logo : AppRadii.tag,
        );
        final logo = tester.widget<AppImage>(_logo(v));
        expect(logo.width, logoSize);
        expect(logo.height, logoSize);
        expect(logo.borderRadius, logoRadius);
        expect(logo.semanticLabel, isNull);
        // Logos are fitted whole; photos fill their box (Maro, 2026-10-25).
        expect(logo.fit, BoxFit.contain);
        expect(tester.widget<AppImage>(_photo(v)).fit, BoxFit.cover);
        final logoTile = find.ancestor(
          of: _logo(v),
          matching: find.byWidgetPredicate(
            (w) =>
                w is DecoratedBox &&
                w.position == DecorationPosition.foreground,
          ),
        );
        expect(
          tester.widget<DecoratedBox>(logoTile.first).decoration,
          BoxDecoration(
            border: Border.all(
              color: AppColors.line,
              width: AppStrokes.hairline,
            ),
            borderRadius: logoRadius,
          ),
        );
        expect(
          tester
              .widgetList<DecoratedBox>(
                find.ancestor(
                  of: _logo(v),
                  matching: find.byType(DecoratedBox),
                ),
              )
              .map((b) => b.decoration),
          contains(
            BoxDecoration(color: AppColors.white, borderRadius: logoRadius),
          ),
        );

        if (full) {
          expect(
            card.width,
            moreOrLessEquals(layout.size.width - 2 * AppSpacing.screenMargin),
          );
        } else {
          expect(card.width, moreOrLessEquals(AppSizes.cardCompactWidth));
        }
      });
    });
  }

  testWidgets('full: name, country, chevron and three stat cells in their '
      'styles, with the export padding and gaps, mirrored in ar', (
    tester,
  ) async {
    const v = _Variant.full;
    await forEachLayout(tester, (context) => _card(context, v), (layout) {
      expectNoOverflow(tester);
      final rtl = isRtl(layout);
      final context = tester.element(_frame(v));
      final text = context.appText;
      final colors = context.appColors;
      final s = _sample(context, _short);

      final name = _text(v, isolate(s.name));
      final country = _text(v, s.country);
      expect(
        tester.widget<Text>(name).style,
        text.cardName.copyWith(color: colors.textPrimary),
      );
      expect(
        tester.widget<Text>(country).style,
        text.caption.copyWith(color: colors.textSecondary),
      );

      final chevron = _in(v, find.byIcon(AppIcons.chevronRight));
      final icon = tester.widget<Icon>(chevron);
      expect(icon.size, AppIconSizes.row);
      expect(icon.color, colors.textSecondary);
      expect(AppIcons.chevronRight.matchTextDirection, isTrue);
      // Icon mirrors a matchTextDirection glyph with a Transform in RTL.
      expect(
        find.descendant(of: chevron, matching: find.byType(Transform)),
        rtl ? findsOneWidget : findsNothing,
      );

      double startGap(Rect outer, Rect inner) =>
          rtl ? outer.right - inner.right : inner.left - outer.left;
      double endGap(Rect outer, Rect inner) =>
          rtl ? inner.left - outer.left : outer.right - inner.right;
      double between(Rect a, Rect b) =>
          rtl ? a.left - b.right : b.left - a.right;

      final card = tester.getRect(_frame(v));
      final photo = tester.getRect(_photo(v));
      final logo = tester.getRect(_logo(v));
      final nameRect = tester.getRect(name);
      final chevronRect = tester.getRect(chevron);

      // Padding 12 / 16 / 14 (top, sides, bottom).
      expect(startGap(card, logo), moreOrLessEquals(AppSpacing.s16));
      expect(endGap(card, chevronRect), moreOrLessEquals(AppSpacing.s16));
      // The header row is centred, so its top is the taller of logo and
      // text; the logo is never taller than the two text lines here.
      final headerTop = [
        logo.top,
        nameRect.top,
      ].reduce((a, b) => a < b ? a : b);
      expect(headerTop - photo.bottom, moreOrLessEquals(AppSpacing.s12));
      // Gaps of 12 between logo, text and chevron.
      expect(between(logo, nameRect), moreOrLessEquals(AppSpacing.s12));
      final textColumn = tester.getRect(
        find.ancestor(of: name, matching: find.byType(Expanded)).first,
      );
      expect(
        between(textColumn, chevronRect),
        moreOrLessEquals(AppSpacing.s12),
      );

      // Three equal cells, 8 apart, 12 below the header, 14 above the
      // card's bottom edge.
      final cells = [
        for (var i = 0; i < 3; i++) tester.getRect(_cells().at(i)),
      ];
      expect(cells, hasLength(3));
      final header = textColumn.bottom > logo.bottom
          ? textColumn.bottom
          : logo.bottom;
      expect(cells.first.top - header, moreOrLessEquals(AppSpacing.s12));
      expect(
        card.bottom - cells.first.bottom,
        moreOrLessEquals(AppSpacing.s14, epsilon: _px),
      );
      expect(startGap(card, cells.first), moreOrLessEquals(AppSpacing.s16));
      expect(endGap(card, cells.last), moreOrLessEquals(AppSpacing.s16));
      for (var i = 1; i < 3; i++) {
        expect(
          between(cells[i - 1], cells[i]),
          moreOrLessEquals(AppSpacing.s8),
        );
        expect(cells[i].width, moreOrLessEquals(cells[0].width));
        expect(cells[i].height, moreOrLessEquals(cells[0].height));
      }

      for (final (i, stat) in s.stats.indexed) {
        final cell = tester.widget<Container>(_cells().at(i));
        expect(
          cell.decoration,
          BoxDecoration(
            color: AppColors.ghost,
            borderRadius: AppRadii.bubbleBorder,
          ),
        );
        expect(
          cell.padding,
          EdgeInsetsDirectional.symmetric(
            horizontal: AppSpacing.s10,
            vertical: AppSpacing.s8,
          ),
        );
        final label = find.descendant(
          of: _cells().at(i),
          matching: find.text(stat.label),
        );
        final value = find.descendant(
          of: _cells().at(i),
          matching: find.text(ltr(stat.value)),
        );
        // Slate Dark, not the export's Slate: the cell is Ghost (R6).
        expect(
          tester.widget<Text>(label).style,
          text.meta.copyWith(color: colors.textSecondaryOnTint),
        );
        expect(
          tester.widget<Text>(value).style,
          text.statValueSmall.copyWith(color: colors.textPrimary),
        );
        // Cells are read in reading order: the first at the start.
        expect(
          startGap(cells[i], tester.getRect(label)),
          moreOrLessEquals(AppSpacing.s10),
        );
      }
    });
  });

  testWidgets('compact: 250 wide, name and fee line in their styles, padding '
      '10 × 12 and gap 10, mirrored in ar', (tester) async {
    const v = _Variant.compact;
    await forEachLayout(tester, (context) => _card(context, v), (layout) {
      expectNoOverflow(tester);
      final rtl = isRtl(layout);
      final context = tester.element(_frame(v));
      final text = context.appText;
      final colors = context.appColors;
      final s = _sample(context, _short);

      final name = _text(v, isolate(s.name));
      final fee = _text(v, _feeLine(AppLocalizations.of(context), s));
      expect(
        tester.widget<Text>(name).style,
        text.rowTitle.copyWith(color: colors.textPrimary),
      );
      expect(
        tester.widget<Text>(fee).style,
        text.caption.copyWith(color: colors.textSecondary),
      );
      expect(_in(v, find.byType(Icon)), findsNothing);

      final card = tester.getRect(_frame(v));
      final photo = tester.getRect(_photo(v));
      final logo = tester.getRect(_logo(v));
      final nameRect = tester.getRect(name);
      final feeRect = tester.getRect(fee);
      final logoGap = rtl ? card.right - logo.right : logo.left - card.left;
      expect(logoGap, moreOrLessEquals(AppSpacing.s12));
      final textGap = rtl
          ? logo.left - nameRect.right
          : nameRect.left - logo.right;
      expect(textGap, moreOrLessEquals(AppSpacing.s10));
      // The body is 10 tall above and below its taller part.
      final top = logo.top < nameRect.top ? logo.top : nameRect.top;
      final bottom = logo.bottom > feeRect.bottom
          ? logo.bottom
          : feeRect.bottom;
      expect(top - photo.bottom, moreOrLessEquals(AppSpacing.s10));
      expect(
        card.bottom - bottom,
        moreOrLessEquals(AppSpacing.s10, epsilon: _px),
      );
    });
  });

  testWidgets('names are isolated, so a mixed-script name keeps its order', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final v in _Variant.values) _card(context, v),
        ],
      ),
      (layout) {
        final s = _sample(tester.element(find.byType(Column).first), _short);
        for (final v in _Variant.values) {
          // FSI (U+2068) … PDI (U+2069), as `isolate()` writes them.
          final data = tester.widget<Text>(_text(v, isolate(s.name))).data!;
          expect(data.codeUnitAt(0), 0x2068, reason: '$v');
          expect(data.codeUnitAt(data.length - 1), 0x2069, reason: '$v');
          expect(_text(v, s.name), findsNothing, reason: '$v');
        }
      },
      layouts: [ComponentLayout.all.first, ComponentLayout.all[3]],
    );
  });

  for (final v in _Variant.values) {
    testWidgets('$v: a missing, failed or loaded photo and logo keep the '
        'card the same size', (tester) async {
      Future<Size> sizeWith(ImageProvider? image, {bool load = false}) async {
        imageCache
          ..clear()
          ..clearLiveImages();
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpComponent(
          tester,
          (context) => _card(context, v, photo: image, logo: image),
        );
        if (load && image != null) {
          await tester.runAsync(
            () => precacheImage(image, tester.element(find.byKey(_keyOf(v)))),
          );
          await tester.pump();
          // Both images really decoded: this is not a placeholder run.
          expect(find.byType(RawImage), findsNWidgets(2));
        } else {
          await tester.pump();
          expect(find.byType(RawImage), findsNothing);
        }
        expectNoOverflow(tester);
        final full = v == _Variant.full;
        expect(
          tester.getSize(_photo(v)).height,
          full ? AppSizes.photoFull : AppSizes.photoCompact,
        );
        final logo = full ? AppSizes.logoFull : AppSizes.logoCompact;
        expect(tester.getSize(_logo(v)), Size.square(logo));
        return tester.getSize(find.byKey(_keyOf(v)));
      }

      final missing = await sizeWith(null);
      final failed = await sizeWith(_FailingImage());
      final loaded = await sizeWith(MemoryImage(pngBytes), load: true);
      expect(failed, missing);
      expect(loaded, missing);
    });
  }

  testWidgets('long names, countries, fee lines and stats wrap without '
      'overflow in every layout', (tester) async {
    for (final v in _Variant.values) {
      await forEachLayout(
        tester,
        (context) => SingleChildScrollView(
          child: _card(context, v, samples: _long),
        ),
        (layout) {
          expectNoOverflow(tester, reason: '$v');
          for (final t in tester.widgetList<Text>(_in(v, find.byType(Text)))) {
            expect(t.maxLines, isNull, reason: '$v');
            expect(t.overflow, isNull, reason: '$v');
          }
          final screen = Offset.zero & layout.size;
          final card = tester.getRect(_frame(v));
          expect(screen.left, lessThanOrEqualTo(card.left), reason: '$v');
          expect(screen.right, greaterThanOrEqualTo(card.right), reason: '$v');
        },
      );
    }
  });

  testWidgets('the compact card sits in a horizontal carousel', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _card(context, _Variant.compact, samples: _long),
            SizedBox(width: AppSpacing.s12),
            AppUniversityCard.compact(
              name: _sample(context, _short).name,
              fee: _sample(context, _short).fee,
              onTap: () {},
            ),
          ],
        ),
      ),
      (layout) {
        expectNoOverflow(tester);
        expect(
          tester.getSize(_frame(_Variant.compact)).width,
          moreOrLessEquals(AppSizes.cardCompactWidth),
        );
      },
    );
  });

  testWidgets('takes taps and calls onTap', (tester) async {
    var taps = 0;
    for (final v in _Variant.values) {
      await forEachLayout(
        tester,
        (context) => _card(context, v, onTap: () => taps++),
        (layout) async {
          expectMinTapTarget(tester, _in(v, find.byType(InteractiveSurface)));
          await tester.tap(find.byKey(_keyOf(v)));
        },
      );
    }
    expect(taps, 2 * ComponentLayout.all.length);
  });

  testWidgets('reads as one item: name, country or fee line, and the stats; '
      'not a button', (tester) async {
    final semantics = tester.ensureSemantics();
    String fullLabel(_Sample s) => [
      isolate(s.name),
      s.country,
      for (final stat in s.stats) ...[stat.label, ltr(stat.value)],
    ].join('\n');
    String compactLabel(AppLocalizations l10n, _Sample s) =>
        '${isolate(s.name)}\n${_feeLine(l10n, s)}';

    for (final v in _Variant.values) {
      await forEachLayout(tester, (context) => _card(context, v), (layout) {
        final full = v == _Variant.full;
        expectLocalizedLabel(
          tester,
          find.byKey(_keyOf(v)),
          en: full
              ? fullLabel(_short['en']!)
              : compactLabel(AppLocalizationsEn(), _short['en']!),
          ar: full
              ? fullLabel(_short['ar']!)
              : compactLabel(AppLocalizationsAr(), _short['ar']!),
        );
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
      });
    }
    semantics.dispose();
  });

  testWidgets('pressed: a navy overlay clipped to the card', (tester) async {
    for (final v in _Variant.values) {
      await forEachLayout(
        tester,
        (context) => ForcedInteractionState(
          states: const {WidgetState.pressed},
          child: _card(context, v),
        ),
        (layout) {
          final overlay = _overlay(tester, v);
          expect(overlay.color, AppStateTokens.pressedOverlayOnLight);
          expect(
            overlay.shape,
            RoundedRectangleBorder(borderRadius: _radiusOf(v)),
          );
        },
      );
    }
  });

  testWidgets('at rest there is no overlay', (tester) async {
    for (final v in _Variant.values) {
      await pumpComponent(tester, (context) => _card(context, v));
      expect(_overlay(tester, v).color, isNull, reason: '$v');
    }
  });

  testWidgets('focused: a navy ring outside the card, not clipped', (
    tester,
  ) async {
    for (final v in _Variant.values) {
      await forEachLayout(
        tester,
        (context) => ForcedInteractionState(
          states: const {WidgetState.focused},
          child: _card(context, v),
        ),
        (layout) {
          final ring = _in(v, find.byType(PositionedDirectional));
          expect(ring, findsOneWidget);
          final expected = tester
              .getRect(_frame(v))
              .inflate(AppStateTokens.focusRingGap);
          final actual = tester.getRect(ring);
          expect(actual.topLeft, offsetMoreOrLessEquals(expected.topLeft));
          expect(
            actual.bottomRight,
            offsetMoreOrLessEquals(expected.bottomRight),
          );
          // Nothing between the ring and the surface clips it.
          expect(
            find.ancestor(of: ring, matching: find.byType(ClipRRect)),
            findsNothing,
          );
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
        },
      );
    }
  });

  testWidgets('without onTap it is plain content: not dimmed, not '
      'announced disabled, no tap action, still one item', (tester) async {
    final semantics = tester.ensureSemantics();
    for (final v in _Variant.values) {
      await forEachLayout(
        tester,
        (context) => ForcedInteractionState(
          // Forced states must not show on content that can't be pressed.
          states: const {WidgetState.pressed, WidgetState.focused},
          child: _card(context, v, enabled: false),
        ),
        (layout) {
          expectNoOverflow(tester, reason: '$v');
          expect(_in(v, find.byType(InteractiveSurface)), findsNothing);
          expect(
            find.ancestor(
              of: _frame(v),
              matching: find.byWidgetPredicate(
                (w) => w is Opacity && w.opacity < 1,
              ),
            ),
            findsNothing,
            reason: '$v',
          );
          expect(_in(v, find.byType(PositionedDirectional)), findsNothing);
          expect(_in(v, find.byType(GestureDetector)), findsNothing);
          final full = v == _Variant.full;
          final s = _sample(tester.element(_frame(v)), _short);
          final l10n = AppLocalizations.of(tester.element(_frame(v)));
          // Still the whole card in one announcement.
          expect(
            tester.getSemantics(_in(v, find.byType(Semantics)).first),
            containsSemantics(
              label: full
                  ? [
                      isolate(s.name),
                      s.country,
                      for (final stat in s.stats) ...[
                        stat.label,
                        ltr(stat.value),
                      ],
                    ].join('\n')
                  : '${isolate(s.name)}\n${_feeLine(l10n, s)}',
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

  testWidgets('the compact fee line is localized, with the fee forced LTR', (
    tester,
  ) async {
    const v = _Variant.compact;
    await forEachLayout(
      tester,
      (context) => _card(context, v),
      (layout) {
        final rtl = isRtl(layout);
        final s = _sample(tester.element(_frame(v)), _short);
        // LRI (U+2066) … PDI (U+2069), as `ltr()` writes them.
        final isolated = '\u2066${s.fee}\u2069';
        final expected = rtl
            ? 'ابتداءً من $isolated سنويًا'
            : 'From $isolated / year';
        expect(_text(v, expected), findsOneWidget);
        expect(
          (rtl ? AppLocalizationsAr() : AppLocalizationsEn()).universityFeeLine(
            isolated,
          ),
          expected,
        );
        // The raw fee never appears without its isolate.
        expect(
          _in(
            v,
            find.byWidgetPredicate(
              (w) =>
                  w is Text &&
                  (w.data ?? '').contains(s.fee) &&
                  !(w.data ?? '').contains(isolated),
            ),
          ),
          findsNothing,
        );
      },
      layouts: [ComponentLayout.all.first, ComponentLayout.all[3]],
    );
  });

  testWidgets('full asserts at most three stats', (tester) async {
    await pumpComponent(
      tester,
      (context) => const AppUniversityCard.full(
        name: 'APU',
        country: 'Malaysia',
        stats: [
          (label: 'Fees from', value: '7000'),
          (label: 'Students', value: '423'),
          (label: 'Programmes', value: '30'),
          (label: 'Intakes', value: '3'),
        ],
      ),
    );
    expect(tester.takeException(), isAssertionError);
  });
}
