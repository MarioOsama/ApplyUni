import 'package:equatable/equatable.dart';

/// Names the upload job a use case acts on.
class UploadJobParams extends Equatable {
  /// Creates the params for the job [jobId].
  const UploadJobParams(this.jobId);

  /// The job's id (`UploadJob.id`), not a server file id.
  final int jobId;

  @override
  List<Object?> get props => [jobId];
}
