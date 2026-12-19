import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// "See every programme at this university", opening P.2 (spec 005 US4).
///
/// Drawn as P.10 draws it: a graduation cap, the text and a chevron,
/// between hairlines. U.7 uses it under its first programmes, and P.1 will
/// under its details (Maro, 2026-11-08), so both read the same.
class EveryProgrammeLink extends StatelessWidget {
  /// Creates the link, calling [onTap].
  const EveryProgrammeLink({required this.onTap, super.key});

  /// Opens P.2.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final side = BorderSide(color: AppColors.line, width: AppStrokes.hairline);
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: side, bottom: side),
      ),
      child: AppListRow(
        title: context.l10n.seeEveryProgramme,
        leading: const AppRowLeading.icon(AppIcons.graduationCap),
        trailing: AppRowTrailing.chevron,
        onTap: onTap,
      ),
    );
  }
}
