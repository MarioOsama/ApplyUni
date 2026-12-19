import 'package:apply_uni_app/core/error/failures.dart';
import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

/// A single action of the domain layer that completes once.
///
/// Blocs depend on use cases, never on repositories or datasources directly.
/// Expected errors come back as the left side of the `Either`; a use case
/// never throws them.
// A class, not a function type, so use cases can be registered in get_it
// and mocked with mocktail.
// ignore: one_member_abstracts
abstract interface class UseCase<T, P> {
  /// Runs the use case with [params].
  Future<Either<Failure, T>> call(P params);
}

/// A domain action that produces a stream of values over time.
// A class for the same reason as UseCase.
// ignore: one_member_abstracts
abstract interface class StreamUseCase<T, P> {
  /// Starts the use case with [params].
  Stream<T> call(P params);
}

/// The parameter type for use cases that take no input.
class NoParams extends Equatable {
  /// Creates a [NoParams].
  const NoParams();

  @override
  List<Object?> get props => const [];
}
