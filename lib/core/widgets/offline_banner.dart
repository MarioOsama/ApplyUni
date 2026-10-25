import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// A full-width "You're offline" strip, shown while the device is offline.
///
/// It reads the nearest [ConnectivityCubit], so the page must provide one.
/// Online it renders nothing. Put it in `AppScaffold.top`. Screen readers
/// announce it when it appears, through a live region.
class OfflineBanner extends StatelessWidget {
  /// Creates an [OfflineBanner].
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityCubit, ConnectivityState>(
      buildWhen: (previous, current) => previous.status != current.status,
      builder: (context, state) {
        if (state.status == ConnectivityStatus.online) {
          return const SizedBox.shrink();
        }
        final message = context.l10n.offlineBanner;
        // White on navy is about 15:1, well above the 4.5:1 minimum.
        // The C:Banner offline export sets its text at 14 / 600.
        final style = context.appText.label.copyWith(
          color: AppColors.white,
        );
        return Semantics(
          liveRegion: true,
          label: message,
          // The label above is the announcement; excluding the children
          // keeps the text from being read a second time.
          child: ExcludeSemantics(
            child: ColoredBox(
              color: AppColors.navy,
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.s16,
                  vertical: AppSpacing.s8,
                ),
                child: Row(
                  children: [
                    // Sized from the text token rather than a literal.
                    Icon(
                      Icons.wifi_off,
                      size: style.fontSize,
                      color: AppColors.white,
                    ),
                    SizedBox(width: AppSpacing.s8),
                    // Flexible so long text wraps instead of overflowing at
                    // large text scales on narrow screens.
                    Flexible(child: Text(message, style: style)),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
