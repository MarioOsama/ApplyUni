import 'package:apply_uni_app/features/apply/domain/entities/apply_item.dart';
import 'package:equatable/equatable.dart';

/// One application, ready to send (spec 006 FR-014, data-model §2.4;
/// research R16).
///
/// It holds personal data: [toString] names no value (FR-033).
class ApplyParams extends Equatable {
  /// Creates an [ApplyParams].
  ApplyParams({
    required this.fullName,
    required this.phoneE164,
    required this.departmentId,
    required this.countryCode,
    required List<ApplyItem> items,
  }) : items = List.unmodifiable(items);

  /// The full name, trimmed.
  final String fullName;

  /// The full international number with its country code, such as
  /// `+201012345678`: the code goes inside the phone.
  final String phoneE164;

  /// The student's country, alpha-2 in capitals (`EG`): the draft's
  /// effective country. Always sent as `countryCode` (research R17).
  final String countryCode;

  /// The department of the selection's subject programme; the server checks
  /// every item against it (contracts §2.1).
  final int departmentId;

  /// One entry per picked university, in the order picked.
  final List<ApplyItem> items;

  @override
  List<Object?> get props => [
    fullName,
    phoneE164,
    departmentId,
    countryCode,
    items,
  ];

  @override
  String toString() =>
      'ApplyParams(departmentId: $departmentId, items: ${items.length})';
}
