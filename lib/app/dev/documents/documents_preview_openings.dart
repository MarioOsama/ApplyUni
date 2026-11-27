import 'dart:async';

import 'package:apply_uni_app/app/dev/documents/documents_preview_entry.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_flow_cubit.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_kit.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_result.dart';
import 'package:apply_uni_app/features/documents/domain/entities/pick_source.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';
import 'package:flutter/widgets.dart';

/// What a My documents list entry does by itself once its list has loaded
/// (spec 007, T066), so the state Maro reviews is on screen.
///
/// The sheets open through the page's own listener, for the state the flow
/// is put in; a sheet opened before the list is drawn would be missed.
Future<void> runDocumentsListOpening({
  required DocumentsPreviewEntry entry,
  required DocumentsPreviewKit kit,
  required DocumentsCubit documents,
  required DocumentsPreviewFlowCubit flow,
}) async {
  if (entry.opening == DocumentsPreviewOpening.none) return;
  if (documents.state is DocumentsLoading) {
    await documents.stream.firstWhere((state) => state is! DocumentsLoading);
  }
  // One more frame, so the page is drawn before a sheet opens over it.
  await WidgetsBinding.instance.endOfFrame;
  if (documents.isClosed) return;
  switch (entry.opening) {
    case DocumentsPreviewOpening.none:
      break;
    case DocumentsPreviewOpening.typeSheet:
      flow.begin(runningUploads(documents.state));
    case DocumentsPreviewOpening.sourcePassport:
      flow.skipReplace(DocumentType.passport);
    case DocumentsPreviewOpening.sourceAttachment:
      flow.skipReplace(DocumentType.attachment);
    case DocumentsPreviewOpening.replacePassport:
      _confirmReplace(documents, flow, DocumentType.passport);
    case DocumentsPreviewOpening.replaceAttachment:
      _confirmReplace(documents, flow, DocumentType.attachment);
    case DocumentsPreviewOpening.rejected:
      final picked = await kit.picker.pick(
        PickSource.files,
        DocumentType.passport,
      );
      if (picked case Rejected(:final rejection, :final name)) {
        flow.show(
          UploadFlowState.rejected(rejection: rejection, name: name),
        );
      }
    case DocumentsPreviewOpening.deniedCamera:
      flow.show(
        const UploadFlowState.accessDenied(
          source: PickSource.camera,
          type: DocumentType.passport,
        ),
      );
    case DocumentsPreviewOpening.deniedPhotos:
      flow.show(
        const UploadFlowState.accessDenied(
          source: PickSource.photos,
          type: DocumentType.passport,
        ),
      );
    case DocumentsPreviewOpening.goOffline:
      kit.connectivity.goOffline();
    case DocumentsPreviewOpening.deleting:
      unawaited(documents.delete(DocumentType.passport));
  }
}

/// What a preview entry does by itself once its file has loaded: only the
/// delete that never ends, so the trash and Replace show disabled.
Future<void> runDocumentsPreviewOpening({
  required DocumentsPreviewEntry entry,
  required DocumentPreviewCubit preview,
}) async {
  if (entry.opening != DocumentsPreviewOpening.deleting) return;
  if (preview.state is DocumentPreviewOpening) {
    await preview.stream.firstWhere(
      (state) => state is! DocumentPreviewOpening,
    );
  }
  await WidgetsBinding.instance.endOfFrame;
  if (!preview.isClosed) unawaited(preview.delete());
}

// D.9 for [type], naming the file now in the slot, as D.2's answer would.
void _confirmReplace(
  DocumentsCubit documents,
  DocumentsPreviewFlowCubit flow,
  DocumentType type,
) {
  final name = switch (documents.state) {
    DocumentsLoaded(:final status) => status.of(type)?.fileName,
    _ => null,
  };
  if (name == null) return;
  flow.show(UploadFlowState.confirmReplace(type: type, currentName: name));
}

/// The types with a file going up, which D.2 disables: a failed or
/// cancelled job isn't one, since a new pick replaces it. The same rule as
/// `DocumentsRoutes`, which keeps its own private.
Set<DocumentType> runningUploads(DocumentsState documents) => {
  if (documents is DocumentsLoaded)
    for (final MapEntry(:key, :value) in documents.uploads.entries)
      if (value.state is! UploadJobFailed && value.state is! UploadJobCancelled)
        key,
};
