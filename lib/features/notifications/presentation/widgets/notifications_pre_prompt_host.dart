import 'dart:async';

import 'package:apply_uni_app/features/notifications/presentation/bloc/pre_prompt_cubit.dart';
import 'package:apply_uni_app/features/notifications/presentation/widgets/pre_prompt_sheet.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens the notifications pre-prompt (N.6) on Explore, once (spec 008 US4,
/// FR-017 – FR-019, research R14). It draws nothing.
///
/// The app layer builds it only for a signed-in student and provides the
/// [PrePromptCubit] above it; a guest never gets one. It looks at the
/// student's whereabouts through callbacks, so the feature knows no router:
/// [isExploreVisible] says whether Explore is the screen on top, and
/// [locationChanges] fires whenever that may have changed.
///
/// It tries to open the sheet when it is built and at every location change,
/// so a student who signed in on another screen (the apply form, Saved)
/// gets it the next time Explore shows (US4-2a). Reading the permission is
/// slow, so Explore must still be on top after it, or the sheet stays shut
/// for now and the next visit tries again: N.6 never opens over another
/// screen. One try at a time, so a burst of changes opens at most one sheet.
///
/// The sheet is recorded as shown when it opens, so whichever way it closes
/// it never returns. "Turn on notifications" then asks the system (or opens
/// Settings when the phone won't ask); "Not now" and every other way out ask
/// nothing.
class NotificationsPrePromptHost extends StatefulWidget {
  /// Creates the host.
  const NotificationsPrePromptHost({
    required this.isExploreVisible,
    required this.locationChanges,
    super.key,
  });

  /// Whether Explore is the screen on top right now.
  final bool Function() isExploreVisible;

  /// Notifies when the student's location may have changed.
  final Listenable locationChanges;

  @override
  State<NotificationsPrePromptHost> createState() =>
      _NotificationsPrePromptHostState();
}

class _NotificationsPrePromptHostState
    extends State<NotificationsPrePromptHost> {
  // A try (the check, then the sheet) is running.
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    widget.locationChanges.addListener(_tryOpen);
    // After the first frame: the host is built in the middle of Explore's
    // build, and the sheet needs a finished tree.
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryOpen());
  }

  @override
  void didUpdateWidget(NotificationsPrePromptHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.locationChanges != widget.locationChanges) {
      oldWidget.locationChanges.removeListener(_tryOpen);
      widget.locationChanges.addListener(_tryOpen);
    }
  }

  @override
  void dispose() {
    widget.locationChanges.removeListener(_tryOpen);
    super.dispose();
  }

  void _tryOpen() => unawaited(_open());

  Future<void> _open() async {
    if (_busy || !mounted || !widget.isExploreVisible()) return;
    _busy = true;
    try {
      final cubit = context.read<PrePromptCubit>();
      final due = await cubit.check();
      // The student may have moved on while the phone was asked.
      if (!due || !mounted || !widget.isExploreVisible()) return;
      // Pushes the sheet's route at once; the flag is written right after,
      // so a kill, a swipe or a banner tap all leave it recorded.
      final answer = showPrePromptSheet(context);
      unawaited(cubit.sheetOpened());
      if (await answer ?? false) {
        await cubit.turnOn();
      } else {
        cubit.sheetDismissed();
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
