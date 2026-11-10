import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/offering.dart';
import 'package:flutter/widgets.dart';

/// A university in the selection sheet (AP.6): its logo, its name, its
/// "{fee} / year" when the record has one, and a remove button.
class SelectionSheetRow extends StatelessWidget {
  /// Creates the row for [offering].
  const SelectionSheetRow({
    required this.offering,
    required this.onRemove,
    super.key,
  });

  /// The picked university and its record of the programme.
  final Offering offering;

  /// Takes the university out of the selection.
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final logo = offering.logoUrl;
    final fee = offering.programme.fee;
    return Row(
      children: [
        Expanded(
          child: AppListRow(
            title: offering.universityName,
            subtitle: fee == null ? null : l10n.programmeFeePerYear(ltr(fee)),
            leading: AppRowLeading.logo(
              logo == null ? null : NetworkImage(logo.toString()),
              semanticLabel: logo == null
                  ? null
                  : l10n.universityLogoLabel(isolate(offering.universityName)),
            ),
            trailing: AppRowTrailing.none,
          ),
        ),
        // The frame's plain ×: the floating button draws no fill or border
        // on the sheet's white, and takes taps across 48.
        AppIconButton.floating(
          icon: AppIcons.x,
          iconSize: AppIconSizes.row,
          semanticLabel: l10n.applyRemoveUniversity(
            isolate(offering.universityName),
          ),
          onPressed: onRemove,
        ),
      ],
    );
  }
}
