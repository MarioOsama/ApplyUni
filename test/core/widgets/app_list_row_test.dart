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
import 'package:apply_uni_app/core/widgets/app_list_row.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:apply_uni_app/core/widgets/src/forced_interaction_state.dart';
import 'package:apply_uni_app/core/widgets/src/icon_bubble.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

/// Every leading option the export offers (C:ListRow `leading`).
enum _L { logo, icon, checkOn, checkOff, none }

/// Every trailing option the export offers (C:ListRow `trailing`).
enum _T { chevron, check, price, heart, badge, added, none }

typedef _Sample = ({
  String title,
  String subtitle,
  String name,
  String price,
  String badge,
  String added,
});

/// The export's own copy. The English title is the export's default, an
/// Arabic name in an English list; the Arabic one is the reverse.
const _short = <String, _Sample>{
  'en': (
    title: 'جامعة APU',
    subtitle: 'Malaysia · 5800 / year',
    name: 'جامعة APU',
    price: '5800',
    badge: 'Your pick',
    added: 'Added',
  ),
  'ar': (
    title: 'Asia Pacific University (APU)',
    subtitle: 'ماليزيا · 5800 / سنة',
    name: 'APU University',
    price: '5800',
    badge: 'اختيارك',
    added: 'تمت الإضافة',
  ),
};

/// Longer than any phone in every part, the badge included.
const _long = <String, _Sample>{
  'en': (
    title:
        'Asia Pacific University of Technology and Innovation (APU), Kuala '
        'Lumpur campus, Faculty of Business and Accounting',
    subtitle:
        'Diploma in Accounting and Finance with Islamic Banking · 2 years · '
        'March, July, September and November intakes',
    name: 'جامعة آسيا والمحيط الهادئ للتكنولوجيا والابتكار',
    price: '5800 – 12500 / year',
    badge: 'Your counsellor’s top pick for the next intake this year',
    added: 'Added to your application',
  ),
  'ar': (
    title:
        'جامعة آسيا والمحيط الهادئ للتكنولوجيا والابتكار، حرم كوالالمبور، '
        'كلية إدارة الأعمال والمحاسبة',
    subtitle:
        'دبلوم المحاسبة والمالية مع الصيرفة الإسلامية · سنتان · مواعيد القبول '
        'في مارس ويوليو وسبتمبر ونوفمبر',
    name: 'Asia Pacific University of Technology and Innovation',
    price: '5800 – 12500 / year',
    badge: 'الاختيار الأفضل من مستشارك لموعد القبول القادم هذا العام',
    added: 'تمت الإضافة إلى طلبك',
  ),
};

const _px = 0.01;

final List<(_L, _T)> _pairs = [
  for (final l in _L.values)
    for (final t in _T.values) (l, t),
];

_Sample _sample(BuildContext context, Map<String, _Sample> samples) =>
    samples[Localizations.localeOf(context).languageCode]!;

bool _isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';

Key _key(_L l, _T t, [String suffix = '']) => ValueKey('$l-$t$suffix');

AppRowLeading _leading(_L l) => switch (l) {
  _L.logo => const AppRowLeading.logo(null),
  _L.icon => const AppRowLeading.icon(AppIcons.fileCheck),
  _L.checkOn => const AppRowLeading.checkbox(true),
  _L.checkOff => const AppRowLeading.checkbox(false),
  _L.none => AppRowLeading.none,
};

AppRowTrailing _trailing(_T t, _Sample s) => switch (t) {
  _T.chevron => AppRowTrailing.chevron,
  _T.check => AppRowTrailing.check,
  _T.price => AppRowTrailing.price(s.price),
  _T.heart => AppRowTrailing.heart,
  _T.badge => AppRowTrailing.badge(s.badge),
  _T.added => AppRowTrailing.added(s.added),
  _T.none => AppRowTrailing.none,
};

AppListRow _row(
  _L l,
  _T t,
  _Sample s, {
  Key? key,
  VoidCallback? onTap,
  bool divider = false,
  bool subtitle = true,
}) => AppListRow(
  key: key ?? _key(l, t),
  title: s.title,
  subtitle: subtitle ? s.subtitle : null,
  leading: _leading(l),
  trailing: _trailing(t, s),
  divider: divider,
  onTap: onTap,
);

/// Every pair, in a vertical scroll view: together they are far taller
/// than a phone, and the width, where a row could overflow, stays bounded.
Widget _allPairs(
  BuildContext context,
  Map<String, _Sample> samples, {
  VoidCallback? onTap,
}) {
  final s = _sample(context, samples);
  return SingleChildScrollView(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [for (final (l, t) in _pairs) _row(l, t, s, onTap: onTap)],
    ),
  );
}

Finder _in(Key key, Finder matching) =>
    find.descendant(of: find.byKey(key), matching: matching);

/// The row's visual box: its background, divider and padding.
Finder _content(Key key) => _in(key, find.byType(Container)).first;

Finder _texts(Key key) => _in(key, find.byType(Column));

Finder _leadingOf(Key key, _L l) => switch (l) {
  _L.logo => _in(key, find.byType(AppImage)),
  _L.icon => _in(key, find.byIcon(AppIcons.fileCheck)),
  _L.checkOn => _in(
    key,
    find.byWidgetPredicate(
      (w) => w is IconBubble && w.size == AppSizes.checkbox,
    ),
  ),
  _L.checkOff => _in(
    key,
    find.byWidgetPredicate(
      (w) =>
          w is DecoratedBox &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).border is Border &&
          ((w.decoration as BoxDecoration).border! as Border).top.color ==
              AppColors.control,
    ),
  ),
  _L.none => throw ArgumentError('no leading'),
};

