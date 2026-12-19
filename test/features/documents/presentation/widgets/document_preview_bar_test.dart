// The preview's top bar (D.15 – D.19; spec 007 US6, T057).
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_preview_bar.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/pump_app.dart';

/// 120 characters, no spaces, nowhere to break (PTS).
final String _longName = '${'x' * 116}.pdf';

void main() {
  Future<void> pumpBar(
    WidgetTester tester, {
    String? name = 'passport.jpg',
    VoidCallback? onClose,
    VoidCallback? onDelete,
    bool canDelete = true,
    Locale locale = const Locale('en'),
    Size size = ComponentLayout.designSize,
    double textScale = 1,
  }) => tester.pumpApp(
    DocumentPreviewBar(
      typeLabel: 'Passport',
      name: name,
      onClose: onClose ?? () {},
      onDelete: onDelete,
      canDelete: canDelete,
    ),
    locale: locale,
    size: size,
    textScale: textScale,
  );

  testWidgets('shows the name, isolated and left to right, over the type', (
    tester,
  ) async {
    await pumpBar(tester, locale: const Locale('ar'));

    final name = tester.widget<Text>(find.text(ltr('passport.jpg')));
    expect(name.textDirection, TextDirection.ltr);
    expect(name.maxLines, 1);
    expect(name.overflow, TextOverflow.ellipsis);
    expect(find.text('Passport'), findsOneWidget);
    // Centred on the bar, as close and the empty end slot are the same width.
    final centre = tester.getCenter(find.text(ltr('passport.jpg'))).dx;
    expect(centre, closeTo(ComponentLayout.designSize.width / 2, 0.5));
  });

  testWidgets('no name: the type is the only line', (tester) async {
    await pumpBar(tester, name: null);
    expect(find.text('Passport'), findsOneWidget);
    expect(find.textContaining('.jpg'), findsNothing);
  });

  testWidgets('a long name is cut, not overflowing, at 360 x 640 @1.3', (
    tester,
  ) async {
    for (final locale in ComponentLayout.locales) {
      await pumpBar(
        tester,
        name: _longName,
        onDelete: () {},
        locale: locale,
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      expectNoOverflow(tester);
    }
  });

  testWidgets('close calls back; the trash is drawn only with onDelete', (
    tester,
  ) async {
    var closed = 0;
    var deleted = 0;
    await pumpBar(tester, onClose: () => closed++);
    expect(find.byIcon(AppIcons.trash2), findsNothing);
    await tester.tap(find.byIcon(AppIcons.x));
    expect(closed, 1);

    await pumpBar(tester, onDelete: () => deleted++);
    expect(find.byIcon(AppIcons.trash2), findsOneWidget);
    expectMinTapTarget(
      tester,
      find.ancestor(
        of: find.byIcon(AppIcons.trash2),
        matching: find.byType(AppBareIconButton),
      ),
    );
    await tester.tap(find.byIcon(AppIcons.trash2));
    expect(deleted, 1);
  });

  testWidgets('canDelete false draws the trash dimmed and takes no taps', (
    tester,
  ) async {
    var deleted = 0;
    await pumpBar(tester, onDelete: () => deleted++, canDelete: false);

    final button = tester.widget<AppBareIconButton>(
      find.ancestor(
        of: find.byIcon(AppIcons.trash2),
        matching: find.byType(AppBareIconButton),
      ),
    );
    expect(button.onPressed, isNull);
    await tester.tap(find.byIcon(AppIcons.trash2));
    expect(deleted, 0);
  });

  testWidgets('canDelete is ignored without onDelete: no trash', (
    tester,
  ) async {
    await pumpBar(tester, canDelete: false);
    expect(find.byIcon(AppIcons.trash2), findsNothing);
  });
}
