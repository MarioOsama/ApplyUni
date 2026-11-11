import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:json_annotation/json_annotation.dart';

part 'apply_request_model.g.dart';

/// The body of `POST /api/Application/apply` (spec 006, contracts/
/// apply-saved-api.md §2.1), as captured on 2026-11-10
/// (`apply_app_body_200`, research R1): exactly these five keys.
///
/// There is **no `countryCode` key**: any send carrying it answers 500, so
/// the code goes inside [phone] (research R2; Maro, 2026-11-10).
/// [programId] and [programName] are always sent: the dev server keeps old
/// values for fields left out (research R7).
@JsonSerializable(createFactory: false, includeIfNull: true)
class ApplyRequestModel {
  /// Creates an [ApplyRequestModel].
  const ApplyRequestModel({
    required this.fullName,
    required this.phone,
    required this.programId,
    required this.programName,
    required this.universityIds,
  });

  /// Builds the body from [params].
  factory ApplyRequestModel.fromParams(ApplyParams params) => ApplyRequestModel(
    fullName: params.fullName.trim(),
    phone: params.phoneE164,
    programId: params.programmeId.toString(),
    programName: params.programmeName,
    universityIds: params.universityIds,
  );

  /// The full name, trimmed.
  final String fullName;

  /// The full international number, `+{code}{digits}`.
  final String phone;

  /// The programme record's id, as a string (the server's type).
  final String programId;

  /// The programme record's name.
  final String programName;

  /// The picked universities, in the order picked.
  final List<int> universityIds;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$ApplyRequestModelToJson(this);

  // The name and the phone are personal data (FR-033).
  @override
  String toString() => 'ApplyRequestModel(…)';
}
