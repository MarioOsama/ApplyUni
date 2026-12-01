import 'package:apply_uni_app/features/applications/domain/entities/applied_university.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'application_item_model.freezed.dart';
part 'application_item_model.g.dart';

/// One item of an application in `GET Application/mine`: the programme sent
/// to one university (spec 007 data-model §1.2;
/// `test/fixtures/api/applications/mine_*.json`, 2026-11-25).
///
/// Only the two ids are always sent; the names and the logo may be null.
@Freezed(toJson: false)
abstract class ApplicationItemModel with _$ApplicationItemModel {
  /// Creates an [ApplicationItemModel].
  const factory ApplicationItemModel({
    required int programId,
    required int universityId,
    String? programName,
    String? universityName,
    String? universityLogoUrl,
  }) = _ApplicationItemModel;

  const ApplicationItemModel._();

  /// Parses one item.
  factory ApplicationItemModel.fromJson(Map<String, dynamic> json) =>
      _$ApplicationItemModelFromJson(json);

  /// The university the application went to; a blank name or logo is null,
  /// so a screen never shows an empty label.
  AppliedUniversity toEntity() => AppliedUniversity(
    universityId: universityId,
    programmeId: programId,
    programmeName: _clean(programName),
    universityName: _clean(universityName),
    logoUrl: _clean(universityLogoUrl),
  );

  // The names and the logo address are the student's application details
  // (FR-030).
  @override
  String toString() =>
      'ApplicationItemModel(programId: $programId, '
      'universityId: $universityId)';
}

String? _clean(String? text) {
  final trimmed = text?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}
