import 'package:apply_uni_app/core/utils/digits.dart';
import 'package:apply_uni_app/features/notifications/domain/notification_age.dart';
import 'package:apply_uni_app/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// The short time a notification row prints for [age]: "Now", "5m", "3h",
/// "12 Oct" or "12 Oct 2025" in English and "الآن", "5 د", "3 س",
/// "12 أكتوبر" or "12 أكتوبر 2025" in Arabic (spec 008 R4).
///
/// [locale] is the language code of the active locale; `intl` must have its
/// date data loaded (the app's localization delegates do it). Digits are
/// Western in both languages: the Arabic date data writes Arabic-Indic
/// digits, so the date is folded back with `westernDigits` (CLAUDE.md §9).
String formatNotificationTime(
  NotificationAge age,
  AppLocalizations l10n,
  String locale,
) => switch (age) {
  AgeNow() => l10n.notificationsTimeNow,
  AgeMinutes(:final minutes) => l10n.notificationsTimeMinutes(minutes),
  AgeHours(:final hours) => l10n.notificationsTimeHours(hours),
  AgeDate(:final date, :final withYear) => westernDigits(
    DateFormat(withYear ? 'd MMM y' : 'd MMM', locale).format(date),
  ),
};
