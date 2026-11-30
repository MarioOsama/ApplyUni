import 'package:apply_uni_app/app/dev/documents/documents_preview_entry.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_flow_cubit.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_picker.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_repository.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_samples.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_stubs.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_uploads.dart';
import 'package:apply_uni_app/app/dev/preview_connectivity.dart';
import 'package:apply_uni_app/app/dev/recovery/recovery_preview_stubs.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/get_connectivity_status_usecase.dart';
import 'package:apply_uni_app/core/connectivity/watch_connectivity_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/check_returning_student_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/continue_as_guest_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/expire_session_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/sign_out_usecase.dart';
import 'package:apply_uni_app/features/auth/domain/usecases/watch_session_expiry_usecase.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/documents_status.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_failure.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/cancel_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/delete_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/discard_picked_file_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/dismiss_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_document_content_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/get_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/pick_document_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/retry_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/start_upload_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_documents_status_usecase.dart';
import 'package:apply_uni_app/features/documents/domain/usecases/watch_uploads_usecase.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/pdf_preview_view.dart';

/// The world of one My documents screens entry (spec 007, T066): its own
/// stub repository, upload store, picker and connectivity, and the real use
/// cases and cubits over them, never from get_it.
///
/// The student's own documents and uploads are never read or changed: the
/// entry starts from [DocumentsPreviewEntry]'s samples and what it seeds.
final class DocumentsPreviewKit {
  /// Creates the kit for [entry].
  DocumentsPreviewKit(this.entry)
    : connectivity = PreviewConnectivity(offline: entry.offline),
      repository = DocumentsPreviewRepository(
        initial: _statusOf(entry.holds),
        read: entry.read,
        content: entry.content,
        delete: entry.delete,
      ),
      uploads = DocumentsPreviewUploads(_jobsOf(entry.jobs));

  /// The viewer of a PDF's pages. The dev app draws it with pdfx; tests
  /// replace it, since pdfx needs a platform renderer a test doesn't have.
  static PdfPreviewBuilder pdfBuilder = pdfxPreviewBuilder;

  /// The entry the kit is for.
  final DocumentsPreviewEntry entry;

  /// The entry's phone connection; `goOffline` drops it.
  final PreviewConnectivity connectivity;

  /// The entry's documents.
  final DocumentsPreviewRepository repository;

  /// The entry's upload store.
  final DocumentsPreviewUploads uploads;

  late final GetConnectivityStatusUseCase _getConnectivity =
      GetConnectivityStatusUseCase(connectivity);
  late final WatchConnectivityUseCase _watchConnectivity =
      // No debounce: a timer pending when a test ends would fail it.
      WatchConnectivityUseCase(connectivity, debounce: Duration.zero);

  /// What the entry's pick gives, in place of the phone's picker.
  late final DocumentsPreviewPicker picker = DocumentsPreviewPicker(
    entry.pick,
  );

  static DocumentsStatus _statusOf(DocumentsPreviewHolds holds) =>
      switch (holds) {
        DocumentsPreviewHolds.both => DocumentsPreviewSamples.status(
          passport: DocumentsPreviewSamples.passport,
          attachment: DocumentsPreviewSamples.attachment,
        ),
        DocumentsPreviewHolds.several => DocumentsPreviewSamples.status(
          passport: DocumentsPreviewSamples.passport,
          files: DocumentsPreviewSamples.attachments(3),
        ),
        DocumentsPreviewHolds.ten => DocumentsPreviewSamples.status(
          passport: DocumentsPreviewSamples.passport,
          files: DocumentsPreviewSamples.attachments(
            DocumentsStatus.defaultMaxAttachments,
          ),
        ),
        DocumentsPreviewHolds.attachments => DocumentsPreviewSamples.status(
          files: DocumentsPreviewSamples.attachments(3),
        ),
        DocumentsPreviewHolds.passport => DocumentsPreviewSamples.status(
          passport: DocumentsPreviewSamples.passport,
        ),
        DocumentsPreviewHolds.attachment => DocumentsPreviewSamples.status(
          attachment: DocumentsPreviewSamples.attachment,
        ),
        DocumentsPreviewHolds.none => DocumentsPreviewSamples.status(),
        DocumentsPreviewHolds.longNames => DocumentsPreviewSamples.status(
          passport: DocumentsPreviewSamples.longNamePassport,
          attachment: DocumentsPreviewSamples.longNameAttachment,
        ),
        DocumentsPreviewHolds.textAttachment => DocumentsPreviewSamples.status(
          passport: DocumentsPreviewSamples.passport,
          attachment: DocumentsPreviewSamples.textAttachment,
        ),
      };

