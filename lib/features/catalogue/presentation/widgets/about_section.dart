import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/read_more_text.dart';
import 'package:flutter/widgets.dart';

/// P.1's "About this programme": the heading, then the description cut to
/// four lines with "Read more", which shows it all in place (spec 005
/// FR-020, R10).
///
/// The catalogue sends no description today, so the page leaves this out
/// until it does ([shows]).
class AboutSection extends StatelessWidget {
  /// Creates the section showing [description].
  const AboutSection({required this.description, super.key});

  /// The description as sent.
  final String description;

  /// Whether [description] has anything to show.
  static bool shows(String? description) =>
      description != null && description.trim().isNotEmpty;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text(
            context.l10n.programmeAbout,
            style: context.appText.heading.copyWith(
              color: context.appColors.textPrimary,
            ),
          ),
        ),
        SizedBox(height: AppSpacing.s8),
        ReadMoreText(
          text: description.trim(),
          previewLines: ReadMoreText.programmeLines,
        ),
      ],
    );
  }
}
