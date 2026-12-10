import 'package:apply_uni_app/core/config/app_contacts.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/phone_rules.dart';
import 'package:equatable/equatable.dart';

/// One heading of the WhatsApp or Call sheet with the points under it
/// (spec 009, ST.9 and ST.10).
class ReachUsGroup extends Equatable {
  /// Creates a group titled [label] holding [points].
  const ReachUsGroup({required this.label, required this.points});

  /// The heading: a country's name, or "Main office".
  final String label;

  /// The points of the group, in the order `AppContacts` lists them.
  final List<ContactPoint> points;

  @override
  List<Object?> get props => [label, points];
}

/// Splits [points] into the sheet's groups (FR-054): the main line stands
/// alone under [mainOfficeLabel], and every other point goes under its
/// country's name from [countryName], so a second number in a country is
/// another row of the same group.
///
/// Groups keep the order in which `AppContacts` first lists them; the main
/// line is also a United Arab Emirates number, which is why it is keyed
/// apart from that country's office.
List<ReachUsGroup> groupContactPoints(
  List<ContactPoint> points, {
  required String mainOfficeLabel,
  required String Function(String iso) countryName,
}) {
  // A map keeps insertion order, which is the display order.
  final byKey = <String, List<ContactPoint>>{};
  for (final point in points) {
    final key = point.isMain ? '' : point.countryCode;
    (byKey[key] ??= []).add(point);
  }
  return [
    for (final MapEntry(:key, :value) in byKey.entries)
      ReachUsGroup(
        label: key.isEmpty ? mainOfficeLabel : countryName(key),
        points: value,
      ),
  ];
}

/// [point]'s number for reading, such as `+966 53 523 3261`, always left to
/// right (also in Arabic): the configured display text, else the parser's
/// grouping, else the E.164 form.
String contactNumberLabel(ContactPoint point) => ltr(
  point.display ??
      PhoneRules.display(point.countryCode, point.e164) ??
      point.e164,
);
