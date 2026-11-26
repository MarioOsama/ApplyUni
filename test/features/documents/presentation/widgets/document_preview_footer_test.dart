// The preview's bottom bar (D.15 – D.17; spec 007 US6, T057).
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_preview_footer.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/pump_app.dart';

const _line = 'Passport · JPG · 8 October 2026';

void main() {
  testWidgets('shows the line and Replace, which calls back', (tester) async {
    var replaced = 0;
    await tester.pumpApp(
      DocumentPreviewFooter(text: _line, onReplace: () => replaced++),
    );

    expect(find.text(_line), findsOneWidget);
    expect(find.text('Replace'), findsOneWidget);
    expectMinTapTarget(tester, find.byType(AppButton));
    await tester.tap(find.text('Replace'));
    expect(replaced, 1);
  });

  testWidgets('replaceEnabled false draws Replace disabled', (tester) async {
    var replaced = 0;
    await tester.pumpApp(
      DocumentPreviewFooter(
        text: _line,
        onReplace: () => replaced++,
        replaceEnabled: false,
      ),
    );

    expect(find.text('Replace'), findsOneWidget);
    expect(tester.widget<AppButton>(find.byType(AppButton)).onPressed, isNull);
    await tester.tap(find.text('Replace'));
    expect(replaced, 0);
  });

  testWidgets('without onReplace there is no button', (tester) async {
    await tester.pumpApp(const DocumentPreviewFooter(text: _line));
    expect(find.text(_line), findsOneWidget);
    expect(find.byType(AppButton), findsNothing);
  });

  testWidgets('a long line wraps at 360 x 640 @1.3 in both languages', (
    tester,
  ) async {
    for (final locale in ComponentLayout.locales) {
      await tester.pumpApp(
        DocumentPreviewFooter(
          text: '$_line · ${'long ' * 12}',
          onReplace: () {},
        ),
        locale: locale,
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );
      expectNoOverflow(tester);
    }
  });
}
