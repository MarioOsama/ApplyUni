import 'package:equatable/equatable.dart';

/// An application the student already sent, as far as the checks need it
/// (spec 006, data-model §2.6; research R16): one send, with one item per
/// university.
class PastApplication extends Equatable {
  /// Creates a [PastApplication].
  PastApplication({required this.id, required List<PastApplicationItem> items})
    : items = List.unmodifiable(items);

  /// The server's id for the application.
  final int id;

  /// The universities it went to, each with that university's programme.
  final List<PastApplicationItem> items;

  @override
  List<Object?> get props => [id, items];
}

/// One university of a [PastApplication].
class PastApplicationItem extends Equatable {
  /// Creates a [PastApplicationItem].
  const PastApplicationItem({
    required this.programmeId,
    required this.programmeName,
    required this.universityId,
  });

  /// The programme record at [universityId].
  final int programmeId;

  /// The programme's name, trimmed; null when the server sent none.
  final String? programmeName;

  /// The university's catalogue id.
  final int universityId;

  @override
  List<Object?> get props => [programmeId, programmeName, universityId];
}
