import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/core/widgets/app_snackbar.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/access_denied_sheet.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_source_sheet.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/document_type_sheet.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/replace_document_sheet.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens the sheets of the upload flow as the [UploadFlowCubit] asks for
/// them (spec 007 US5): D.2 for the type, D.9 when the slot is filled, D.3
/// for the source, D.7 when camera or photos access is off, and a snackbar
/// when there is no connection.
///
/// It draws nothing of its own. Each sheet's answer goes back to the cubit,
/// which ignores an answer that no longer fits its state, so a sheet that
/// closes late does no harm. The file name shown in D.9 comes from the
/// [DocumentsCubit], which knows what each slot holds.
///
/// D.7's "Open Settings" goes through [settingsOpener], which the route
/// passes in so no widget reads the service locator.
class UploadFlowListener extends StatelessWidget {
  /// Creates the listener around [child].
  const UploadFlowListener({
    required this.settingsOpener,
    required this.child,
    super.key,
  });

  /// Takes the student to the phone's Settings from D.7.
  final AppSettingsOpener settingsOpener;

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      BlocListener<UploadFlowCubit, UploadFlowState>(
        listener: _onState,
        child: child,
      );

  void _onState(BuildContext context, UploadFlowState state) {
    final flow = context.read<UploadFlowCubit>();
    switch (state) {
      case UploadFlowTypePicker(:final disabled):
        // The slot's stored name is read when the type is chosen.
        final documents = context.read<DocumentsCubit>();
        unawaited(
          showDocumentTypeSheet(context, uploading: disabled).then(
            (type) => flow.typeChosen(
              type,
              currentName: type == null ? null : _storedName(documents, type),
            ),
          ),
        );
      case UploadFlowConfirmReplace(:final type, :final currentName):
        unawaited(
          showReplaceDocumentSheet(
            context,
            type: type,
            currentName: currentName,
          ).then(flow.replaceAnswered),
        );
      case UploadFlowSourcePicker(:final type):
        unawaited(
          showDocumentSourceSheet(
            context,
            type: type,
          ).then((source) => unawaited(flow.sourceChosen(source))),
        );
      case UploadFlowOffline():
        showAppSnackbar(
          context,
          message: context.l10n.offlineBanner,
          tone: AppSnackbarTone.neutral,
        );
      case UploadFlowAccessDenied(:final source, :final type):
        unawaited(_openAccessDenied(context, flow, source, type));
      case UploadFlowIdle() ||
          UploadFlowPicking() ||
          UploadFlowRejected() ||
          UploadFlowStarted():
        // D.6 is the page's; nothing else opens.
        break;
    }
  }

  // D.7. "Open Settings" is decided when the sheet opens, from what this
  // phone can do. Every way out but "Choose a file instead" returns the
  // flow to idle: nothing is retried, and coming back needs a new Upload.
  Future<void> _openAccessDenied(
    BuildContext context,
    UploadFlowCubit flow,
    PickSource source,
    DocumentType type,
  ) async {
    final canOpenSettings = await settingsOpener.canOpen();
    if (!context.mounted) return;
    final choice = await showAccessDeniedSheet(
      context,
      source: source,
      type: type,
      canOpenSettings: canOpenSettings,
    );
    switch (choice) {
      case AccessDeniedChoice.chooseFile:
        await flow.chooseFileInstead();
      case AccessDeniedChoice.openSettings:
        await settingsOpener.open();
        flow.accessDeniedClosed();
      case AccessDeniedChoice.notNow || null:
        flow.accessDeniedClosed();
    }
  }

  // The file now in the slot, for D.9 and for the camera name.
  String? _storedName(DocumentsCubit documents, DocumentType type) =>
      switch (documents.state) {
        DocumentsLoaded(:final status) => status.of(type)?.fileName,
        _ => null,
      };
}
