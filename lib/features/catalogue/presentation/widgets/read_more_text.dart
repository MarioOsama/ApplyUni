import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// A catalogue description cut to [previewLines] lines, then "Read more",
/// which shows the whole text in place: U.7's three lines (US4 #3, R8) and
/// P.1's four (FR-020, R10).
///
/// "Read more" shows only when the text runs past the preview. The text
/// keeps its own direction (the catalogue writes it in English today), so
/// it reads correctly inside the Arabic layout. The catalogue sends no
/// description yet; the pages leave this out until it does.
class ReadMoreText extends StatefulWidget {
  /// Creates the description showing [text], cut to [previewLines].
  const ReadMoreText({
    required this.text,
    required this.previewLines,
    super.key,
  });

  /// The description as sent.
  final String text;

  /// How many lines the preview shows.
  final int previewLines;

  /// U.7's preview: three lines.
  static const int universityLines = 3;

  /// P.1's preview: four lines.
  static const int programmeLines = 4;

  @override
  State<ReadMoreText> createState() => _ReadMoreTextState();
}

class _ReadMoreTextState extends State<ReadMoreText> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final text = context.appText;
    final colors = context.appColors;
    final style = text.body.copyWith(color: colors.textPrimary);
    final content = isolate(widget.text);
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: content, style: style),
          maxLines: widget.previewLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();
        final cut = overflows && !_expanded;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              content,
              style: style,
              maxLines: cut ? widget.previewLines : null,
              overflow: cut ? TextOverflow.ellipsis : null,
            ),
            if (cut) ...[
              SizedBox(height: AppSpacing.s4),
              AppTextLink(
                label: context.l10n.catalogueReadMore,
                onTap: () => setState(() => _expanded = true),
              ),
            ],
          ],
        );
      },
    );
  }
}
