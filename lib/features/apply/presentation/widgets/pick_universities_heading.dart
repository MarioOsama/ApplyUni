import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:flutter/widgets.dart';

/// The top of Pick universities (AP.3): the programme's name, then a line
/// such as "15 universities offer it. Pick up to 5: one form goes to each
/// one you pick." The line is left out while it can't be known (loading).
class PickUniversitiesHeading extends StatelessWidget {
  /// Creates the heading for [programme].
  const PickUniversitiesHeading({
    required this.programme,
    this.line,
    super.key,
  });

  /// The programme's name, as the catalogue spells it.
  final String programme;

  /// The line under it, or null for none.
  final String? line;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final line = this.line;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          // Programme names read left to right in both languages (tasks
          // rule 6).
          child: Text(
            ltr(programme),
            style: text.titleL.copyWith(color: colors.textPrimary),
          ),
        ),
        if (line != null) ...[
          SizedBox(height: AppSpacing.s4),
          Text(line, style: text.body.copyWith(color: colors.textSecondary)),
        ],
      ],
    );
  }
}
