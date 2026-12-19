import 'dart:convert';

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/src/app_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/component_harness.dart';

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

void main() {
  // A valid 1 x 1 PNG.
  final pngBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAAC0lEQVR4nGP4DwQACfsD/fteaysA'
    'AAAASUVORK5CYII=',
  );

  setUp(() {
    // A decode cached by an earlier test would load synchronously and skip
    // the loading state.
    imageCache
      ..clear()
      ..clearLiveImages();
  });

  Future<void> pumpImage(
    WidgetTester tester,
    ImageProvider? image, {
    String? semanticLabel,
    BoxFit? fit,
  }) => pumpComponent(
    tester,
    (_) => AppImage(
      image: image,
      width: AppSizes.logoRow,
      height: AppSizes.logoRow,
      borderRadius: AppRadii.logoBorder,
      semanticLabel: semanticLabel,
      fit: fit ?? BoxFit.cover,
    ),
  );

  // Built after a pump: the tokens need ScreenUtil.
  Finder placeholder() => find.descendant(
    of: find.byType(AppImage),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration ==
              BoxDecoration(
                color: AppColors.ghost,
                border: Border.all(
                  color: AppColors.line,
                  width: AppStrokes.hairline,
                ),
                borderRadius: AppRadii.logoBorder,
              ),
    ),
  );

  Size logoSize() => Size.square(AppSizes.logoRow);

  testWidgets('null shows the placeholder at full size', (tester) async {
    await pumpImage(tester, null);

    expect(tester.getSize(find.byType(AppImage)), logoSize());
    expect(placeholder(), findsOneWidget);
    expect(tester.getSize(placeholder()), logoSize());
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('a failing image shows the placeholder, not an error', (
    tester,
  ) async {
    await pumpImage(tester, _FailingImage());
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(AppImage)), logoSize());
    expect(placeholder(), findsOneWidget);
    expect(tester.getSize(placeholder()), logoSize());
    expect(find.byIcon(Icons.broken_image), findsNothing);
    expect(find.byType(RawImage), findsNothing);
  });

  testWidgets('a loading image shows the placeholder, then the image', (
    tester,
  ) async {
    final image = MemoryImage(pngBytes);
    await pumpImage(tester, image);

    // The decode runs on the engine, outside the fake clock: still loading.
    expect(placeholder(), findsOneWidget);
    expect(tester.getSize(placeholder()), logoSize());

    await tester.runAsync(
      () => precacheImage(image, tester.element(find.byType(AppImage))),
    );
    await tester.pump();

    expect(placeholder(), findsNothing);
    final raw = tester.widget<RawImage>(find.byType(RawImage));
    expect(raw.image, isNotNull);
    expect(tester.getSize(find.byType(RawImage)), logoSize());
    expect(tester.getSize(find.byType(AppImage)), logoSize());
    expect(
      tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius,
      AppRadii.logoBorder,
    );
  });

  group('fit', () {
    testWidgets('defaults to cover, for photos', (tester) async {
      await tester.pumpWidget(
        AppImage(
          image: MemoryImage(pngBytes),
          width: 1,
          height: 1,
          borderRadius: BorderRadius.zero,
        ),
      );
      expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.cover);
    });

    testWidgets('passes contain through to the image, for logos', (
      tester,
    ) async {
      final image = MemoryImage(pngBytes);
      await pumpImage(tester, image, fit: BoxFit.contain);
      expect(tester.widget<Image>(find.byType(Image)).fit, BoxFit.contain);

      // Once loaded, the painted image carries it too.
      await tester.runAsync(
        () => precacheImage(image, tester.element(find.byType(AppImage))),
      );
      await tester.pump();
      expect(
        tester.widget<RawImage>(find.byType(RawImage)).fit,
        BoxFit.contain,
      );
    });
  });

  group('semantics', () {
    testWidgets('without a label it is left out (FR-044)', (tester) async {
      await pumpImage(tester, _FailingImage());
      await tester.pump();
      expect(find.semantics.byFlag(SemanticsFlag.isImage), findsNothing);

      // Loaded is the state where Flutter's own Image would add an
      // unlabelled image node.
      final image = MemoryImage(pngBytes);
      await pumpImage(tester, image);
      await tester.runAsync(
        () => precacheImage(image, tester.element(find.byType(AppImage))),
      );
      await tester.pump();
      expect(find.byType(RawImage), findsOneWidget);
      expect(find.semantics.byFlag(SemanticsFlag.isImage), findsNothing);
    });

    testWidgets('with a label it is an image in every state', (tester) async {
      const label = 'University logo';
      for (final image in <ImageProvider?>[null, _FailingImage()]) {
        await pumpImage(tester, image, semanticLabel: label);
        await tester.pump();

        expect(
          tester.getSemantics(find.byType(AppImage)),
          containsSemantics(label: label, isImage: true),
          reason: '$image',
        );
      }
    });
  });
}
