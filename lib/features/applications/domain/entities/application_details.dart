import 'package:apply_uni_app/features/applications/domain/entities/application_summary.dart';
import 'package:equatable/equatable.dart';

/// One application opened on its own page (MA.2; spec 007, data-model §1.1).
///
/// It holds the summary only: the reply carries no name or phone of its own,
/// so "Your details" is not shown.
class ApplicationDetails extends Equatable {
  /// Creates [ApplicationDetails].
  const ApplicationDetails({required this.summary});

  /// The application, as the list shows it.
  final ApplicationSummary summary;

  @override
  List<Object?> get props => [summary];

  // The summary's own toString already holds ids and a count only.
  @override
  String toString() => 'ApplicationDetails(summary: $summary)';
}
