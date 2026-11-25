// D.6, the rejection banner (spec 007, T044) against the page test
// standard (tasks.md, PTS).
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_banner.dart';
import 'package:apply_uni_app/features/documents/domain/entities/file_rejection.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/file_rejected_banner.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/component_harness.dart';

/// 120 characters, no spaces, nowhere to break (PTS).
final String _longName = '${'x' * 116}.pdf';

final List<ComponentLayout> _smallest = [
  for (final locale in ComponentLayout.locales)
    ComponentLayout(
      locale: locale,
      size: ComponentLayout.smallSize,
      textScale: ComponentLayout.largeTextScale,
    ),
];

AppLocalizations _l10n(ComponentLayout layout) =>
    lookupAppLocalizations(layout.locale);

void main() {
  testWidgets('unsupported type: its title and body, in danger tone', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => const FileRejectedBanner(
        rejection: UnsupportedType(),
        name: 'scan.heic',
      ),
      layouts: _smallest,
      (layout) {
        final l10n = _l10n(layout);
        expectNoOverflow(tester);
        expect(find.text(l10n.documentsRejectedTypeTitle), findsOneWidget);
        expect(find.text(l10n.documentsRejectedTypeBody), findsOneWidget);
        expect(find.byIcon(AppIcons.circleAlert), findsOneWidget);
        // The name belongs to the too-big wording only.
        expect(find.textContaining('scan.heic'), findsNothing);
      },
    );
  });

  testWidgets('unusable: its title and body', (tester) async {
    await forEachLayout(
      tester,
      (context) => const FileRejectedBanner(
        rejection: Unusable(),
        name: 'broken.pdf',
      ),
      layouts: _smallest,
      (layout) {
        final l10n = _l10n(layout);
        expectNoOverflow(tester);
        expect(find.text(l10n.documentsRejectedUnusableTitle), findsOneWidget);
        expect(find.text(l10n.documentsRejectedUnusableBody), findsOneWidget);
        expect(find.textContaining('broken.pdf'), findsNothing);
      },
    );
  });

  testWidgets('too big: names the file and its size, left to right, Western '
      'digits', (tester) async {
    await forEachLayout(
      tester,
      (context) => const FileRejectedBanner(
        rejection: TooBig(15 * 1024 * 1024 + 1),
        name: 'scan-2.pdf',
      ),
      layouts: _smallest,
      (layout) {
        final l10n = _l10n(layout);
        expectNoOverflow(tester);
        expect(find.text(l10n.documentsRejectedBigTitle), findsOneWidget);
        expect(
          find.text(
            l10n.documentsRejectedBigBody(ltr('scan-2.pdf'), ltr('15.1 MB')),
          ),
          findsOneWidget,
        );
      },
    );
  });

  testWidgets('too big: a 120-character name does not overflow', (
    tester,
  ) async {
    await forEachLayout(
      tester,
      (context) => FileRejectedBanner(
        rejection: const TooBig(8 * 1024 * 1024 + 1),
        name: _longName,
      ),
      layouts: _smallest,
      (layout) {
        expectNoOverflow(tester);
        expect(find.textContaining(_longName), findsOneWidget);
        expect(find.textContaining('8.1 MB'), findsOneWidget);
      },
    );
  });

  testWidgets('it is the danger banner, read as one item', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpComponent(
      tester,
      (context) => const FileRejectedBanner(
        rejection: TooBig(8 * 1024 * 1024),
        name: 'scan-2.pdf',
      ),
    );
    expect(find.byType(AppBanner), findsOneWidget);
    final l10n = lookupAppLocalizations(const Locale('en'));
    expect(
      find.bySemanticsLabel(RegExp(l10n.documentsRejectedBigTitle)),
      findsOneWidget,
    );
    semantics.dispose();
  });
}
