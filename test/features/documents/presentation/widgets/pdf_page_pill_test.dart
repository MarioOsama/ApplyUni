// The page pill of a PDF preview (D.16; spec 007 US6, T057).
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/pdf_page_pill.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';
import '../../../../helpers/pump_app.dart';

void main() {
  for (final locale in ComponentLayout.locales) {
    testWidgets('reads "3 / 12" left to right in ${locale.languageCode}', (
      tester,
    ) async {
      await tester.pumpApp(
        const PdfPagePill(page: 3, pages: 12),
        locale: locale,
        size: ComponentLayout.smallSize,
        textScale: ComponentLayout.largeTextScale,
      );

      final text = tester.widget<Text>(find.text(ltr('3 / 12')));
      expect(text.textDirection, TextDirection.ltr);
      expectNoOverflow(tester);
      // A screen reader hears "3 / 12", with no isolate marks, and it is not
      // a control.
      expect(find.bySemanticsLabel('3 / 12'), findsOneWidget);
    });
  }
}