Finder _trailingOf(Key key, _T t, _Sample s) => switch (t) {
  _T.chevron => _in(key, find.byIcon(AppIcons.chevronRight)),
  _T.check => _in(
    key,
    find.byWidgetPredicate(
      (w) => w is IconBubble && w.size == AppSizes.trailingCheck,
    ),
  ),
  _T.price => _in(key, find.text(ltr(s.price))),
  _T.heart => _in(key, find.byIcon(AppIcons.heart)),
  _T.badge =>
    find
        .ancestor(
          of: _in(key, find.text(s.badge)),
          matching: find.byType(Padding),
        )
        .first,
  _T.added => _in(key, find.text(s.added)),
  _T.none => throw ArgumentError('no trailing'),
};

/// The minimum intrinsic width of [finder]'s render box: for text, its
/// longest word.
double _minWidth(WidgetTester tester, Finder finder) => tester
    .renderObject<RenderBox>(finder)
    .getMinIntrinsicWidth(double.infinity);

double _start(Rect outer, Rect inner, bool rtl) =>
    rtl ? outer.right - inner.right : inner.left - outer.left;

double _end(Rect outer, Rect inner, bool rtl) =>
    rtl ? inner.left - outer.left : outer.right - inner.right;

/// The width the leading takes, from its token.
double _leadingWidth(_L l) => switch (l) {
  _L.logo => AppSizes.logoRow,
  _L.icon => AppIconSizes.rowLarge,
  _L.checkOn || _L.checkOff => AppSizes.checkbox,
  _L.none => 0,
};

/// How many pixels inside [area] differ from [background], in a capture
/// of the [boundary] `RepaintBoundary` at one pixel per logical pixel.
Future<int> _inkedPixels(
  WidgetTester tester,
  Finder boundary,
  Finder area,
  Color background,
) async {
  final origin = tester.getTopLeft(boundary);
  final rect = tester.getRect(area).shift(-origin);
  final render = tester.renderObject<RenderRepaintBoundary>(boundary);
  final count = await tester.runAsync(() async {
    final image = await render.toImage();
    final bytes = (await image.toByteData())!;
    final width = image.width;
    image.dispose();
    final target = [
      (background.r * 255).round(),
      (background.g * 255).round(),
      (background.b * 255).round(),
    ];
    var inked = 0;
    for (var y = rect.top.ceil(); y < rect.bottom.floor(); y++) {
      for (var x = rect.left.ceil(); x < rect.right.floor(); x++) {
        final i = (y * width + x) * 4;
        for (var c = 0; c < 3; c++) {
          if (bytes.getUint8(i + c) != target[c]) {
            inked++;
            break;
          }
        }
      }
    }
    return inked;
  });
  return count ?? 0;
}

