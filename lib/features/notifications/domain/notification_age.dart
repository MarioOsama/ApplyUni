import 'package:equatable/equatable.dart';

/// How long ago a notification was sent, as the unit the row prints (spec 008
/// R4). Turning it into text is the presentation layer's job.
sealed class NotificationAge extends Equatable {
  const NotificationAge();

  @override
  List<Object?> get props => const [];
}

/// Less than a minute ago, or in the future.
final class AgeNow extends NotificationAge {
  /// Creates an [AgeNow].
  const AgeNow();
}

/// [minutes] whole minutes ago, from 1 to 59.
final class AgeMinutes extends NotificationAge {
  /// Creates an [AgeMinutes].
  const AgeMinutes(this.minutes);

  /// Whole minutes since it was sent.
  final int minutes;

  @override
  List<Object?> get props => [minutes];
}

/// [hours] whole hours ago, from 1 to 23.
final class AgeHours extends NotificationAge {
  /// Creates an [AgeHours].
  const AgeHours(this.hours);

  /// Whole hours since it was sent.
  final int hours;

  @override
  List<Object?> get props => [hours];
}

/// A day or more ago: the row prints the date.
final class AgeDate extends NotificationAge {
  /// Creates an [AgeDate].
  const AgeDate(this.date, {required this.withYear});

  /// The day it was sent.
  final DateTime date;

  /// Whether the year is printed: true when it isn't this year.
  final bool withYear;

  @override
  List<Object?> get props => [date, withYear];
}

/// The age of a notification sent at [sentAt], seen at [now].
NotificationAge ageOf(DateTime sentAt, DateTime now) {
  final elapsed = now.difference(sentAt);
  if (elapsed < const Duration(minutes: 1)) return const AgeNow();
  if (elapsed < const Duration(hours: 1)) return AgeMinutes(elapsed.inMinutes);
  if (elapsed < const Duration(hours: 24)) return AgeHours(elapsed.inHours);
  return AgeDate(sentAt, withYear: sentAt.year != now.year);
}
