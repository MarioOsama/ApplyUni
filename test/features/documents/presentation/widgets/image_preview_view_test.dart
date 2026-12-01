// The image of the preview (D.15; spec 007 US6, FR-022, T057).
import 'dart:convert';
import 'dart:typed_data';

import 'package:apply_uni_app/features/documents/presentation/widgets/image_preview_view.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/pump_app.dart';

// A 1 x 1 PNG.
final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA'
  '60e6kgAAAABJRU5ErkJggg==',
);

void main() {
  setUp(() => imageCache.clear());

  testWidgets('the decoded picture leaves the image cache with the view', (
    tester,
  ) async {
    await tester.pumpApp(
      ImagePreviewView(bytes: _png, label: 'Preview', onUnreadable: () {}),
      settle: false,
    );
    expect(imageCache.containsKey(MemoryImage(_png)), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();

    expect(imageCache.containsKey(MemoryImage(_png)), isFalse);
    expect(imageCache.currentSize, 0);
  });

  testWidgets('announces the label as an image', (tester) async {
    await tester.pumpApp(
      ImagePreviewView(bytes: _png, label: 'Preview of x', onUnreadable: () {}),
      settle: false,
    );
    expect(find.bySemanticsLabel('Preview of x'), findsOneWidget);
  });
}
