import 'package:apply_uni_app/features/catalogue/domain/entities/field.dart';

/// Merges the catalogue's departments into fields of study (spec 005,
/// research R5).
///
/// `/departments` lists one entry per university and department, so the
/// same name comes up to 8 times ("ACCOUNTING, BANKING, FINANCE" ×6). The
/// app keeps no list of its own: every distinct name is a field, typos
/// included (Maro, 2026-11-07).
abstract final class FieldGrouping {
  static final RegExp _spaces = RegExp(r'\s+');

  /// The fields of [departments], in the order each name first appears.
  ///
  /// - key: the name trimmed, inner spaces collapsed, lower-cased;
  /// - id: the smallest department id with that key;
  /// - display name: the first spelling that isn't all capitals, else the
  ///   first one in sentence case ("LAW" → "Law").
  static List<Field> group(List<({int id, String name})> departments) {
    final groups = <String, ({List<String> spellings, List<int> ids})>{};
    for (final department in departments) {
      final spelling = department.name.trim().replaceAll(_spaces, ' ');
      if (spelling.isEmpty) continue;
      final group = groups.putIfAbsent(
        spelling.toLowerCase(),
        () => (spellings: <String>[], ids: <int>[]),
      );
      group.spellings.add(spelling);
      group.ids.add(department.id);
    }
    return [
      for (final MapEntry(:key, value: group) in groups.entries)
        Field(
          id: group.ids.reduce((a, b) => a < b ? a : b),
          key: key,
          displayName: _displayName(group.spellings),
          departmentIds: List.unmodifiable(group.ids),
        ),
    ];
  }

  /// The field among [fields] that [departmentId] belongs to, or null.
  static Field? byAnyDepartmentId(List<Field> fields, int departmentId) {
    for (final field in fields) {
      if (field.departmentIds.contains(departmentId)) return field;
    }
    return null;
  }

  /// How a single department [name] reads as a field: trimmed, inner
  /// spaces collapsed, and in sentence case when it is all capitals
  /// ("ACCOUNTING, BANKING, FINANCE" → "Accounting, banking, finance").
  /// For a programme whose field isn't in the overview yet (P.1's tag).
  static String displayName(String name) =>
      _displayName([name.trim().replaceAll(_spaces, ' ')]);

  static String _displayName(List<String> spellings) {
    for (final spelling in spellings) {
      if (!_isAllCapitals(spelling)) return spelling;
    }
    final lower = spellings.first.toLowerCase();
    return lower[0].toUpperCase() + lower.substring(1);
  }

  // All capitals: it has letters, and upper-casing changes nothing.
  static bool _isAllCapitals(String text) =>
      text.toUpperCase() == text && text.toLowerCase() != text;
}
