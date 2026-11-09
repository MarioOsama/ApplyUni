import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';

/// U.7's description: three lines, then "Read more", which shows the whole
/// text (spec 005 US4 #3, research R8).
///
/// "Read more" shows only when the text runs past the preview. The text
/// keeps its own direction (the catalogue writes it in English today), so
/// it reads correctly inside the Arabic layout. The catalogue sends no
/// description yet; the page leaves this out until it does.
class UniversityDescription extends StatefulWidget {
  /// Creates the description showing [text].
  const UniversityDescription({required this.text, super.key});

  /// The description as sent.
  final String text;

  /// How many lines the preview shows.
  static const int previewLines = 3;

  @override
  State<UniversityDescription> createState() => _UniversityDescriptionState();
}

class _UniversityDescriptionState extends State<UniversityDescription> {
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
          maxLines: UniversityDescription.previewLines,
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
              maxLines: cut ? UniversityDescription.previewLines : null,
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
