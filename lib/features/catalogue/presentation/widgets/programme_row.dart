import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:flutter/widgets.dart';

/// A programme's row in a list card: on U.2 (spec 005 US3) its name, then
/// "{duration} · {intakes}", then the fee at the end edge; on U.7 and P.2
/// ([withFee], US4) its name, "{duration} · {fee} / year" and a chevron.
///
/// A value the catalogue doesn't send is left out with its separator; with
/// neither duration nor intakes there is no second line (FR-003). The
/// second line reads left to right in both languages, as the frame draws
/// it, and the fee is the price trailing, forced left to right (R16).
///
/// It builds an [AppListRow] rather than wrapping one, because
/// `AppListCard` stacks rows and draws their dividers.
abstract final class ProgrammeRow {
  /// The row for [programme], opening it with [onTap].
  static AppListRow of(
    BuildContext context,
    Programme programme, {
    VoidCallback? onTap,
    Key? key,
  }) {
    final fee = programme.fee;
    return AppListRow(
      key: key,
      title: programme.name,
      leading: AppRowLeading.none,
      subtitle: detailLine(context, programme),
      trailing: fee == null ? AppRowTrailing.none : AppRowTrailing.price(fee),
      onTap: onTap,
    );
  }

  /// The row for [programme] in U.7's section and on P.2: its name, then
  /// "{duration} · {fee} / year", and a chevron, as those frames draw it.
  static AppListRow withFee(
    BuildContext context,
    Programme programme, {
    VoidCallback? onTap,
    Key? key,
  }) => AppListRow(
    key: key,
    title: programme.name,
    leading: AppRowLeading.none,
    subtitle: feeLine(context, programme),
    trailing: AppRowTrailing.chevron,
    onTap: onTap,
  );

  /// "{duration} · {fee} / year", either left out when missing, or null
  /// with neither. Unlike [detailLine] the line keeps the app's direction:
  /// the AR frames isolate the duration and the fee, and "/ سنة" follows
  /// them right to left.
  static String? feeLine(BuildContext context, Programme programme) {
    final l10n = context.l10n;
    final duration = programme.duration;
    final fee = programme.fee;
    final parts = [
      if (duration != null) CatalogueText.durationText(l10n, duration),
      if (fee != null) CatalogueText.feeText(l10n, fee),
    ];
    return parts.isEmpty ? null : parts.join(' · ');
  }

  /// "{duration} · {intakes}", either left out when missing, or null with
  /// neither.
  static String? detailLine(BuildContext context, Programme programme) {
    final duration = programme.duration;
    final intakes = programme.intakes;
    final parts = [
      if (duration != null) CatalogueText.durationText(context.l10n, duration),
      if (intakes != null) ltr(intakes),
    ];
    return parts.isEmpty ? null : ltr(parts.join(' · '));
  }
}
