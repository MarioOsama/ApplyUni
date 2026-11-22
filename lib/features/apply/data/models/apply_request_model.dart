import 'package:apply_uni_app/features/apply/domain/entities/apply_params.dart';
import 'package:json_annotation/json_annotation.dart';

part 'apply_request_model.g.dart';

/// The body of `POST /api/Application/apply` (spec 006, contracts/
/// apply-saved-api.md §2.1; research R16), as captured on 2026-11-21
/// (`apply_success_200`): `fullName`, `phone`, `departmentId` and one
/// [ApplyRequestItemModel] per university.
///
/// There is **no `countryCode` key at all**, not even a null: every value
/// the server was given answered 400 "Unknown country code", and
/// `Dropdowns/Countries` is empty, so the code goes inside [phone] (R16;
/// Maro, 2026-11-21).
@JsonSerializable(createFactory: false, explicitToJson: true)
class ApplyRequestModel {
  /// Creates an [ApplyRequestModel].
  const ApplyRequestModel({
    required this.fullName,
    required this.phone,
    required this.departmentId,
    required this.items,
  });

  /// Builds the body from [params].
  factory ApplyRequestModel.fromParams(ApplyParams params) => ApplyRequestModel(
    fullName: params.fullName.trim(),
    phone: params.phoneE164,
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

  /// The department of the programme the student started from; the server
  /// checks every item against it (R16).
  final int departmentId;

  /// One entry per university, in the order picked.
  final List<ApplyRequestItemModel> items;

  /// The JSON body.
  Map<String, dynamic> toJson() => _$ApplyRequestModelToJson(this);

  // The name and the phone are personal data (FR-033).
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
