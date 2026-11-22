import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:json_annotation/json_annotation.dart';

part 'apply_request_model.g.dart';

/// The body of `POST /api/Application/apply` (spec 006, contracts/
/// apply-saved-api.md §2.1; research R16, R17), as captured on 2026-11-21 and
/// 2026-11-22 (`apply_success_200`, `apply_country_code_200`): `fullName`,
/// `phone`, `countryCode`, `departmentId` and one [ApplyRequestItemModel]
/// per university.
///
/// [countryCode] is in every body: the dev server accepts the alpha-2 code
/// in capitals since 2026-11-22 (it answered 400 "Unknown country code" for
/// every value before). The code also stays inside [phone].
@JsonSerializable(createFactory: false, explicitToJson: true)
class ApplyRequestModel {
  /// Creates an [ApplyRequestModel].
  const ApplyRequestModel({
    required this.fullName,
    required this.phone,
    required this.countryCode,
    required this.departmentId,
    required this.items,
  });

  /// Builds the body from [params].
  factory ApplyRequestModel.fromParams(ApplyParams params) => ApplyRequestModel(
    fullName: params.fullName.trim(),
    phone: params.phoneE164,
    countryCode: params.countryCode,
    departmentId: params.departmentId,
    items: [
      for (final item in params.items)
        ApplyRequestItemModel(
          programId: item.programmeId,
          universityId: item.universityId,
        ),
    ],
  );

  /// The full name, trimmed.
  final String fullName;

  /// The full international number, `+{code}{digits}`.
  final String phone;

  /// The student's country, alpha-2 in capitals (`EG`).
  final String countryCode;

  /// The department of the programme the student started from; the server
  /// checks every item against it (R16).
  final int departmentId;

  /// One entry per university, in the order picked.
  final List<ApplyRequestItemModel> items;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$ApplyRequestModelToJson(this);

  // The name, the phone and the country are personal data (FR-033).
  @override
  String toString() => 'ApplyRequestModel(items: ${items.length})';
}

/// One university in the send, with its own record of the programme
/// (programme ids are per university; research R16).
@JsonSerializable(createFactory: false)
class ApplyRequestItemModel {
  /// Creates an [ApplyRequestItemModel].
  const ApplyRequestItemModel({
    required this.programId,
    required this.universityId,
  });

  /// This university's programme record.
  final int programId;

  /// The university's catalogue id.
  final int universityId;

  /// The JSON object.
  Map<String, dynamic> toJson() => _$ApplyRequestItemModelToJson(this);
}
