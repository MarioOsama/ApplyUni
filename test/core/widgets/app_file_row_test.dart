import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/app_bare_icon_button.dart';
import 'package:apply_uni_app/core/widgets/app_file_row.dart';
import 'package:apply_uni_app/core/widgets/app_list_card.dart';
import 'package:apply_uni_app/core/widgets/src/file_row_retry_pill.dart';
import 'package:apply_uni_app/core/widgets/src/interactive_surface.dart';
import 'package:apply_uni_app/l10n/app_localizations_ar.dart';
import 'package:apply_uni_app/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';

const _name = 'high-school-transcript.pdf';

/// 120 characters, no spaces, nowhere to break (PTS).
final String _longName = '${'x' * 116}.pdf';

/// The layouts the long-name checks run at: the smallest phone at 1.3, in
/// both languages (PTS).
final List<ComponentLayout> _smallest = [
  for (final locale in ComponentLayout.locales)
    ComponentLayout(
      locale: locale,
      size: ComponentLayout.smallSize,
      textScale: ComponentLayout.largeTextScale,
    ),
];

Finder _button(IconData icon) => find.byWidgetPredicate(
  (widget) => widget is AppBareIconButton && widget.icon == icon,
);

/// The row's icon: the first Icon of a kind, found by glyph.
Finder _glyph(IconData icon) => find.byIcon(icon);

AppFileRow _stored(
  BuildContext context, {
  String name = _name,
  AppFileKind kind = AppFileKind.pdf,
  String? meta = 'PDF · 8 October 2026',
  VoidCallback? onTap,
  VoidCallback? onDelete,
  bool withLabel = true,
}) => AppFileRow.stored(
  name: name,
  kind: kind,
  meta: meta,
  onTap: onTap,
  onDelete: onDelete,
  deleteLabel: withLabel ? context.l10n.documentsDeleteLabel(name) : null,
);

AppFileRow _uploading(
  BuildContext context, {
  String name = _name,
  double? progress = 0.42,
  VoidCallback? onCancel,
  String progressLabel = '42%',
}) => AppFileRow.uploading(
  name: name,
  kind: AppFileKind.pdf,
  progress: progress,
  progressLabel: progressLabel,
  onCancel: onCancel ?? () {},
  cancelLabel: context.l10n.documentsCancelUploadLabel(name),
);

AppFileRow _failed(
  BuildContext context, {
  String name = _name,
  String message = 'Upload failed. Check your connection.',
  double? progress,
  VoidCallback? onRetry,
  VoidCallback? onDismiss,
  String? retryText = 'Retry',
}) => AppFileRow.failed(
  name: name,
  kind: AppFileKind.pdf,
  message: message,
  progress: progress,
  onRetry: onRetry ?? () {},
  retryLabel: context.l10n.documentsRetryLabel(name),
  retryText: retryText,
  onDismiss: onDismiss ?? () {},
  dismissLabel: context.l10n.documentsCloseFailedLabel(name),
);

bool _rtl(WidgetTester tester) =>
    Directionality.of(tester.element(find.byType(AppFileRow))) ==
    TextDirection.rtl;

