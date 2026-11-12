import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/heart_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The heart in P.1's action bar (spec 006 US7, F.7 – F.9): filled when
/// the programme is in the student's Saved list.
///
/// A signed-in student's heart ([HeartButton.new]) reads the [HeartCubit]
/// above it: a tap saves or removes, it is disabled until the list has
/// loaded and while a change is in flight, and it shows the cubit's
/// messages. They go through the root messenger, so F.7 and F.8 outlive
/// the page; F.7's "View" calls [onViewSaved].
///
/// A guest's heart ([HeartButton.guest]) reads no cubit, because nothing
/// of a guest's may reach `Wishlist` (it answers 401 without a session):
/// it is an empty heart whose tap calls [onGuestTap], which asks for an
/// account. Who is a guest is the app layer's decision (CLAUDE.md §4).
///
/// Screen readers hear "Save {programme}" or "Remove {programme} from
/// Saved", and the button is a toggle.
class HeartButton extends StatelessWidget {
  /// The heart of [programme], driven by the [HeartCubit] above it.
  const HeartButton({
    required this.programme,
    required VoidCallback this.onViewSaved,
    super.key,
  }) : onGuestTap = null;

  /// A guest's heart for [programme]: never filled, never disabled.
  const HeartButton.guest({
    required this.programme,
    required VoidCallback this.onGuestTap,
    super.key,
  }) : onViewSaved = null;

  /// The programme the heart is for: its name labels the button, and a new
  /// saved row is built from it.
  final Programme programme;

  /// F.7's "View": opens the Saved tab. Null for a guest's heart.
  final VoidCallback? onViewSaved;

  /// A guest's tap. Null for a signed-in student's heart.
  final VoidCallback? onGuestTap;

  @override
  Widget build(BuildContext context) {
    final onGuestTap = this.onGuestTap;
    if (onGuestTap != null) {
      return _HeartView(
        programme: programme,
        saved: false,
        onPressed: onGuestTap,
      );
    }
    return BlocConsumer<HeartCubit, HeartState>(
      listenWhen: (before, after) =>
          after.effect != null && !identical(before.effect, after.effect),
      listener: (context, state) {
        if (state.effect case final effect?) _show(context, effect);
      },
      builder: (context, state) => _HeartView(
        programme: programme,
        saved: state.saved,
        onPressed: state.enabled
            ? () => unawaited(context.read<HeartCubit>().toggle(programme))
            : null,
      ),
    );
  }

  void _show(BuildContext context, HeartEffect effect) {
    final l10n = context.l10n;
    switch (effect) {
      case HeartSaved():
        showAppSnackbar(
          context,
          message: l10n.savedAdded,
          tone: AppSnackbarTone.done,
          actionLabel: l10n.savedView,
          onAction: onViewSaved,
        );
      case HeartFailed(:final removing, :final retry):
        showAppSnackbar(
          context,
          message: removing ? l10n.savedRemoveFailed : l10n.savedSaveFailed,
          tone: AppSnackbarTone.failed,
          actionLabel: l10n.savedRetry,
          onAction: retry,
        );
      case HeartOffline():
        // No saved-specific offline line exists; nothing was changed.
        showAppSnackbar(
          context,
          message: l10n.offlineBanner,
          tone: AppSnackbarTone.neutral,
        );
      case HeartProgrammeGone(:final name):
        showAppSnackbar(
          context,
          message: l10n.leftCatalogueNotice(ltr(name)),
          tone: AppSnackbarTone.neutral,
        );
    }
  }
}

// The round heart, filled when [saved]; disabled without [onPressed].
class _HeartView extends StatelessWidget {
  const _HeartView({
    required this.programme,
    required this.saved,
    required this.onPressed,
  });

  final Programme programme;
  final bool saved;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = ltr(programme.name);
    return AppIconButton.outlined(
      icon: AppIcons.heart,
      selected: saved,
      semanticLabel: saved
          ? l10n.savedHeartRemove(name)
          : l10n.savedHeartAdd(name),
      onPressed: onPressed,
    );
  }
}
