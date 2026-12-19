import 'package:equatable/equatable.dart';

/// How much of an upload has been sent so far.
class UploadProgress extends Equatable {
  /// Creates an [UploadProgress]. [sent] must be ≥ 0.
  const UploadProgress({required this.sent, required this.total})
    : assert(sent >= 0, 'sent must be >= 0');

  /// Bytes sent so far. Always ≥ 0.
  final int sent;

  /// Total bytes to send, or -1 if unknown.
  final int total;

  /// `sent / total` when [total] is known and > 0, otherwise null.
  double? get fraction => total > 0 ? sent / total : null;

  @override
  List<Object?> get props => [sent, total];
}
