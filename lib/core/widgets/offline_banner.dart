import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/app_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The "You're offline" bar, shown while the device is offline: the
/// design's offline [AppBanner] (C:Banner offline, FR-020).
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
        return Semantics(
          liveRegion: true,
          label: message,
          // The label above is the announcement; excluding the banner's own
          // semantics keeps the text from being read a second time.
          child: ExcludeSemantics(child: AppBanner.offline(body: message)),
        );
      },
    );
  }
}
