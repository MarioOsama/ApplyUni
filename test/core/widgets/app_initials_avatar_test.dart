import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_gradients.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/widgets/app_initials_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

String _label(BuildContext context, String name) =>
    Localizations.localeOf(context).languageCode == 'ar'
    ? 'صورة الملف الشخصي لـ $name'
    : 'Profile picture of $name';

final Finder _avatar = find.byType(AppInitialsAvatar);

void main() {
  group('AppInitialsAvatar.initialsOf', () {
    test('Latin: first letter of the first and last parts, in capitals', () {
      expect(AppInitialsAvatar.initialsOf('Layla Al-Sayed'), 'LA');
      expect(AppInitialsAvatar.initialsOf('Test Student'), 'TS');
      expect(AppInitialsAvatar.initialsOf('omar hassan'), 'OH');
      expect(
        AppInitialsAvatar.initialsOf('Layla Mariam Khadija Al-Sayed'),
        'LA',
      );
    });

    test('Latin: a single part gives its first two letters', () {
      expect(AppInitialsAvatar.initialsOf('Layla'), 'LA');
      expect(AppInitialsAvatar.initialsOf('x'), 'X');
    });

    test('Arabic: the first letter of each part, two at most, spaced', () {
      expect(AppInitialsAvatar.initialsOf('ليلى السيد'), 'ل س');
      expect(AppInitialsAvatar.initialsOf('محمد أحمد علي حسن'), 'م أ');
      expect(AppInitialsAvatar.initialsOf('ليلى'), 'ل');
    });

    test('Arabic: the article ال is skipped, unless it is the whole part', () {
      expect(AppInitialsAvatar.initialsOf('عبد الرحمن'), 'ع ر');
      expect(AppInitialsAvatar.initialsOf('ال'), 'ا');
      expect(AppInitialsAvatar.initialsOf('الله'), 'ل');
    });

    test('mixed scripts follow the first letter', () {
      expect(AppInitialsAvatar.initialsOf('Layla Ahmed محمد'), 'Lم');
      expect(AppInitialsAvatar.initialsOf('ليلى Sayed'), 'ل S');
    });

    test('empty, blank or letterless names give ?', () {
      expect(AppInitialsAvatar.initialsOf(''), '?');
      expect(AppInitialsAvatar.initialsOf('   '), '?');
      expect(AppInitialsAvatar.initialsOf('- 123 ()'), '?');
    });

    test('extra spaces, marks and digits are ignored', () {
      expect(AppInitialsAvatar.initialsOf('  Layla   Al-Sayed  '), 'LA');
      expect(AppInitialsAvatar.initialsOf('(Layla) 2nd Al-Sayed'), 'LA');
      expect(AppInitialsAvatar.initialsOf('- Layla'), 'LA');
    });

    test('a letter keeps its combining marks', () {
      expect(AppInitialsAvatar.initialsOf('Élodie Martin'), 'ÉM');
      expect(AppInitialsAvatar.initialsOf('مُحَمَّد علي'), 'مُ ع');
    });
  });

  testWidgets('draws the letters white on the primary gradient in a circle, '
      'in every layout', (tester) async {
    await forEachLayout(
      tester,
      (context) => AppInitialsAvatar(
        name: 'Layla Al-Sayed',
        semanticLabel: _label(context, 'Layla Al-Sayed'),
      ),
      (layout) {
        expect(find.text('LA'), findsOneWidget);
        final style = tester.widget<Text>(find.text('LA')).style!;
        expect(style.color, AppColors.white);
        expect(style.fontWeight, FontWeight.w800);

        final decoration =
            tester
                    .widget<Container>(
                      find.descendant(
                        of: _avatar,
                        matching: find.byType(Container),
                      ),
                    )
                    .decoration!
                as BoxDecoration;
        expect(decoration.shape, BoxShape.circle);
        expect(decoration.gradient, AppGradients.primary);

        final size = tester.getSize(_avatar);
        expect(size, Size(AppSizes.avatar, AppSizes.avatar));
        expectNoOverflow(tester);
      },
    );
  });

  testWidgets('Arabic initials show in the Arabic layouts', (tester) async {
    await forEachLayout(
      tester,
      (context) => AppInitialsAvatar(
        name: 'ليلى السيد',
        semanticLabel: _label(context, 'ليلى السيد'),
      ),
      (layout) {
        expect(find.text('ل س'), findsOneWidget);
        expectNoOverflow(tester);
      },
    );
  });

  testWidgets('empty name shows ? and still has a label', (tester) async {
    await forEachLayout(
      tester,
      (context) =>
          AppInitialsAvatar(name: '', semanticLabel: _label(context, '')),
      (layout) {
        expect(find.text('?'), findsOneWidget);
        expectNoOverflow(tester);
      },
    );
  });

  testWidgets('a 60 character name and wide capitals fit the circle at 1.3 '
      '(the letters shrink, nothing overflows)', (tester) async {
    final longName = '${'W' * 28} ${'W' * 29}';
    expect(longName.length, 58);
    await forEachLayout(
      tester,
      (context) => AppInitialsAvatar(
        name: longName,
        semanticLabel: _label(context, longName),
      ),
      (layout) {
        expect(find.text('WW'), findsOneWidget);
        final circle = tester.getRect(_avatar);
        final letters = tester.getRect(find.text('WW'));
        expect(letters.width, lessThanOrEqualTo(circle.width));
        expect(letters.height, lessThanOrEqualTo(circle.height));
        expectNoOverflow(tester);
      },
    );
  });

  testWidgets('one labelled image for screen readers, the letters hidden', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await forEachLayout(
      tester,
      (context) => AppInitialsAvatar(
        name: 'Layla Al-Sayed',
        semanticLabel: _label(context, 'Layla Al-Sayed'),
      ),
      (layout) {
        final data = tester.getSemantics(_avatar).getSemanticsData();
        expect(
          data.label,
          _isRtl(layout)
              ? 'صورة الملف الشخصي لـ Layla Al-Sayed'
              : 'Profile picture of Layla Al-Sayed',
        );
        expect(data.flagsCollection.isImage, isTrue);
        // The letters add nothing: no second node reads "LA".
        expect(find.bySemanticsLabel('LA'), findsNothing);
      },
    );
    handle.dispose();
  });
  testWidgets('large is the 80 avatar of Profile details, with no overflow', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => AppInitialsAvatar(
        large: true,
        name: 'Layla Al-Sayed',
        semanticLabel: _label(context, 'Layla Al-Sayed'),
      ),
      (layout) {
        expect(find.text('LA'), findsOneWidget);
        expect(
          tester.getSize(_avatar),
          Size(AppSizes.avatarLarge, AppSizes.avatarLarge),
        );
        expect(AppSizes.avatarLarge, greaterThan(AppSizes.avatar));
        expectNoOverflow(tester);
      },
    );
  });
}

bool _isRtl(ComponentLayout layout) => layout.locale.languageCode == 'ar';
