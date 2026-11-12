import 'dart:async';

import 'package:apply_uni_app/app/dev/saved/saved_preview_kit.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_scenario.dart';
import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/app/router/saved_compare_handoff.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/saved_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/pages/saved_page.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/saved_compare_bar.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The Saved tab of a preview entry (F.1 – F.6; spec 006, T079), framed as
/// the shell frames it: the page over a bottom slot that holds the tab bar,
/// or F.2's Compare bar while picking, so a snackbar floats above either.
///
/// The shell's own `SavedPickBottom` reads the app's session, which an
/// entry must not; this slot is the same swap, driven by the entry's cubit.
/// Once the list has loaded it runs the entry's [PreviewScenario.action].
class PreviewSavedScreen extends StatefulWidget {
  /// Creates the screen over [saved]'s list.
  const PreviewSavedScreen({
    required this.saved,
    required this.scenario,
    super.key,
  });

  /// The entry's Saved list.
  final SavedPreviewKit saved;

  /// What the entry sets up.
  final PreviewScenario scenario;

  @override
  State<PreviewSavedScreen> createState() => _PreviewSavedScreenState();
}

class _PreviewSavedScreenState extends State<PreviewSavedScreen> {
  late final SavedCubit _cubit = widget.saved.savedCubit();

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.start());
    unawaited(_run());
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  // As a tap would, once the list is on screen: a message shown before the
  // page listens would be missed.
  Future<void> _run() async {
    final scenario = widget.scenario;
    if (scenario.action == PreviewAction.none) return;
    if (_cubit.state.status == SavedListStatus.loading) {
      await _cubit.stream.firstWhere(
        (state) => state.status != SavedListStatus.loading,
      );
    }
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    switch (scenario.action) {
      case PreviewAction.removeFirst:
        unawaited(_cubit.remove(scenario.rows.first));
      case PreviewAction.saveExtra:
        unawaited(widget.saved.saveExtra());
      case PreviewAction.pick:
        _pick();
      case PreviewAction.pickAndCompare:
        _pick();
        unawaited(
          _cubit.compare((picked) => handOffToCompare(context, picked)),
        );
      case PreviewAction.none ||
          PreviewAction.tapHeart ||
          PreviewAction.tapCompare ||
          PreviewAction.openSheet ||
          PreviewAction.onlyDifferences:
        break;
    }
  }

  void _pick() {
    _cubit.startPicking();
    widget.scenario.picks.forEach(_cubit.togglePick);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocProvider<SavedCubit>.value(
      value: _cubit,
      child: AppShellScaffold(
        currentIndex: AppTab.saved.index,
        // The other tabs are not part of the preview.
        onTabSelected: (_) {},
        tabs: [
          for (final tab in AppTab.values)
            AppTabItem(icon: tab.icon, label: tab.label(l10n)),
        ],
        bottomBuilder: (context, tabBar) => _SavedBottom(tabBar: tabBar),
        child: const SavedPage(),
      ),
    );
  }
}

class _SavedBottom extends StatelessWidget {
  const _SavedBottom({required this.tabBar});

  final Widget tabBar;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<SavedCubit, SavedListState, bool>(
      selector: (state) => state.picking,
      builder: (context, picking) => picking
          ? SavedCompareBar(
              onCompare: (picked) => handOffToCompare(context, picked),
            )
          : tabBar,
    );
  }
}
