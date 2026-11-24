import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university.dart';
import 'package:equatable/equatable.dart';

/// One university offering the selection's programme: a row of Pick
/// universities (AP.3; spec 006, data-model §2.1).
class Offering extends Equatable {
  /// Creates an [Offering].
  const Offering({
    required this.universityId,
    required this.universityName,
    required this.programme,
    required this.isListed,
    this.logoUrl,
    this.location,
  });

  /// [programme] at its university: [university] from the list, or null
  /// when the list doesn't have it (or couldn't be read), which leaves the
  /// row with the programme's own university name and no logo or country.
  factory Offering.of(Programme programme, University? university) => Offering(
    universityId: programme.university.id,
    universityName: university?.name ?? programme.university.name,
    logoUrl: university?.logoUrl,
    location: university?.country,
    programme: programme,
    isListed: university != null,
  );

  /// The university's catalogue id: an offering's identity in a selection.
  final int universityId;

  /// The name from the universities list, else the programme's own
  /// `university.name`.
  final String universityName;

  /// The university's logo; null for universities missing from the list.
  final Uri? logoUrl;

  /// The university's country, from the list; null when unknown.
  final String? location;

  /// This university's record of the programme: the first one with a fee,
  /// else the first (FR-003a). It is what the application names.
  final Programme programme;

  /// Whether the universities list has this university (spec 005's
  /// university 37 isn't).
  final bool isListed;

  @override
  List<Object?> get props => [
    universityId,
    universityName,
    logoUrl,
    location,
    programme,
    isListed,
  ];
}
