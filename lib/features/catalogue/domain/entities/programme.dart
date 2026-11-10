import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme_duration.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/scholarship.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:equatable/equatable.dart';

/// A programme in the catalogue (spec 005, data-model §1).
///
/// Text values are as sent, trimmed; blank ones are null, and the screens
/// leave them out (FR-003).
class Programme extends Equatable {
  /// Creates a [Programme].
  const Programme({
    required this.id,
    required this.name,
    required this.university,
    required this.level,
    required this.departmentId,
    required this.departmentName,
    this.duration,
    this.studyMode,
    this.intakes,
    this.fee,
    this.scholarship,
    this.description,
    this.imageUrl,
  });

  /// The catalogue id: what `/explore/programme/:id` carries.
  final int id;

  /// The name, trimmed.
  final String name;

  /// The university that offers it.
  final UniversityRef university;

  /// Its study level.
  final LevelRef level;

  /// Its department's id; presentation maps it to a field for the tag.
  final int departmentId;

  /// Its department's name, the tag's text when no field matches.
  final String departmentName;

  /// How long it lasts; null when missing or unusable ("5200").
  final ProgrammeDuration? duration;

  /// Full-time, part-time…, as sent.
  final String? studyMode;

  /// The months it starts, as sent (`intake`).
  final String? intakes;

  /// The yearly fee, as sent (`feePerYear`), such as "5800$".
  final String? fee;

  /// Its scholarship, or null.
  final Scholarship? scholarship;

  /// A description. The catalogue sends none today.
  final String? description;

  /// Its own image, resolved against the catalogue storage when relative.
  final Uri? imageUrl;

  @override
  List<Object?> get props => [
    id,
    name,
    university,
    level,
    departmentId,
    departmentName,
    duration,
    studyMode,
    intakes,
    fee,
    scholarship,
    description,
    imageUrl,
  ];
}
