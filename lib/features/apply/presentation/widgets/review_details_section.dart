import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/review_section.dart';
import 'package:flutter/widgets.dart';

/// Review's "Your details" section (AP.9): the full name, the phone and the
/// country as they will be sent; Edit goes back to the form.
class ReviewDetailsSection extends StatelessWidget {
  /// Creates the section showing [fullName], [phone] and [country].
  const ReviewDetailsSection({
    required this.fullName,
    required this.phone,
    required this.country,
    required this.onEdit,
    super.key,
  });

  /// The full name, trimmed.
  final String fullName;

  /// The phone with its code, written for reading.
  final String phone;

  /// The country's name in the shown language (its code when the app has no
  /// name for it). Never the server's name.
  final String country;

  /// Edit; null while sending.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReviewSection(
      title: l10n.applyYourDetails,
      onEdit: onEdit,
      child: AppListCard(
        rows: [
          _DetailRow(label: l10n.applyFullName, value: isolate(fullName)),
          // A phone number reads left to right in Arabic too.
          _DetailRow(label: l10n.applyPhone, value: ltr(phone)),
          _DetailRow(label: l10n.applyCountry, value: isolate(country)),
        ],
      ),
    );
  }
}

// "Label ……… value" in a list card: the label in slate at the start, the
// value in bold at the end, and the card's hairline above every row after
// the first.
class _DetailRow extends StatelessWidget implements AppListCardRow {
  const _DetailRow({
    required this.label,
    required this.value,
    this.divider = false,
  });

  final String label;
  final String value;
  final bool divider;

  @override
  _DetailRow copyWith({bool? divider}) =>
      _DetailRow(label: label, value: value, divider: divider ?? this.divider);

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    return MergeSemantics(
      child: Container(
        decoration: BoxDecoration(
          border: divider
              ? Border(
                  top: BorderSide(
                    color: AppColors.line,
                    width: AppStrokes.hairline,
                  ),
                )
              : null,
        ),
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.cardPadding,
          vertical: AppSpacing.cardPadding,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: text.body.copyWith(color: AppColors.slate)),
            SizedBox(width: AppSpacing.s16),
            Expanded(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: text.bodyStrong.copyWith(color: AppColors.ink),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
