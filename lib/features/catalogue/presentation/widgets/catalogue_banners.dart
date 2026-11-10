import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/error/failure_message_mapper.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The line over a catalogue list's content: the navy offline banner while
/// the phone is offline, else the error of a pull that failed over loaded
/// content ([refreshFailure]), else nothing (spec Edge Cases).
///
/// It reads the shell's `ConnectivityCubit`.
class CatalogueBanners extends StatelessWidget {
  /// Creates the banner line.
  const CatalogueBanners({this.refreshFailure, super.key});

  /// Why the last pull failed while the content stayed, or null.
  final Failure? refreshFailure;

  // A 401 reaches a catalogue screen only from a guest (a signed-in
  // student's ends the session first, 003), so it reads as a plain error,
  // never "Your session has expired" (spec Edge Cases, T080).
  static String _message(Failure failure, BuildContext context) =>
      failure is UnauthorizedFailure
      ? context.l10n.errorUnknown
      : failureMessage(failure, context.l10n);

  @override
  Widget build(BuildContext context) {
    final offline = context.select<ConnectivityCubit, bool>(
      (cubit) => cubit.state.status == ConnectivityStatus.offline,
    );
    final refreshFailure = this.refreshFailure;
    final Widget? banner = offline
        ? const OfflineBanner()
        : refreshFailure == null
        ? null
        : AppBanner.error(body: _message(refreshFailure, context));
    if (banner == null) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: AppSpacing.screenMargin,
        end: AppSpacing.screenMargin,
        top: AppSpacing.s16,
      ),
      child: banner,
    );
  }
}
