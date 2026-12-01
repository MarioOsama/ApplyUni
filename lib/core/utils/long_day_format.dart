import 'package:apply_uni_app/core/utils/digits.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:intl/intl.dart';

/// [day] as the long date the application screens draw: "12 October 2026"
/// in English, "12 أكتوبر 2026" in Arabic (spec 007, MA.1 and MA.2).
///
/// The day, the month's name and the year come from `intl` for [locale].
/// The digits are Western (0–9) in both languages: the Arabic data that
/// Flutter's localizations load writes Arabic-Indic digits, so they are
/// folded back with `westernDigits` (CLAUDE.md §9). Only the calendar day is
/// shown: the time of day is ignored.
String formatLongDay(DateTime day, Locale locale) =>
    westernDigits(DateFormat('d MMMM y', locale.toString()).format(day));
