import 'package:apply_uni_app/features/applications/domain/entities/application_details.dart';
import 'package:equatable/equatable.dart';

/// What opening one application by id found (spec 007, research R3).
sealed class ApplicationLookup extends Equatable {
  const ApplicationLookup();

  @override
  List<Object?> get props => const [];
}

/// The application.
final class ApplicationFound extends ApplicationLookup {
  /// Creates an [ApplicationFound].
  const ApplicationFound(this.details);

  /// The application.
  final ApplicationDetails details;

  @override
  List<Object?> get props => [details];

  @override
  String toString() => 'ApplicationFound(id: ${details.summary.id})';
}

/// The server has no application with that id for this student (MA.7).
///
/// A missing id and another student's id look the same: the server answers
/// 404 for both.
final class ApplicationNotFound extends ApplicationLookup {
  /// Creates an [ApplicationNotFound].
  const ApplicationNotFound();

  @override
  String toString() => 'ApplicationNotFound()';
}
