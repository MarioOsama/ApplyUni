import 'package:apply_uni_app/features/catalogue/data/catalogue_image_url.dart';
import 'package:apply_uni_app/features/catalogue/data/models/id_name_model.dart';
import 'package:apply_uni_app/features/catalogue/data/models/model_values.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/scholarship.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/university_ref.dart';
import 'package:apply_uni_app/features/catalogue/domain/services/programme_duration_parser.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'programme_model.freezed.dart';
part 'programme_model.g.dart';

/// A programme: `GET programs/{id}`'s `data` and each item of a
/// `GET programs` page (captured 2026-11-07, `program_by_id_*.json` and
/// `programs_*.json`).
@Freezed(toJson: false)
abstract class ProgrammeModel with _$ProgrammeModel {
  /// Creates a [ProgrammeModel].
  ///
  /// [feePerYearUsd] is parsed so the shape is checked, but the app prints
  /// [feePerYear] as sent. [scholarshipPercentage] was never filled, so its
  /// type isn't known: it is read as anything (plan, unconfirmed fields).
  const factory ProgrammeModel({
    required int id,
    required String name,
    required IdNameModel university,
    required IdNameModel degree,
    required IdNameModel department,
    String? imageUrl,
    String? description,
    String? duration,
    String? studyMode,
    String? intake,
    String? feePerYear,
    num? feePerYearUsd,
    Object? scholarshipPercentage,
    String? scholarshipFeePerYear,
  }) = _ProgrammeModel;

  const ProgrammeModel._();

  /// Parses one programme object.
  factory ProgrammeModel.fromJson(Map<String, dynamic> json) =>
      _$ProgrammeModelFromJson(json);

  /// The programme: text trimmed and blank → null, the duration read by
  /// `ProgrammeDurationParser`, the image resolved, and a scholarship when
  /// either of its values is usable.
  Programme toEntity() {
    final scholarshipText = trimmedOrNull(scholarshipFeePerYear);
    final percentage = _percentage(scholarshipPercentage);
    return Programme(
      id: id,
      name: name.trim(),
      university: UniversityRef(
        id: university.id,
        name: university.name.trim(),
      ),
      level: LevelRef(id: degree.id, name: degree.name.trim()),
      departmentId: department.id,
      departmentName: department.name.trim(),
      duration: ProgrammeDurationParser.parse(duration),
      studyMode: trimmedOrNull(studyMode),
      intakes: trimmedOrNull(intake),
      fee: trimmedOrNull(feePerYear),
      scholarship: scholarshipText == null && percentage == null
          ? null
          : Scholarship(text: scholarshipText, percentage: percentage),
      description: trimmedOrNull(description),
      imageUrl: CatalogueImageUrl.resolve(imageUrl),
    );
  }

  // A number, or a string that is only a number; anything else ("30%", an
  // object) counts as missing until a real value confirms the type.
  static num? _percentage(Object? raw) => switch (raw) {
    final num value => value,
    final String text => num.tryParse(text.trim()),
    _ => null,
  };
}
