import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';

/// The real [UploadFlowCubit] with one addition for the previews (spec 007,
/// T066): [show] puts it in a state at once.
///
/// The upload flow reaches D.9, D.6 and D.7 only through sheets that the
/// student answers one after another, and a sheet answers the cubit when it
/// closes. Calling the cubit's own methods from a preview would stack the
/// next sheet on the one still open. [show] moves it straight to the state
/// an entry shows; every answer after that is the real cubit's.
final class DocumentsPreviewFlowCubit extends UploadFlowCubit {
  /// Creates the cubit, idle.
  DocumentsPreviewFlowCubit({
    required super.pickDocument,
    required super.startUpload,
    required super.discardPickedFile,
  });

  /// Moves the flow to [state], as if the student had got there.
  void show(UploadFlowState state) {
    if (!isClosed) emit(state);
  }
}
