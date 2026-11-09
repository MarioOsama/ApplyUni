import 'package:equatable/equatable.dart';

/// A university in the catalogue (spec 005, data-model §1).
///
/// Every optional value is null when the catalogue doesn't send it, and the
/// screens then leave its line or tile out (FR-003).
class University extends Equatable {
  /// Creates a [University].
  const University({
    required this.id,
    required this.name,
    this.slug,
    this.category,
    this.country,
    this.location,
    this.programmeCount,
    this.studentCount,
    this.feeFrom,
    this.logoUrl,
    this.photoUrl,
    this.description,
  });

  /// The catalogue id: the identity, and what `/explore/university/:id`
  /// carries.
  final int id;

  /// The name as sent, trimmed. Often mixed-script ("جامعة APU").
  final String name;

  /// Kept, not shown: a later share link may use it.
  final String? slug;

  /// Kept, not shown (filtering by category is out of scope).
  final String? category;

  /// The country, for U.4's "{n} universities in {country}" line.
  final String? country;

  /// Where it is, shown as sent.
  final String? location;

  /// How many programmes it lists (`programsCount`).
  final int? programmeCount;

  /// How many students it has (`studentsCount`).
  final int? studentCount;

  /// Its lowest yearly fee, formatted once without a trailing `.0`
  /// (7000.0 → "7000").
  final String? feeFrom;

  /// Its logo, resolved against the catalogue storage when relative.
  final Uri? logoUrl;

  /// Its photo (`imageUrl`), resolved the same way.
  final Uri? photoUrl;

  /// A description. The API sends none today; the slot waits for one.
  final String? description;

  @override
  List<Object?> get props => [
    id,
    name,
    slug,
    category,
    country,
    location,
    programmeCount,
    studentCount,
    feeFrom,
    logoUrl,
    photoUrl,
    description,
  ];
}
