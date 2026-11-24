import 'package:apply_uni_app/features/catalogue/domain/entities/level.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/comparison_text.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';

/// What a [ComparisonRow] compares.
enum ComparisonRowKind {
  /// The programme's name.
  programme,

  /// The yearly fee.
  fee,

  /// How long it lasts.
  duration,

  /// Its study level.
  level,

  /// Full-time, part-time…
  studyMode,

  /// The months it starts.
  intakes,

  /// Its scholarship; the table has this row only when some programme has
  /// one.
  scholarship,
}

/// One row of the comparison: a label and one printed value per programme.
@immutable
class ComparisonRow {
  /// Creates a row, working out [allMissing] and [allSame] from [values].
  ComparisonRow({
    required this.kind,
    required this.label,
    required List<String?> values,
  }) : values = List.unmodifiable(values),
       allMissing = values.every((value) => value == null),
       allSame = _sameForAll(values);

  /// What the row compares.
  final ComparisonRowKind kind;

  /// The row's label, in the app's language.
  final String label;

  /// The printed value of each programme, in the table's order; null when
  /// the catalogue has none (the view prints "Not listed").
  final List<String?> values;

  /// Whether no programme has a value.
  final bool allMissing;

  /// Whether every programme has a value and they are all equal once
  /// trimmed and case-folded: the view greys these values.
  final bool allSame;

  // A single column has nothing to be the same as.
  static bool _sameForAll(List<String?> values) {
    if (values.length < 2 || values.any((value) => value == null)) {
      return false;
    }
    final keys = values.map((value) => _key(value!)).toSet();
    return keys.length == 1;
  }

  // The printed values wear bidi isolates (U+2066 to U+2069); they don't
  // count as text.
  static String _key(String value) => String.fromCharCodes(
    value.runes.where((rune) => rune < 0x2066 || rune > 0x2069),
  ).trim().toLowerCase();
}

/// The comparison's rows for an ordered list of programmes (spec 006,
/// data-model §4.2, FR-027).
///
/// Rows come in the order programme, fee, duration, level, study mode,
/// intakes and, only when some programme has one, scholarship. The
/// programme row is not special: it hides with "only differences" when
/// every name is the same, like the others (C.2 draws it only because the
/// names differ).
class ComparisonTable {
  /// Builds the table for [programmes], printed in [l10n] and [locale].
  ///
  /// [levels] names the levels in the app's language; leave it empty until
  /// the catalogue overview has loaded, as P.1 does.
  ComparisonTable({
    required List<Programme> programmes,
    required AppLocalizations l10n,
    required Locale locale,
    List<Level> levels = const [],
    this.onlyDifferences = false,
  }) : rows = List.unmodifiable(
         _rows(programmes, l10n, locale, levels),
       );

  /// Whether rows with the same value for all are hidden.
  final bool onlyDifferences;

  /// Every row, hidden or not, in display order.
  final List<ComparisonRow> rows;

  /// The rows to draw: those with at least one value, and, with
  /// [onlyDifferences] on, those that are not the same for all.
  List<ComparisonRow> get visibleRows => [
    for (final row in rows)
      if (!row.allMissing && !(onlyDifferences && row.allSame)) row,
  ];

  static List<ComparisonRow> _rows(
    List<Programme> programmes,
    AppLocalizations l10n,
    Locale locale,
    List<Level> levels,
  ) {
    List<String?> values(String? Function(Programme) of) => [
      for (final programme in programmes) of(programme),
    ];
    return [
      ComparisonRow(
        kind: ComparisonRowKind.programme,
        label: l10n.compareRowProgramme,
        values: values(ComparisonText.name),
      ),
      ComparisonRow(
        kind: ComparisonRowKind.fee,
        label: l10n.compareRowFee,
        values: values(ComparisonText.fee),
      ),
      ComparisonRow(
        kind: ComparisonRowKind.duration,
        label: l10n.compareRowDuration,
        values: values((p) => ComparisonText.duration(l10n, p)),
      ),
      ComparisonRow(
        kind: ComparisonRowKind.level,
        label: l10n.compareRowLevel,
        values: values((p) => ComparisonText.level(p, locale, levels)),
      ),
      ComparisonRow(
        kind: ComparisonRowKind.studyMode,
        label: l10n.compareRowStudyMode,
        values: values(ComparisonText.studyMode),
      ),
      ComparisonRow(
        kind: ComparisonRowKind.intakes,
        label: l10n.compareRowIntakes,
        values: values(ComparisonText.intakes),
      ),
      if (programmes.any((programme) => programme.scholarship != null))
        ComparisonRow(
          kind: ComparisonRowKind.scholarship,
          label: l10n.compareRowScholarship,
          values: values((p) => ComparisonText.scholarship(l10n, p)),
        ),
    ];
  }
}
