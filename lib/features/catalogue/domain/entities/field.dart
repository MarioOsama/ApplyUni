import 'package:equatable/equatable.dart';

/// A field of study: every catalogue department with the same name, merged
/// (spec 005, data-model §1, research R5).
class Field extends Equatable {
  /// Creates a [Field].
  const Field({
    required this.id,
    required this.key,
    required this.displayName,
    required this.departmentIds,
  });

  /// The smallest department id in the group: stable while the catalogue
  /// keeps that entry, and what `/explore/field/:fieldId` carries.
  final int id;

  /// The name trimmed, inner spaces collapsed and lower-cased: the group's
  /// identity.
  final String key;

  /// The first spelling that isn't all capitals, else the first in
  /// sentence case. Typos are kept.
  final String displayName;

  /// Every department id with this [key], in catalogue order.
  final List<int> departmentIds;

  @override
  List<Object?> get props => [id, key, displayName, departmentIds];
}
