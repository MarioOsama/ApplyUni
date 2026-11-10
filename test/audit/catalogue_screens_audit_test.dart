/// The catalogue screens' audit (spec 005, T068), as 003's auth audit.
///
/// Every catalogue screen and sheet ([catalogueScreens]) in `en` and `ar`, at
/// 360 × 640 and 440 × 956, text scale 1.0 and 1.3, with the keyboard
/// closed and open (a 300 inset), must build with no overflow. The case
/// 002's small-screen sweep already runs, text scale 1.3 with the keyboard
/// closed (also under bold text), is left to it: the catalogue screens
/// are in its list.
///
/// Tap targets and labels are checked here at 360 × 640 × 1.3, scrolled
/// through, and by 002's tap-target audit at the design size, which lists
/// the catalogue screens too. Contrast is 002's `contrast_test.dart`, which
/// lists the catalogue's colour pairs.
library;

import 'package:flutter_test/flutter_test.dart';

import '../helpers/component_harness.dart';
import 'audit_screens.dart';
import 'catalogue_audit_screens.dart';
import 'tap_target_scan.dart';

/// The keyboard height of the page test standard (tasks.md, PTS 1).
const double _keyboard = 300;

void main() {
  setUp(() {
    registerAuditServices();
    registerCatalogueAuditServices();
  });
  tearDown(() async {
    await unregisterCatalogueAuditServices();
    await unregisterAuditServices();
  });

  test('covers every catalogue screen and sheet', () {
    expect(catalogueScreens, hasLength(37));
  });

  for (final screen in catalogueScreens) {
    for (final size in const [
      ComponentLayout.smallSize,
      ComponentLayout.largeSize,
    ]) {
      for (final locale in ComponentLayout.locales) {
        for (final (textScale, keyboard) in const [
          (1.0, false),
          (1.0, true),
          (ComponentLayout.largeTextScale, true),
        ]) {
          testWidgets(
            '${screen.name} @ ${size.width.toInt()}x${size.height.toInt()} '
            'x$textScale, ${locale.languageCode}'
            '${keyboard ? ', keyboard' : ''}: no overflow',
            (tester) async {
              if (keyboard) {
                tester.view.viewInsets = const FakeViewPadding(
                  bottom: _keyboard,
                );
                addTearDown(tester.view.resetViewInsets);
              }
              await screen.open(tester, (
                size: size,
                textScale: textScale,
                locale: locale,
              ));
              expectNoOverflow(tester, reason: screen.name);
            },
          );
        }
      }
    }

    for (final locale in ComponentLayout.locales) {
      testWidgets(
        '${screen.name} (${locale.languageCode}) @ 360x640 x1.3: tap '
        'targets and labels, scrolled through',
        (tester) async {
          final semantics = tester.ensureSemantics();
          try {
            await screen.open(tester, (
              size: ComponentLayout.smallSize,
              textScale: ComponentLayout.largeTextScale,
              locale: locale,
            ));
            expect(tester.takeException(), isNull);
            // The forms scroll text fields part out of sight, which the
            // size guideline misreads; the strict scan measures the size.
            await auditTapTargets(
              tester,
              expectControls: true,
              sizeGuideline: false,
            );
          } finally {
            semantics.dispose();
          }
        },
      );
    }
  }
}
