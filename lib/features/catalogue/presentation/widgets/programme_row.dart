import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:flutter/widgets.dart';

/// A programme's row in a list card (U.2; spec 005 US3): its name, then
/// "{duration} · {intakes}", then the fee at the end edge.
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