void main() {
  testWidgets('every leading × trailing pair: padding, s12 gaps, start and '
      'end placement, centred, white, no divider, in en and ar', (
    tester,
  ) async {
    await forEachLayout(tester, (context) => _allPairs(context, _short), (
      layout,
    ) {
      expectNoOverflow(tester);
      final rtl = _isRtl(layout);
      final available = layout.size.width - 2 * AppSpacing.screenMargin;
      for (final (l, t) in _pairs) {
        final key = _key(l, t);
        final s = _sample(tester.element(find.byKey(key)), _short);
        final reason = '$l $t';
        final row = tester.getRect(_content(key));
        expect(row.width, moreOrLessEquals(available, epsilon: _px));

        final decoration =
            tester.widget<Container>(_content(key)).decoration!
                as BoxDecoration;
        expect(decoration.color, AppColors.white, reason: reason);
        expect(decoration.border, isNull, reason: reason);

        final texts = tester.getRect(_texts(key));
        final parts = <Rect>[texts];
        var textStart = AppSpacing.rowPaddingX;
        if (l != _L.none) {
          final leading = tester.getRect(_leadingOf(key, l));
          parts.add(leading);
          expect(leading.width, moreOrLessEquals(_leadingWidth(l)));
          expect(
            _start(row, leading, rtl),
            moreOrLessEquals(AppSpacing.rowPaddingX, epsilon: _px),
            reason: reason,
          );
          expect(
            leading.center.dy,
            moreOrLessEquals(row.center.dy, epsilon: _px),
          );
          textStart += _leadingWidth(l) + AppSpacing.s12;
        }
        expect(
          _start(row, texts, rtl),
          moreOrLessEquals(textStart, epsilon: _px),
          reason: reason,
        );
        if (t == _T.none) {
          expect(
            _end(row, texts, rtl),
            moreOrLessEquals(AppSpacing.rowPaddingX, epsilon: _px),
            reason: reason,
          );
        } else {
          final trailing = tester.getRect(_trailingOf(key, t, s));
          parts.add(trailing);
          expect(
            _end(row, trailing, rtl),
            moreOrLessEquals(AppSpacing.rowPaddingX, epsilon: _px),
            reason: reason,
          );
          final gap = rtl
              ? texts.left - trailing.right
              : trailing.left - texts.right;
          expect(gap, moreOrLessEquals(AppSpacing.s12, epsilon: _px));
          expect(
            trailing.center.dy,
            moreOrLessEquals(row.center.dy, epsilon: _px),
            reason: reason,
          );
        }
        // The tallest part sits rowPaddingY from the top and the bottom.
        final top = parts.map((r) => r.top).reduce((a, b) => a < b ? a : b);
        final bottom = parts
            .map((r) => r.bottom)
            .reduce((a, b) => a > b ? a : b);
        expect(
          top - row.top,
          moreOrLessEquals(AppSpacing.rowPaddingY, epsilon: _px),
          reason: reason,
        );
        expect(
          row.bottom - bottom,
          moreOrLessEquals(AppSpacing.rowPaddingY, epsilon: _px),
          reason: reason,
        );
      }
    });
  });

  testWidgets('title in rowTitle and subtitle in slate caption, both '
      'isolated where they are names', (tester) async {
    await forEachLayout(
      tester,
      (context) {
        final s = _sample(context, _short);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _row(_L.none, _T.none, s, key: const Key('plain')),
            AppListRow(
              key: const Key('named'),
              title: s.title,
              subtitle: s.subtitle,
              subtitleName: s.name,
              leading: AppRowLeading.none,
              trailing: AppRowTrailing.heart,
            ),
            AppListRow(
              key: const Key('nameOnly'),
              title: s.title,
              subtitleName: s.name,
              leading: AppRowLeading.none,
              trailing: AppRowTrailing.none,
            ),
            _row(
              _L.none,
              _T.none,
              s,
              key: const Key('noSubtitle'),
              subtitle: false,
            ),
          ],
        );
      },
      (_) {
        final context = tester.element(find.byKey(const Key('plain')));
        final s = _sample(context, _short);
        final text = context.appText;
        final caption = text.caption.copyWith(
          color: context.appColors.textSecondary,
        );
        expect(context.appColors.textSecondary, AppColors.slate);

        List<Text> textsOf(String key) =>
            tester.widgetList<Text>(_in(Key(key), find.byType(Text))).toList();

        final plain = textsOf('plain');
        expect(plain, hasLength(2));
        // The mixed-script title is wrapped in FSI … PDI.
        expect(plain.first.data, '\u2068${s.title}\u2069');
        expect(plain.first.style, text.rowTitle);
        expect(plain.first.maxLines, isNull, reason: 'the title wraps');
        expect(plain.last.data, s.subtitle);
        expect(plain.last.style, caption);

        expect(
          textsOf('named').last.data,
          '\u2068${s.name}\u2069\u00A0· ${s.subtitle}',
        );
        expect(textsOf('nameOnly').last.data, '\u2068${s.name}\u2069');
        expect(textsOf('noSubtitle'), hasLength(1));
      },
    );
  });

  testWidgets('leading tokens: logo 40 r10 on white in a Line hairline, '
      'navy rowLarge icon, checkbox on and off', (tester) async {
    await forEachLayout(tester, (context) => _allPairs(context, _short), (_) {
      final logoKey = _key(_L.logo, _T.chevron);
      final image = tester.widget<AppImage>(_leadingOf(logoKey, _L.logo));
      expect(image.image, isNull);
      expect(image.width, AppSizes.logoRow);
      expect(image.height, AppSizes.logoRow);
      expect(image.borderRadius, AppRadii.logoBorder);
      expect(image.semanticLabel, isNull, reason: 'decorative (FR-044)');
      expect(image.fit, BoxFit.contain, reason: 'a logo is never cropped');
      final frame = tester
          .widgetList<DecoratedBox>(
            find.ancestor(
              of: _leadingOf(logoKey, _L.logo),
              matching: find.byType(DecoratedBox),
            ),
          )
          .take(2)
          .toList();
      expect(frame.first.position, DecorationPosition.background);
      expect(
        frame.first.decoration,
        BoxDecoration(
          color: AppColors.white,
          borderRadius: AppRadii.logoBorder,
        ),
      );
      expect(frame.last.position, DecorationPosition.foreground);
      expect(
        frame.last.decoration,
        BoxDecoration(
          border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
          borderRadius: AppRadii.logoBorder,
        ),
      );
      expect(
        tester.getSize(_leadingOf(logoKey, _L.logo)),
        Size.square(AppSizes.logoRow),
      );

      final iconKey = _key(_L.icon, _T.chevron);
      final icon = tester.widget<Icon>(_leadingOf(iconKey, _L.icon));
      expect(icon.size, AppIconSizes.rowLarge);
      expect(icon.color, AppColors.navy);
      expect(icon.semanticLabel, isNull);
      expect(
        _in(iconKey, find.byType(IconBubble)),
        findsNothing,
        reason: 'a bare glyph, no bubble (Maro, 2026-10-25)',
      );

      final onKey = _key(_L.checkOn, _T.chevron);
      final on = tester.widget<IconBubble>(_leadingOf(onKey, _L.checkOn));
      expect(on.size, AppSizes.checkbox);
      expect(on.iconSize, AppIconSizes.inlineSmall);
      expect(on.background, AppColors.navy);
      expect(on.iconColor, AppColors.white);
      expect(on.borderRadius, AppRadii.tagBorder);
      expect(on.borderColor, isNull);

      final offKey = _key(_L.checkOff, _T.chevron);
      final off = tester.widget<DecoratedBox>(_leadingOf(offKey, _L.checkOff));
      expect(
        off.decoration,
        BoxDecoration(
          border: Border.all(
            color: AppColors.control,
            width: AppStrokes.checkbox,
          ),
          borderRadius: AppRadii.tagBorder,
        ),
      );
      expect(
        tester.getSize(_leadingOf(offKey, _L.checkOff)),
        Size.square(AppSizes.checkbox),
      );
    });
  });

  testWidgets('trailing tokens: slate chevron, navy check circle, ltr price, '
      'raspberry heart, Blush badge, success note', (tester) async {
    await forEachLayout(tester, (context) => _allPairs(context, _short), (
      layout,
    ) {
      Key key(_T t) => _key(_L.none, t);
      final context = tester.element(find.byKey(key(_T.chevron)));
      final s = _sample(context, _short);
      final text = context.appText;
      final colors = context.appColors;

      final chevron = tester.widget<Icon>(
        _trailingOf(key(_T.chevron), _T.chevron, s),
      );
      expect(chevron.size, AppIconSizes.row);
      expect(chevron.color, colors.textSecondary);
      expect(chevron.icon!.matchTextDirection, isTrue);

      final check = tester.widget<IconBubble>(
        _trailingOf(key(_T.check), _T.check, s),
      );
      expect(check.icon, AppIcons.check);
      expect(check.size, AppSizes.trailingCheck);
      expect(check.iconSize, AppIconSizes.inlineTiny);
      expect(check.background, AppColors.navy);
      expect(check.iconColor, AppColors.white);
      expect(check.borderRadius, isNull, reason: 'a circle');

      final price = tester.widget<Text>(
        _trailingOf(key(_T.price), _T.price, s),
      );
      expect(price.data, '\u2066${s.price}\u2069');
      expect(price.style, text.statValueSmall);
      expect(price.maxLines, isNull, reason: 'a fee is never cut');

      final heart = tester.widget<Icon>(
        _trailingOf(key(_T.heart), _T.heart, s),
      );
      expect(heart.size, AppIconSizes.rowLarge);
      expect(heart.color, colors.primary);
      expect(heart.color, AppColors.raspberry);
      expect(
        heart.semanticLabel,
        _isRtl(layout)
            ? AppLocalizationsAr().actionSave
            : AppLocalizationsEn().actionSave,
      );

      final badgeKey = key(_T.badge);
      final badgeLabel = tester.widget<Text>(_in(badgeKey, find.text(s.badge)));
      expect(
        badgeLabel.style,
        text.badgeSmall.copyWith(color: colors.statusRose.foreground),
      );
      expect(colors.statusRose.foreground, AppColors.raspberryDeep);
      expect(badgeLabel.maxLines, 1);
      expect(badgeLabel.overflow, TextOverflow.ellipsis);
      final badgeBox = tester.widget<DecoratedBox>(
        find
            .ancestor(
              of: _in(badgeKey, find.text(s.badge)),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      expect(
        badgeBox.decoration,
        BoxDecoration(
          color: colors.statusRose.background,
          borderRadius: AppRadii.badgeSmallBorder,
        ),
      );
      expect(colors.statusRose.background, AppColors.blush);
      final badgeRect = tester.getRect(_trailingOf(badgeKey, _T.badge, s));
      final labelRect = tester.getRect(_in(badgeKey, find.text(s.badge)));
      expect(
        labelRect.left - badgeRect.left,
        moreOrLessEquals(AppSpacing.s8, epsilon: _px),
      );
      expect(
        badgeRect.right - labelRect.right,
        moreOrLessEquals(AppSpacing.s8, epsilon: _px),
      );
      expect(
        badgeRect.height,
        greaterThanOrEqualTo(AppSizes.badgeSmallHeight - _px),
      );
      if (layout.textScale == 1) {
        expect(
          badgeRect.height,
          moreOrLessEquals(AppSizes.badgeSmallHeight, epsilon: _px),
        );
      }

      final added = tester.widget<Text>(
        _trailingOf(key(_T.added), _T.added, s),
      );
      expect(added.style, text.tag.copyWith(color: colors.success));
      expect(colors.success, AppColors.success);
    });
  });

  testWidgets('RTL: the chevron mirrors in ar only, and the leading sits at '
      'the start', (tester) async {
    await forEachLayout(tester, (context) => _allPairs(context, _short), (
      layout,
    ) {
      final key = _key(_L.icon, _T.chevron);
      final s = _sample(tester.element(find.byKey(key)), _short);
      final mirror = find.descendant(
        of: _trailingOf(key, _T.chevron, s),
        matching: find.byType(Transform),
      );
      final leading = tester.getRect(_leadingOf(key, _L.icon));
      final chevron = tester.getRect(_trailingOf(key, _T.chevron, s));
      final title = tester.getRect(_in(key, find.text(isolate(s.title))));
      if (_isRtl(layout)) {
        expect(mirror, findsOneWidget);
        expect(tester.widget<Transform>(mirror).transform.storage.first, -1);
        expect(leading.left, greaterThan(title.right));
        expect(chevron.right, lessThan(title.left));
      } else {
        expect(mirror, findsNothing);
        expect(leading.right, lessThan(title.left));
        expect(chevron.left, greaterThan(title.right));
      }
    });
  });

  testWidgets('divider: a Line hairline across the top, above the padding', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) {
        final s = _sample(context, _short);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _row(_L.none, _T.none, s, key: const Key('plain')),
            _row(_L.none, _T.none, s, key: const Key('divided'), divider: true),
          ],
        );
      },
      (_) {
        const plain = Key('plain');
        const divided = Key('divided');
        final s = _sample(tester.element(find.byKey(plain)), _short);
        final decoration =
            tester.widget<Container>(_content(divided)).decoration!
                as BoxDecoration;
        expect(
          decoration.border,
          Border(
            top: BorderSide(color: AppColors.line, width: AppStrokes.hairline),
          ),
        );
        final row = tester.getRect(_content(divided));
        final title = tester.getRect(_in(divided, find.text(isolate(s.title))));
        expect(
          title.top - row.top,
          moreOrLessEquals(
            AppStrokes.hairline + AppSpacing.rowPaddingY,
            epsilon: _px,
          ),
        );
        expect(
          row.height,
          moreOrLessEquals(
            tester.getSize(_content(plain)).height + AppStrokes.hairline,
            epsilon: _px,
          ),
        );
      },
    );
  });

  testWidgets('long text: titles and subtitles wrap, the badge ellipsizes, '
      'nothing overflows', (tester) async {
    await forEachLayout(
      tester,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _row(
            _L.none,
            _T.none,
            _sample(context, _short),
            key: const Key('short'),
            subtitle: false,
          ),
          Expanded(child: _allPairs(context, _long)),
        ],
      ),
      (layout) {
        expectNoOverflow(tester);
        final s = _sample(
          tester.element(find.byKey(const Key('short'))),
          _long,
        );
        final oneLine = tester
            .getSize(_in(const Key('short'), find.byType(Text)))
            .height;
        final key = _key(_L.logo, _T.badge);
        final title = _in(key, find.text(isolate(s.title)));
        expect(tester.getSize(title).height, greaterThan(oneLine * 1.5));
        final badge = tester.renderObject<RenderParagraph>(
          _in(key, find.text(s.badge)),
        );
        expect(badge.didExceedMaxLines, isTrue, reason: 'ellipsized');
        // The badge took everything but the texts' longest word: the
        // texts are exactly that wide, and the title no narrower than its
        // own longest word.
        final badgeWidth = tester.getSize(_trailingOf(key, _T.badge, s)).width;
        expect(badgeWidth, greaterThan(0));
        final textsWidth = tester.getSize(_texts(key)).width;
        expect(
          textsWidth,
          moreOrLessEquals(_minWidth(tester, _texts(key)), epsilon: _px),
        );
        expect(textsWidth, greaterThanOrEqualTo(_minWidth(tester, title)));

        for (final (l, t) in _pairs) {
          final key = _key(l, t);
          final reason = '$l $t';
          final title = _in(key, find.text(isolate(s.title)));
          // The title is never squeezed narrower than its longest word.
          expect(
            tester.getSize(_texts(key)).width,
            greaterThanOrEqualTo(_minWidth(tester, title) - _px),
            reason: reason,
          );
          if (t == _T.none) continue;
          // Texts, gap and trailing fill the row between the paddings.
          final row = tester.getRect(_content(key));
          final trailing = tester.getSize(_trailingOf(key, t, s)).width;
          expect(
            tester.getSize(_texts(key)).width + AppSpacing.s12 + trailing,
            moreOrLessEquals(
              row.width -
                  2 * AppSpacing.rowPaddingX -
                  (l == _L.none ? 0 : _leadingWidth(l) + AppSpacing.s12),
              epsilon: _px,
            ),
            reason: reason,
          );
        }

        // A price or note wraps between its words but is never cut.
        for (final t in [_T.price, _T.added]) {
          final key = _key(_L.logo, t);
          final text = _trailingOf(key, t, s);
          final paragraph = tester.renderObject<RenderParagraph>(text);
          expect(paragraph.didExceedMaxLines, isFalse, reason: '$t');
          expect(
            tester.getSize(text).width,
            greaterThanOrEqualTo(_minWidth(tester, text) - _px),
            reason: '$t keeps its longest word whole',
          );
        }
      },
    );
  });

  testWidgets('a badge wider than half the row but short of the title floor '
      'keeps its natural width, not ellipsized', (tester) async {
    // Five short words: the title's floor is one of them, and the badge,
    // much wider than half the row, still fits beside it.
    const title = 'A B C D E';
    const badge = 'Recommended by your counsellor';
    await forEachLayout(
      tester,
      (context) => const AppListRow(
        key: Key('medium'),
        title: title,
        leading: AppRowLeading.none,
        trailing: AppRowTrailing.badge(badge),
      ),
      (layout) {
        expectNoOverflow(tester);
        const key = Key('medium');
        final label = _in(key, find.text(badge));
        final paragraph = tester.renderObject<RenderParagraph>(label);
        expect(paragraph.didExceedMaxLines, isFalse);
        final badgeBox = find
            .ancestor(of: label, matching: find.byType(Padding))
            .first;
        final width = tester.getSize(badgeBox).width;
        expect(
          width,
          moreOrLessEquals(
            tester
                .renderObject<RenderBox>(badgeBox)
                .getMaxIntrinsicWidth(
                  double.infinity,
                ),
            epsilon: _px,
          ),
        );
        final row = tester.getSize(_content(key)).width;
        expect(
          width,
          greaterThan((row - 2 * AppSpacing.rowPaddingX - AppSpacing.s12) / 2),
          reason: 'past the old half-row cap ($layout)',
        );
      },
    );
  });

  testWidgets('a word too long for the row: the badge yields, a price keeps '
      'its longest word, nothing overflows', (tester) async {
    const word = 'Kuala-Lumpur-International-Business-School-of-Technology';
    await forEachLayout(
      tester,
      (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final t in [_T.badge, _T.price, _T.chevron])
            AppListRow(
              key: ValueKey(t),
              title: word,
              leading: const AppRowLeading.logo(null),
              trailing: _trailing(t, _sample(context, _long)),
            ),
        ],
      ),
      (_) {
        expectNoOverflow(tester);
        final s = _sample(
          tester.element(find.byKey(const ValueKey(_T.badge))),
          _long,
        );
        final badge = tester.renderObject<RenderParagraph>(
          _in(const ValueKey(_T.badge), find.text(s.badge)),
        );
        expect(
          badge.size.width,
          lessThan(badge.getMaxIntrinsicWidth(double.infinity)),
        );
        final price = _in(const ValueKey(_T.price), find.text(ltr(s.price)));
        expect(
          tester.getSize(price).width,
          greaterThanOrEqualTo(_minWidth(tester, price) - _px),
        );
        expect(
          tester.getSize(
            _in(const ValueKey(_T.chevron), find.byIcon(AppIcons.chevronRight)),
          ),
          Size.square(AppIconSizes.row),
          reason: 'an icon never collapses',
        );
      },
    );
  });

  testWidgets('a word too long for the row never squeezes the badge below '
      'its padding plus one "…", which it still shows (360 @1.3)', (
    tester,
  ) async {
    // One word each, far wider than the row: the title's floor alone
    // leaves the badge nothing.
    const words = {
      'en': 'Rindfleischetikettierungsüberwachungsaufgabenübertragungsgesetz',
      'ar': 'والاستراتيجيةوالتكنولوجياوالابتكاروالاستشاراتالأكاديمية',
    };
    const key = Key('floor');
    const shot = Key('shot');
    await forEachLayout(
      tester,
      (context) => RepaintBoundary(
        key: shot,
        child: AppListRow(
          key: key,
          title: words[Localizations.localeOf(context).languageCode]!,
          leading: const AppRowLeading.logo(null),
          trailing: AppRowTrailing.badge(_sample(context, _short).badge),
        ),
      ),
      layouts: ComponentLayout.all.where(
        (l) =>
            l.size == ComponentLayout.smallSize &&
            l.textScale == ComponentLayout.largeTextScale,
      ),
      (layout) async {
        expectNoOverflow(tester);
        final s = _sample(tester.element(find.byKey(key)), _short);
        final labelFinder = _in(key, find.text(s.badge));
        final label = tester.renderObject<RenderParagraph>(labelFinder);
        expect(label.didExceedMaxLines, isTrue, reason: 'ellipsized');

        // The floor: the badge's padding plus one "…" in the label's style.
        final ellipsis = TextPainter(
          text: TextSpan(text: '…', style: label.text.style),
          textScaler: label.textScaler,
          textDirection: label.textDirection,
          locale: label.locale,
        )..layout();
        addTearDown(ellipsis.dispose);
        final floor = 2 * AppSpacing.s8 + ellipsis.width;
        final badge = tester.getSize(_trailingOf(key, _T.badge, s)).width;
        expect(badge, moreOrLessEquals(floor, epsilon: _px));

        // Something is drawn over the Blush where the label sits: the "…".
        // (A paragraph alone draws nothing at that width.)
        final blush =
            (tester
                        .widget<DecoratedBox>(
                          find
                              .ancestor(
                                of: labelFinder,
                                matching: find.byType(DecoratedBox),
                              )
                              .first,
                        )
                        .decoration
                    as BoxDecoration)
                .color!;
        expect(
          await _inkedPixels(tester, find.byKey(shot), labelFinder, blush),
          greaterThan(0),
        );

        // The title gets the rest: texts, gap and badge fill the row.
        final row = tester.getRect(_content(key));
        expect(
          tester.getSize(_texts(key)).width + AppSpacing.s12 + badge,
          moreOrLessEquals(
            row.width -
                2 * AppSpacing.rowPaddingX -
                _leadingWidth(_L.logo) -
                AppSpacing.s12,
            epsilon: _px,
          ),
        );
      },
    );
  });

  testWidgets('answers intrinsic queries: the same height under '
      'IntrinsicHeight, for every pair and long text', (tester) async {
    // Also checks every intrinsic answer against the real layout.
    debugCheckIntrinsicSizes = true;
    try {
      for (final samples in [_short, _long]) {
        await forEachLayout(
          tester,
          (context) {
            final s = _sample(context, samples);
            return SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final (l, t) in _pairs) ...[
                    _row(l, t, s, onTap: () {}),
                    IntrinsicHeight(
                      child: _row(l, t, s, key: _key(l, t, 'i'), onTap: () {}),
                    ),
                  ],
                ],
              ),
            );
          },
          (layout) {
            expect(tester.takeException(), isNull);
            for (final (l, t) in _pairs) {
              final inIntrinsic = tester.getSize(find.byKey(_key(l, t, 'i')));
              final plain = tester.getSize(find.byKey(_key(l, t)));
              expect(
                inIntrinsic.height,
                moreOrLessEquals(plain.height, epsilon: _px),
                reason: '$l $t $layout',
              );
              expect(inIntrinsic.width, moreOrLessEquals(plain.width));
            }
          },
        );
      }
    } finally {
      debugCheckIntrinsicSizes = false;
    }
  });

  testWidgets('enabled: full opacity, taps call onTap, hit area at least '
      '48', (tester) async {
    var taps = 0;
    await forEachLayout(
      tester,
      (context) => _allPairs(context, _short, onTap: () => taps++),
      (_) async {
        expectMinTapTarget(tester, find.byType(InteractiveSurface));
        final key = _key(_L.logo, _T.chevron);
        final opacity = tester.widget<Opacity>(
          _in(key, find.byType(Opacity)).first,
        );
        expect(opacity.opacity, 1);
        await tester.tap(find.byKey(key));
        await tester.pump();
      },
    );
    expect(taps, ComponentLayout.all.length);
  });

  testWidgets('semantics: title, subtitle and trailing text in one node, '
      'checkbox checked state, check selected, heart read as Save', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    String label(_T t, _Sample s, String save) => [
      isolate(s.title),
      s.subtitle,
      ...switch (t) {
        _T.price => [ltr(s.price)],
        _T.heart => [save],
        _T.badge => [s.badge],
        _T.added => [s.added],
        _ => <String>[],
      },
    ].join('\n');

    for (final (l, t) in _pairs) {
      await forEachLayout(
        tester,
        (context) => _row(l, t, _sample(context, _short), onTap: () {}),
        (layout) {
          final key = _key(l, t);
          expectLocalizedLabel(
            tester,
            find.byKey(key),
            en: label(t, _short['en']!, AppLocalizationsEn().actionSave),
            ar: label(t, _short['ar']!, AppLocalizationsAr().actionSave),
          );
          expect(
            tester.getSemantics(_in(key, find.byType(InteractiveSurface))),
            containsSemantics(
              isButton: false,
              hasTapAction: true,
              hasEnabledState: true,
              isEnabled: true,
              hasCheckedState: l == _L.checkOn || l == _L.checkOff,
              isChecked: l == _L.checkOn,
              hasSelectedState: t == _T.check,
              isSelected: t == _T.check,
            ),
            reason: '$l $t',
          );
        },
        layouts: ComponentLayout.all.where((c) => c.textScale == 1),
      );
    }
    handle.dispose();
  });

  testWidgets('without onTap: plain content, not dimmed, not announced '
      'disabled, still one item with its states', (tester) async {
    final handle = tester.ensureSemantics();
    await forEachLayout(
      tester,
      (context) {
        final s = _sample(context, _short);
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _row(_L.logo, _T.chevron, s),
            _row(_L.checkOn, _T.check, s),
          ],
        );
      },
      (_) {
        expect(find.byType(InteractiveSurface), findsNothing);
        for (final (l, t) in [(_L.logo, _T.chevron), (_L.checkOn, _T.check)]) {
          final key = _key(l, t);
          final opacities = tester.widgetList<Opacity>(
            _in(key, find.byType(Opacity)),
          );
          expect(opacities.where((o) => o.opacity < 1), isEmpty);
          expect(
            tester.getSemantics(find.byKey(key)),
            containsSemantics(
              hasTapAction: false,
              hasEnabledState: false,
              isButton: false,
              isFocusable: false,
              hasCheckedState: l == _L.checkOn,
              isChecked: l == _L.checkOn,
              hasSelectedState: t == _T.check,
              isSelected: t == _T.check,
            ),
            reason: '$l $t',
          );
        }
        expectLocalizedLabel(
          tester,
          find.byKey(_key(_L.logo, _T.chevron)),
          en: '${isolate(_short['en']!.title)}\n${_short['en']!.subtitle}',
          ar: '${isolate(_short['ar']!.title)}\n${_short['ar']!.subtitle}',
        );
      },
    );
    handle.dispose();
  });

  testWidgets('pressed: the light navy overlay over the square row', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.pressed},
        child: _row(
          _L.logo,
          _T.chevron,
          _sample(context, _short),
          onTap: () {},
        ),
      ),
      (_) {
        final overlay = tester.widget<DecoratedBox>(
          _in(
            _key(_L.logo, _T.chevron),
            find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.position == DecorationPosition.foreground &&
                  w.decoration is ShapeDecoration,
            ),
          ),
        );
        final decoration = overlay.decoration as ShapeDecoration;
        expect(decoration.color, AppStateTokens.pressedOverlayOnLight);
        expect(decoration.shape, const RoundedRectangleBorder());
      },
    );
  });

  testWidgets('focus: a navy focusRingWidth ring, inset focusRingGap inside '
      'the row', (tester) async {
    await forEachLayout(
      tester,
      (context) => ForcedInteractionState(
        states: const {WidgetState.focused},
        child: _row(
          _L.logo,
          _T.chevron,
          _sample(context, _short),
          onTap: () {},
        ),
      ),
      (_) {
        final key = _key(_L.logo, _T.chevron);
        final ring = _in(key, find.byType(PositionedDirectional));
        expect(ring, findsOneWidget);
        final row = tester.getRect(_content(key));
        final ringRect = tester.getRect(ring);
        expect(
          ringRect,
          rectMoreOrLessEquals(
            row.deflate(AppStateTokens.focusRingGap),
            epsilon: _px,
          ),
        );
        // The whole stroke is inside the row: on a full-width row an
        // outside ring would leave the screen.
        expect(row.intersect(ringRect), ringRect);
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
        expect(side.color, AppColors.navy);
        expect(side.width, AppStateTokens.focusRingWidth);
        expect(side.strokeAlign, BorderSide.strokeAlignInside);
        expect(
          tester
              .widget<InteractiveSurface>(
                _in(key, find.byType(InteractiveSurface)),
              )
              .insetFocusRing,
          isTrue,
        );
      },
    );
  });

  testWidgets("the row's baseline is its title's first line, and the dry "
      'baseline matches it', (tester) async {
    // Baseline puts its child's baseline a fixed distance from its top: in
    // layout through the row's baseline, in a dry layout through its dry
    // baseline. So the two sizes agree only if the baselines do, and the
    // title sits where a lone title under the same Baseline sits.
    const cases = ['price', 'badge', 'chevron', 'tall'];
    AppListRow row(String name, BuildContext context) => switch (name) {
      'price' => _row(_L.logo, _T.price, _sample(context, _long)),
      'badge' => _row(_L.logo, _T.badge, _sample(context, _long)),
      'chevron' => _row(_L.logo, _T.chevron, _sample(context, _long)),
      // One short line beside a price that wraps to several: the texts sit
      // lower than the top of the body.
      _ => const AppListRow(
        title: 'A',
        leading: AppRowLeading.none,
        trailing: AppRowTrailing.price(
          '5800 – 12500 / year, or 2900 per semester in two instalments, '
          'before any scholarship or sibling discount',
        ),
      ),
    };
    String title(String name, BuildContext context) =>
        isolate(name == 'tall' ? 'A' : _sample(context, _long).title);
    Widget atBaseline(Key key, Widget child) => Baseline(
      key: key,
      baseline: AppSizes.minTapTarget,
      baselineType: TextBaseline.alphabetic,
      child: child,
    );

    await forEachLayout(
      tester,
      (context) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final name in cases) ...[
              atBaseline(ValueKey(name), row(name, context)),
              atBaseline(
                ValueKey('$name-ref'),
                Text(title(name, context), style: context.appText.rowTitle),
              ),
            ],
          ],
        ),
      ),
      (layout) {
        for (final name in cases) {
          final reason = '$name $layout';
          final box = tester.renderObject<RenderBaseline>(
            find.byKey(ValueKey(name)),
          );
          expect(
            box.getDryLayout(box.constraints),
            box.size,
            reason: reason,
          );
          final context = tester.element(find.byKey(ValueKey(name)));
          final text = title(name, context);
          final inRow = tester.getTopLeft(
            find.descendant(
              of: find.byKey(ValueKey(name)),
              matching: find.text(text),
            ),
          );
          final alone = tester.getTopLeft(
            find.descendant(
              of: find.byKey(ValueKey('$name-ref')),
              matching: find.text(text),
            ),
          );
          expect(
            inRow.dy - tester.getTopLeft(find.byKey(ValueKey(name))).dy,
            moreOrLessEquals(
              alone.dy -
                  tester.getTopLeft(find.byKey(ValueKey('$name-ref'))).dy,
              epsilon: _px,
            ),
            reason: reason,
          );
        }
      },
    );
  });

  testWidgets('done: a success-green circled check, not announced as '
      'selected (spec 006, AP.13)', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (_) => const AppListRow(
        title: 'APU',
        leading: AppRowLeading.none,
        trailing: AppRowTrailing.done,
      ),
    );
    final icon = tester.widget<Icon>(find.byIcon(AppIcons.circleCheck));
    expect(icon.color, AppColors.success);
    expect(icon.size, AppIconSizes.row);
    expect(
      tester.getSemantics(find.byType(AppListRow)),
      isNot(containsSemantics(isSelected: true)),
    );
    expectNoOverflow(tester);
    handle.dispose();
  });

  testWidgets(
    'semanticLabel replaces the texts of the row for a screen reader, '
    'tappable or plain (spec 009, ST.9)',
    (tester) async {
      final handle = tester.ensureSemantics();
      for (final onTap in <VoidCallback?>[() {}, null]) {
        await pumpComponent(
          tester,
          (_) => AppListRow(
            title: '+966 53 523 3261',
            subtitle: 'second line',
            semanticLabel: 'Saudi Arabia, +966 53 523 3261',
            leading: AppRowLeading.none,
            trailing: AppRowTrailing.external,
            onTap: onTap,
          ),
        );
        expect(
          find.bySemanticsLabel('Saudi Arabia, +966 53 523 3261'),
          findsOneWidget,
        );
        // The title and subtitle are no longer read separately.
        expect(find.bySemanticsLabel(RegExp('second line')), findsNothing);
        expect(find.bySemanticsLabel('+966 53 523 3261'), findsNothing);
      }
      handle.dispose();
    },
  );

  test('copyWith keeps the semantic label', () {
    const row = AppListRow(
      title: 'T',
      semanticLabel: 'Label',
      leading: AppRowLeading.none,
      trailing: AppRowTrailing.none,
    );
    expect(row.copyWith(divider: true).semanticLabel, 'Label');
  });

  test('copyWith replaces only the divider', () {
    void onTap() {}
    const key = Key('row');
    const leading = AppRowLeading.logo(null);
    const trailing = AppRowTrailing.price('5800');
    final row = AppListRow(
      key: key,
      title: 'Title',
      subtitle: 'Subtitle',
      subtitleName: 'Name',
      leading: leading,
      trailing: trailing,
      onTap: onTap,
    );
    final copy = row.copyWith(divider: true);
    expect(copy.divider, isTrue);
    expect(copy.key, key);
    expect(copy.title, 'Title');
    expect(copy.subtitle, 'Subtitle');
    expect(copy.subtitleName, 'Name');
    expect(copy.leading, same(leading));
    expect(copy.trailing, same(trailing));
    expect(copy.onTap, same(onTap));
    expect(copy.copyWith().divider, isTrue);
    expect(copy.copyWith(divider: false).divider, isFalse);
  });
}
