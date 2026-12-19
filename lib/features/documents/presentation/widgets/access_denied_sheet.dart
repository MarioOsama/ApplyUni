import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/app_confirm_sheet.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:flutter/widgets.dart';

/// What the student chose on D.7.
enum AccessDeniedChoice {
  /// "Open Settings": go to the phone's Settings for this app.
  openSettings,

  /// "Choose a file instead": pick from Files, which needs no access.
  chooseFile,

  /// "Not now": close the sheet; nothing is uploaded.
  notNow,
}

/// Opens D.7, "Camera access is off" / "Photos access is off": the student
/// refused what the [source] needs, for the [type] slot.
///
/// "Open Settings" is offered only when [canOpenSettings] (iOS, R11); the
/// frame says "else the message alone". Returns the student's choice, or
/// null when the sheet is dismissed. [source] is never `files`, which needs
/// no access; it is treated as the photos variant.
Future<AccessDeniedChoice?> showAccessDeniedSheet(
  BuildContext context, {
  required PickSource source,
  required DocumentType type,
  required bool canOpenSettings,
}) async {
  final l10n = context.l10n;
  final passport = type == DocumentType.passport;
  final camera = source == PickSource.camera;
  final choice = await showAppConfirmChoiceSheet(
    context,
    icon: camera ? AppIcons.cameraOff : AppIcons.imageOff,
    title: camera ? l10n.documentsCameraOffTitle : l10n.documentsPhotosOffTitle,
    body: switch ((camera, passport)) {
      (true, true) => l10n.documentsCameraOffPassportBody,
      (true, false) => l10n.documentsCameraOffAttachmentBody,
      (false, true) => l10n.documentsPhotosOffPassportBody,
      (false, false) => l10n.documentsPhotosOffAttachmentBody,
    },
    // The sheet draws them top down: primary, outline, then text.
    confirmLabel: canOpenSettings ? l10n.documentsOpenSettings : null,
    cancelLabel: l10n.documentsChooseFileInstead,
    secondaryLabel: l10n.documentsNotNow,
  );
  return switch (choice) {
    AppConfirmChoice.confirm => AccessDeniedChoice.openSettings,
    AppConfirmChoice.cancel => AccessDeniedChoice.chooseFile,
    AppConfirmChoice.secondary => AccessDeniedChoice.notNow,
    null => null,
  };
}
