import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:equatable/equatable.dart';

/// What looking a programme up by id found (spec 005, research R10).
sealed class ProgrammeLookup extends Equatable {
  const ProgrammeLookup();

  @override
  List<Object?> get props => const [];
}

/// The programme, with its university when the list has it.
final class ProgrammeFound extends ProgrammeLookup {
  /// Creates a [ProgrammeFound].
  const ProgrammeFound(this.programme, this.university);

  /// The programme.
  final Programme programme;

  /// Its university from the list, or null when it isn't listed: the
  /// header is then name-only, with no link (FR-003).
  final University? university;

  @override
  List<Object?> get props => [programme, university];
}

/// The catalogue has no programme with that id (a 400 from
/// `programs/{id}`), so the screen shows "We can't find this programme".
final class ProgrammeNotFound extends ProgrammeLookup {
  /// Creates a [ProgrammeNotFound].
  const ProgrammeNotFound();
}
