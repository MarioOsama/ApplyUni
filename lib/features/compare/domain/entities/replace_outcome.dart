import 'package:equatable/equatable.dart';

/// How replacing the comparison with the picks went (F.2).
class ReplaceOutcome extends Equatable {
  /// Creates a [ReplaceOutcome].
  const ReplaceOutcome({required this.count, required this.goneNames});

  /// How many programmes the comparison holds now. Compare shows C.6 under
  /// two, so the caller opens it whatever this is.
  final int count;

  /// The names of the picks the catalogue no longer has, in pick order:
  /// the caller shows `leftCatalogueNotice` for them (FR-034).
  final List<String> goneNames;

  @override
  List<Object?> get props => [count, goneNames];
}
