import 'package:equatable/equatable.dart';

/// One university in an application, with that university's own record of
/// the programme (spec 006, data-model §2.4; research R16: programme ids are
/// per university).
class ApplyItem extends Equatable {
  /// Creates an [ApplyItem].
  const ApplyItem({required this.programmeId, required this.universityId});

  /// The programme record at [universityId].
  final int programmeId;

  /// The university's catalogue id.
  final int universityId;

  @override
  List<Object?> get props => [programmeId, universityId];
}
