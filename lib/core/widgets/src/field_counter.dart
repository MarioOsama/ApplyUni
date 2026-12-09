import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/widgets.dart';

/// The "83/500" count under a multi-line field (CT.1).
///
/// It sits on the field's start side, in Slate Dark like the helper line
/// (fields sit on Ghost, R6). The digits are Western and the figure reads
/// left to right in Arabic too, as the design isolates it with `<bdi>`.
class FieldCounter extends StatelessWidget {
  /// Shows [length] out of [maxLength].
  const FieldCounter({
    required this.length,
    required this.maxLength,
    super.key,
  });

  /// How many characters have been typed.
  final int length;

  /// The most characters the field takes.
  final int maxLength;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          // int.toString: always Western digits, whatever the locale.
          '$length/$maxLength',
          style: context.appText.caption.copyWith(
            color: context.appColors.textSecondaryOnTint,
          ),
        ),
      ),
    );
  }
}
