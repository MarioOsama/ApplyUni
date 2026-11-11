import 'package:apply_uni_app/features/apply/domain/entities/past_application.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'past_application_model.freezed.dart';
part 'past_application_model.g.dart';

/// One record of `Application/mine`, written from the captured object
/// (`test/fixtures/api/apply/mine_one_200.json`, 2026-11-10; data-model
/// §2.6; research R8).
///
/// The ids come as strings (`"programId": "29"`, `"uniId": "1,5"`). The
/// name, phone and country code are personal data, read but never mapped.
@Freezed(toJson: false)
abstract class PastApplicationModel with _$PastApplicationModel {
  /// Creates a [PastApplicationModel].
  const factory PastApplicationModel({
    required String id,
    String? fullName,
    String? phone,
    String? countryCode,
    String? programId,
    String? programName,
    String? uniId,
    String? uniName,
  }) = _PastApplicationModel;

  const PastApplicationModel._();

  /// Parses one record.
  factory PastApplicationModel.fromJson(Map<String, dynamic> json) =>
      _$PastApplicationModelFromJson(json);

  /// The records in the envelope's `data`: one object (what the server
  /// sends today: one application per student) or a list (**PROVISIONAL**:
  /// the shape after the backend change, research R8). `null` is no
  /// record. Anything else throws a [FormatException], which the API
  /// client turns into a parse failure.
  static List<PastApplicationModel> listFromData(Object? data) =>
      switch (data) {
        null => const [],
        final Map<String, dynamic> one => [PastApplicationModel.fromJson(one)],
        final List<dynamic> many => [
          for (final item in many)
            if (item is Map<String, dynamic>)
              PastApplicationModel.fromJson(item)
            else
              throw const FormatException('Expected a JSON object'),
        ],
        _ => throw const FormatException('Expected an object or a list'),
      };

  /// The record as the domain reads it: [programId] parsed (null when
  /// missing or not a number), [programName] trimmed, and [uniId] split on
  /// commas, each part trimmed and parsed, bad parts dropped. [uniName] is
  /// not mapped: names can contain commas, so names come from the
  /// catalogue.
  PastApplication toEntity() => PastApplication(
    id: id,
    programmeId: int.tryParse(programId?.trim() ?? ''),
    programmeName: programName?.trim(),
    universityIds: [
      for (final part in (uniId ?? '').split(',')) ?int.tryParse(part.trim()),
    ],
  );

  // The name, phone, country code and university names are personal data
  // (FR-033): nothing but the id is printed.
  @override
  String toString() => 'PastApplicationModel(id: $id)';
}
