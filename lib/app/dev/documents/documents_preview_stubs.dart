import 'dart:async';

import 'package:apply_uni_app/core/logging/app_logger.dart';
import 'package:apply_uni_app/core/logging/redactor.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/core/utils/screen_privacy.dart';
import 'package:logger/logger.dart';

/// A [ScreenPrivacy] that does nothing, for the My documents previews (spec
/// 007, T066): the preview must not flag the app's window or report a
/// recording that is not there.
final class DocumentsPreviewScreenPrivacy implements ScreenPrivacy {
  /// Creates the stub.
  const DocumentsPreviewScreenPrivacy();

  @override
  Future<void> enable() async {}

  @override
  Future<void> disable() async {}

  @override
  Stream<bool> get captured => const Stream<bool>.empty();
}

/// An [AppSettingsOpener] that always offers "Open Settings" and opens
/// nothing, so D.7 shows its three buttons on Android too (spec 007, T066).
final class DocumentsPreviewSettingsOpener extends AppSettingsOpener {
  /// Creates the stub, with a logger that prints nothing.
  DocumentsPreviewSettingsOpener()
    : super(
        logger: AppLogger(
          redactor: const Redactor(),
          output: _SilentOutput(),
        ),
      );

  @override
  Future<bool> canOpen() async => true;

  @override
  Future<void> open() async {}
}

final class _SilentOutput extends LogOutput {
  @override
  void output(OutputEvent event) {}
}
