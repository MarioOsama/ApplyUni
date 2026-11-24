import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:flutter/widgets.dart';

/// A university row of Pick universities (AP.3 / AP.4; spec 006 US1): its
/// logo, its name, "{country} · {fee} / year" and the "Your pick" tag on
/// the university the student started from.
abstract final class OfferingRow {
  /// The row for [offering] of [subject], ticked when [checked]. With
  /// [onChanged] null the row is disabled (AP.4: past the limit).
  static AppCheckboxRow of(
    BuildContext context, {
    required Offering offering,
    required Programme subject,
    required bool checked,
    required bool isStart,
    required ValueChanged<bool>? onChanged,
    Key? key,
  }) {
    final logo = offering.logoUrl;
    return AppCheckboxRow(
      key: key,
      checked: checked,
      onChanged: onChanged,
      title: offering.universityName,
      subtitle: subtitle(context, offering, subject),
      leading: AppRowLeading.logo(
        logo == null ? null : NetworkImage(logo.toString()),
        semanticLabel: logo == null
            ? null
            : context.l10n.universityLogoLabel(
                isolate(offering.universityName),
              ),
      ),
      tag: isStart ? context.l10n.applyYourPick : null,
    );
  }

  /// "{place} · {fee} / year", either part left out when missing, or null
  /// with neither.
  ///
  /// The place is the university's country; when the university spells the
  /// programme differently from [subject] (case or spacing: it is still the
  /// same programme, FR-002), its own spelling takes the place, as AP.3
  /// draws it.
  static String? subtitle(
    BuildContext context,
    Offering offering,
    Programme subject,
  ) {
    final l10n = context.l10n;
    final name = offering.programme.name;
    final place = name != subject.name ? ltr(name) : offering.location;
    final fee = offering.programme.fee;
    if (place != null && fee != null) {
      return l10n.applyOfferingLine(place, ltr(fee));
    }
    if (fee != null) return l10n.programmeFeePerYear(ltr(fee));
    return place;
  }
}