void main() {
  group('stored', () {
    testWidgets('shows the name, the meta line and the trash, in both '
        'languages, with nothing overflowing', (tester) async {
      await forEachLayout(
        tester,
        (context) => _stored(context, onTap: () {}, onDelete: () {}),
        (_) {
          expectNoOverflow(tester);
          expect(find.text(ltr(_name)), findsOneWidget);
          expect(find.text('PDF · 8 October 2026'), findsOneWidget);
          expect(_button(AppIcons.trash2), findsOneWidget);
        },
      );
    });

    testWidgets('the icon follows the kind: document, image, generic', (
      tester,
    ) async {
      for (final (kind, icon) in [
        (AppFileKind.pdf, AppIcons.fileText),
        (AppFileKind.image, AppIcons.image),
        (AppFileKind.unknown, AppIcons.file),
      ]) {
        await pumpComponent(
          tester,
          (context) => _stored(context, kind: kind, onDelete: () {}),
        );
        expect(_glyph(icon), findsOneWidget, reason: kind.name);
        for (final other in [
          AppIcons.fileText,
          AppIcons.image,
          AppIcons.file,
        ]) {
          if (other != icon) {
            expect(_glyph(other), findsNothing, reason: kind.name);
          }
        }
      }
    });

    testWidgets('a missing meta line shows no empty label', (tester) async {
      await pumpComponent(tester, (context) => _stored(context, meta: null));
      expect(find.byType(Text), findsOneWidget);
    });

    testWidgets('the name is a one-line left-to-right isolate that '
        'ellipsises', (tester) async {
      await forEachLayout(
        tester,
        (context) => _stored(context, name: _longName, onDelete: () {}),
        (_) {
          expectNoOverflow(tester);
          final name = tester.widget<Text>(find.text(ltr(_longName)));
          expect(name.maxLines, 1);
          expect(name.overflow, TextOverflow.ellipsis);
        },
      );
    });

    testWidgets('a tap on the row calls onTap once, the trash calls '
        'onDelete once and not onTap', (tester) async {
      var taps = 0;
      var deletes = 0;
      await pumpComponent(
        tester,
        (context) =>
            _stored(context, onTap: () => taps++, onDelete: () => deletes++),
      );
      await tester.tap(find.text(ltr(_name)));
      expect((taps, deletes), (1, 0));
      await tester.tap(_button(AppIcons.trash2));
      expect((taps, deletes), (1, 1));
    });

    testWidgets('without onTap the row is plain content', (tester) async {
      await pumpComponent(
        tester,
        (context) => _stored(context, onDelete: () {}),
      );
      expect(
        find.descendant(
          of: find.byType(AppFileRow),
          matching: find.byType(InteractiveSurface),
        ),
        findsNothing,
      );
    });

    testWidgets('a deleteLabel with no onDelete draws the trash dimmed: a '
        'tap does nothing and it is announced as disabled', (tester) async {
      final semantics = tester.ensureSemantics();
      var taps = 0;
      await forEachLayout(
        tester,
        (context) => _stored(context, onTap: () => taps++),
        (_) {
          expect(_button(AppIcons.trash2), findsOneWidget);
          expect(
            tester.getSemantics(_button(AppIcons.trash2)),
            containsSemantics(
              isButton: true,
              hasEnabledState: true,
              isEnabled: false,
              hasTapAction: false,
            ),
          );
        },
      );
      await pumpComponent(
        tester,
        (context) => _stored(context, onTap: () => taps++),
      );
      await tester.tap(_button(AppIcons.trash2), warnIfMissed: false);
      expect(taps, 0, reason: 'the disabled trash must not reach the row');
      semantics.dispose();
    });

    testWidgets('no deleteLabel means no trash at all', (tester) async {
      await pumpComponent(
        tester,
        (context) => _stored(context, withLabel: false, onTap: () {}),
      );
      expect(_button(AppIcons.trash2), findsNothing);
    });

    testWidgets('the trash is announced by its label, in both languages', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await forEachLayout(
        tester,
        (context) => _stored(context, onDelete: () {}),
        (_) {
          expectLocalizedLabel(
            tester,
            _button(AppIcons.trash2),
            en: AppLocalizationsEn().documentsDeleteLabel(_name),
            ar: AppLocalizationsAr().documentsDeleteLabel(_name),
          );
          expect(
            tester.getSemantics(_button(AppIcons.trash2)),
            containsSemantics(
              isButton: true,
              hasEnabledState: true,
              isEnabled: true,
              hasTapAction: true,
            ),
          );
        },
      );
      semantics.dispose();
    });

    testWidgets('the row reads as one item: name and meta, tappable', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpComponent(
        tester,
        (context) => _stored(context, onTap: () {}, onDelete: () {}),
      );
      final node = tester.getSemantics(
        find.descendant(
          of: find.byType(AppFileRow),
          matching: find.byType(InteractiveSurface),
        ),
      );
      expect(node.label, contains(_name));
      expect(node.label, contains('PDF · 8 October 2026'));
      expect(node, containsSemantics(hasTapAction: true));
      semantics.dispose();
    });

    testWidgets("a semanticLabel leads the tappable row's announcement", (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpComponent(
        tester,
        (context) => AppFileRow.stored(
          name: _name,
          kind: AppFileKind.pdf,
          onTap: () {},
          semanticLabel: 'Open $_name',
        ),
      );
      final node = tester.getSemantics(
        find.descendant(
          of: find.byType(AppFileRow),
          matching: find.byType(InteractiveSurface),
        ),
      );
      expect(node.label, startsWith('Open $_name'));
      expect(node, containsSemantics(hasTapAction: true));
      semantics.dispose();
    });

    testWidgets('the trash is a 48 x 48 target at every size and scale', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (context) => _stored(context, onDelete: () {}),
        (_) => expectMinTapTarget(tester, _button(AppIcons.trash2)),
      );
    });
  });

  group('uploading', () {
    testWidgets('shows the name, a bar at the progress and the label, with '
        'nothing overflowing', (tester) async {
      await forEachLayout(
        tester,
        (context) => _uploading(context, progressLabel: 'Uploading… 42%'),
        (_) {
          expectNoOverflow(tester);
          expect(find.text(ltr(_name)), findsOneWidget);
          expect(find.text('Uploading… 42%'), findsOneWidget);
          final bar = tester.widget<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator),
          );
          expect(bar.value, 0.42);
          expect(bar.minHeight, AppSizes.progressSegment);
          expect(bar.color, AppColors.raspberry);
          expect(bar.backgroundColor, AppColors.line);
        },
      );
    });

    testWidgets('a null progress is an indeterminate bar', (tester) async {
      await forEachLayout(
        tester,
        (context) => _uploading(context, progress: null),
        animated: true,
        (_) {
          expectNoOverflow(tester);
          final bar = tester.widget<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator),
          );
          expect(bar.value, isNull);
        },
      );
    });

    testWidgets('a progress past the ends is kept inside 0 to 1', (
      tester,
    ) async {
      for (final (given, drawn) in [(1.7, 1.0), (-0.2, 0.0)]) {
        await pumpComponent(
          tester,
          (context) => _uploading(context, progress: given),
        );
        expect(
          tester
              .widget<LinearProgressIndicator>(
                find.byType(LinearProgressIndicator),
              )
              .value,
          drawn,
        );
      }
    });

    testWidgets('cancel calls onCancel once; it is a 48 x 48 target named '
        'by its label', (tester) async {
      final semantics = tester.ensureSemantics();
      var cancels = 0;
      await forEachLayout(
        tester,
        (context) => _uploading(context, onCancel: () => cancels++),
        (_) {
          expectMinTapTarget(tester, _button(AppIcons.x));
          expectLocalizedLabel(
            tester,
            _button(AppIcons.x),
            en: AppLocalizationsEn().documentsCancelUploadLabel(_name),
            ar: AppLocalizationsAr().documentsCancelUploadLabel(_name),
          );
        },
      );
      await pumpComponent(
        tester,
        (context) => _uploading(context, onCancel: () => cancels++),
      );
      await tester.tap(_button(AppIcons.x));
      expect(cancels, 1);
      semantics.dispose();
    });

    testWidgets('a semanticLabel is announced instead of the name and the '
        'progress label; cancel keeps its own label', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpComponent(
        tester,
        (context) => AppFileRow.uploading(
          name: _name,
          kind: AppFileKind.pdf,
          progress: 0.42,
          progressLabel: 'Uploading… 42%',
          onCancel: () {},
          cancelLabel: 'Cancel $_name',
          semanticLabel: 'Uploading $_name, 42 percent',
        ),
      );
      expect(find.bySemanticsLabel('Uploading $_name, 42 percent'), findsOne);
      // The visible texts are no longer announced on their own.
      expect(find.bySemanticsLabel(RegExp('^Uploading… 42%')), findsNothing);
      expect(find.bySemanticsLabel(ltr(_name)), findsNothing);
      expect(find.bySemanticsLabel('Cancel $_name'), findsOne);
      // The texts are still drawn.
      expect(find.text('Uploading… 42%'), findsOneWidget);
      expect(find.text(ltr(_name)), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('without a semanticLabel the visible texts are announced', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpComponent(
        tester,
        (context) => _uploading(context, progressLabel: 'Uploading… 42%'),
      );
      expect(find.bySemanticsLabel(RegExp('Uploading… 42%')), findsOne);
      semantics.dispose();
    });

    testWidgets('a semanticLabel keeps the layout clean in en and ar', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (context) => AppFileRow.uploading(
          name: _longName,
          kind: AppFileKind.pdf,
          progress: 0.5,
          progressLabel: '50%',
          onCancel: () {},
          cancelLabel: context.l10n.documentsCancelUploadLabel(_longName),
          semanticLabel: context.l10n.documentsUploadingLabel(_longName, 50),
        ),
        layouts: _smallest,
        (_) {
          expectNoOverflow(tester);
          expectMinTapTarget(tester, _button(AppIcons.x));
        },
      );
    });

    testWidgets('a 120-character name does not overflow', (tester) async {
      await forEachLayout(
        tester,
        (context) => _uploading(context, name: _longName),
        layouts: _smallest,
        (_) => expectNoOverflow(tester),
      );
    });
  });

  group('failed', () {
    testWidgets('shows the message and Retry on the danger tone, with '
        'nothing overflowing', (tester) async {
      await forEachLayout(
        tester,
        _failed,
        (_) {
          expectNoOverflow(tester);
          expect(find.text('Upload failed. Check your connection.'), findsOne);
          expect(find.text('Retry'), findsOneWidget);
          final tone = tester.widget<DecoratedBox>(
            find
                .descendant(
                  of: find.byType(AppFileRow),
                  matching: find.byType(DecoratedBox),
                )
                .first,
          );
          expect(
            (tone.decoration as ShapeDecoration).color,
            tester.element(find.byType(AppFileRow)).appColors.errorSurface,
          );
          // No known progress: no bar.
          expect(find.byType(LinearProgressIndicator), findsNothing);
        },
      );
    });

    testWidgets('a known progress draws the Raspberry Deep bar', (
      tester,
    ) async {
      await pumpComponent(tester, (context) => _failed(context, progress: 0.6));
      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, 0.6);
      expect(bar.color, AppColors.raspberryDeep);
    });

    testWidgets('without retryText the pill shows the retry label', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (context) => _failed(context, retryText: null),
      );
      expect(
        find.text(AppLocalizationsEn().documentsRetryLabel(_name)),
        findsOne,
      );
    });

    testWidgets('without onRetry or a retry label the row has the close '
        'button only (a failure trying again cannot fix)', (tester) async {
      var dismisses = 0;
      await forEachLayout(
        tester,
        (context) => AppFileRow.failed(
          name: _name,
          kind: AppFileKind.pdf,
          message: 'You already have 10 attachments.',
          onDismiss: () => dismisses++,
          dismissLabel: context.l10n.documentsCloseFailedLabel(_name),
        ),
        (_) async {
          expectNoOverflow(tester);
          expect(find.text('You already have 10 attachments.'), findsOne);
          expect(find.byType(FileRowRetryPill), findsNothing);
          expect(_button(AppIcons.x), findsOneWidget);
          await tester.tap(_button(AppIcons.x));
          expect(dismisses, 1);
          dismisses = 0;
        },
      );
    });

    testWidgets('a retry callback without its label draws no pill either', (
      tester,
    ) async {
      await pumpComponent(
        tester,
        (context) => AppFileRow.failed(
          name: _name,
          kind: AppFileKind.pdf,
          message: 'Upload failed.',
          onRetry: () {},
          onDismiss: () {},
          dismissLabel: context.l10n.documentsCloseFailedLabel(_name),
        ),
      );
      expect(find.byType(FileRowRetryPill), findsNothing);
    });

    testWidgets('retry and close each call their callback once', (
      tester,
    ) async {
      var retries = 0;
      var dismisses = 0;
      await pumpComponent(
        tester,
        (context) => _failed(
          context,
          onRetry: () => retries++,
          onDismiss: () => dismisses++,
        ),
      );
      await tester.tap(find.byType(FileRowRetryPill));
      expect((retries, dismisses), (1, 0));
      await tester.tap(_button(AppIcons.x));
      expect((retries, dismisses), (1, 1));
    });

    testWidgets('retry and close are 48 x 48 targets named by their '
        'labels, in both languages', (tester) async {
      final semantics = tester.ensureSemantics();
      await forEachLayout(
        tester,
        _failed,
        (_) {
          expectMinTapTarget(tester, _button(AppIcons.x));
          expectMinTapTarget(
            tester,
            find.descendant(
              of: find.byType(FileRowRetryPill),
              matching: find.byType(InteractiveSurface),
            ),
          );
          expectLocalizedLabel(
            tester,
            _button(AppIcons.x),
            en: AppLocalizationsEn().documentsCloseFailedLabel(_name),
            ar: AppLocalizationsAr().documentsCloseFailedLabel(_name),
          );
          // The pill's own label, not "Retry" and not both.
          expectLocalizedLabel(
            tester,
            find.byType(FileRowRetryPill),
            en: AppLocalizationsEn().documentsRetryLabel(_name),
            ar: AppLocalizationsAr().documentsRetryLabel(_name),
          );
        },
      );
      semantics.dispose();
    });

    testWidgets('a 120-character name and a long message do not overflow', (
      tester,
    ) async {
      await forEachLayout(
        tester,
        (context) => _failed(
          context,
          name: _longName,
          message: context.l10n.documentsFailedServer,
          progress: 0.6,
        ),
        layouts: _smallest,
        (_) => expectNoOverflow(tester),
      );
    });
  });

  group('layout', () {
    testWidgets('the icon sits at the start and the trash at the end, '
        'mirrored in Arabic', (tester) async {
      await forEachLayout(
        tester,
        (context) => _stored(context, onDelete: () {}),
        (_) {
          final row = tester.getRect(find.byType(AppFileRow));
          final icon = tester.getRect(_glyph(AppIcons.fileText));
          final trash = tester.getRect(_button(AppIcons.trash2));
          if (_rtl(tester)) {
            expect(icon.center.dx, greaterThan(row.center.dx));
            expect(trash.center.dx, lessThan(row.center.dx));
          } else {
            expect(icon.center.dx, lessThan(row.center.dx));
            expect(trash.center.dx, greaterThan(row.center.dx));
          }
        },
      );
    });

    testWidgets('the name keeps its left-to-right text in Arabic, at the '
        'start edge', (tester) async {
      await pumpComponent(
        tester,
        (context) => _stored(context, onDelete: () {}),
        locale: const Locale('ar'),
      );
      final name = tester.getRect(find.text(ltr(_name)));
      final row = tester.getRect(find.byType(AppFileRow));
      // The start edge of an RTL row is its right.
      expect(name.right, lessThan(row.right));
      expect(name.center.dx, greaterThan(row.center.dx));
    });

    testWidgets('in a card, later rows get the hairline and the first '
        'does not', (tester) async {
      await forEachLayout(
        tester,
        (context) => AppListCard(
          rows: [
            _stored(context, onDelete: () {}),
            _uploading(context),
            _failed(context),
          ],
        ),
        (_) {
          expectNoOverflow(tester);
          final hairlines = find.byWidgetPredicate(
            (widget) =>
                widget is Container &&
                widget.color == AppColors.line &&
                widget.constraints?.maxHeight == AppStrokes.hairline,
          );
          expect(hairlines, findsNWidgets(2));
        },
      );
    });

    testWidgets('copyWith keeps the state and replaces the divider', (
      tester,
    ) async {
      late AppFileRow copy;
      await pumpComponent(
        tester,
        (context) => copy = _failed(context).copyWith(divider: true),
      );
      expect(copy.divider, isTrue);
      expect(find.text('Retry'), findsOneWidget);
    });
  });
}