  static List<UploadJob> _jobsOf(DocumentsPreviewJobs jobs) {
    const passport = DocumentType.passport;
    const attachment = DocumentType.attachment;
    const passportName = DocumentsPreviewSamples.uploadingName;
    const attachmentName = DocumentsPreviewSamples.attachmentUploadingName;
    return switch (jobs) {
      DocumentsPreviewJobs.none => const [],
      DocumentsPreviewJobs.uploading || DocumentsPreviewJobs.replacing => [
        DocumentsPreviewUploads.uploading(passport, passportName),
      ],
      DocumentsPreviewJobs.preparing => [
        DocumentsPreviewUploads.preparing(attachment, attachmentName),
      ],
      DocumentsPreviewJobs.failedNetworkAndTimeout => [
        DocumentsPreviewUploads.failed(
          passport,
          passportName,
          UploadFailure.network,
        ),
        DocumentsPreviewUploads.failed(
          attachment,
          attachmentName,
          UploadFailure.timeout,
        ),
      ],
      DocumentsPreviewJobs.failedTooLargeAndServer => [
        DocumentsPreviewUploads.failed(
          passport,
          passportName,
          UploadFailure.tooLarge,
        ),
        DocumentsPreviewUploads.failed(
          attachment,
          attachmentName,
          UploadFailure.server,
        ),
      ],
      DocumentsPreviewJobs.attachmentsRunning => [
        // Ids 1 and 2 are the seeds' defaults for the passport and the
        // attachment; these are two attachments, so they take 2 and 3.
        DocumentsPreviewUploads.uploading(
          attachment,
          attachmentName,
          id: 2,
        ),
        DocumentsPreviewUploads.uploading(
          attachment,
          DocumentsPreviewSamples.secondAttachmentUploadingName,
          id: 3,
        ),
      ],
      DocumentsPreviewJobs.failedAttachmentLimit => [
        DocumentsPreviewUploads.failed(
          attachment,
          attachmentName,
          UploadFailure.attachmentLimit,
        ),
      ],
    };
  }

  /// The banner's connectivity cubit, which hears [connectivity].
  ConnectivityCubit connectivityCubit() =>
      ConnectivityCubit(watchConnectivity: _watchConnectivity);

  /// The entry's own session, so Sign out on Profile's page (D.14) never
  /// touches the app's.
  AuthBloc authBloc() {
    final auth = PreviewAuthRepository();
    final preferences = PreviewPreferencesRepository();
    return AuthBloc(
      initial: const AuthState.authenticated(student: previewStudent),
      watchSessionExpiry: WatchSessionExpiryUseCase(auth),
      expireSession: ExpireSessionUseCase(auth, preferences),
      checkReturningStudent: CheckReturningStudentUseCase(auth),
      signOut: SignOutUseCase(auth, preferences),
      continueAsGuest: ContinueAsGuestUseCase(preferences),
    );
  }

  /// My documents' cubit; the route calls `load` on it.
  DocumentsCubit documentsCubit() => DocumentsCubit(
    getStatus: GetDocumentsStatusUseCase(repository),
    watchStatus: WatchDocumentsStatusUseCase(repository),
    watchUploads: WatchUploadsUseCase(uploads),
    retryUpload: RetryUploadUseCase(uploads),
    cancelUpload: CancelUploadUseCase(uploads),
    dismissUpload: DismissUploadUseCase(uploads),
    deleteDocument: DeleteDocumentUseCase(repository),
    watchConnectivity: _watchConnectivity,
    getConnectivity: _getConnectivity,
  );

  /// The upload flow's cubit, which can also be put in a state at once.
  DocumentsPreviewFlowCubit flowCubit() => DocumentsPreviewFlowCubit(
    pickDocument: PickDocumentUseCase(
      picker: picker,
      documents: repository,
      uploads: uploads,
    ),
    startUpload: StartUploadUseCase(uploads),
    discardPickedFile: DiscardPickedFileUseCase(picker),
  );

  /// A document's preview cubit; the route calls `open` on it.
  DocumentPreviewCubit previewCubit() => DocumentPreviewCubit(
    getStatus: GetDocumentsStatusUseCase(repository),
    getContent: GetDocumentContentUseCase(repository),
    deleteDocument: DeleteDocumentUseCase(repository),
    getConnectivity: _getConnectivity,
    screenPrivacy: const DocumentsPreviewScreenPrivacy(),
  );

  /// Profile's row cubit and the preview's slot summary; the row loads it.
  DocumentsSummaryCubit summaryCubit() => DocumentsSummaryCubit(
    getStatus: GetDocumentsStatusUseCase(repository),
    watchStatus: WatchDocumentsStatusUseCase(repository),
  );

  /// Ends the entry's streams.
  Future<void> close() async {
    await connectivity.close();
    await repository.close();
    await uploads.close();
  }
}
