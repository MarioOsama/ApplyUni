import 'package:apply_uni_app/app/router/app_tab.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The states a data screen must handle (CLAUDE.md §8), one chip each.
enum _SampleState {
  list('List'),
  loading('Loading'),
  empty('Empty'),
  error('Error'),
  offline('Offline');

  const _SampleState(this.label);

  /// The chip's dev-only English label (R15).
  final String label;
}

/// One row of the sample list.
typedef _SampleRow = ({String title, String subtitle, AppRowTrailing trailing});

// Test data in the shape a real list screen shows (R15): it is never
// user-facing, so it stays English and hardcoded.
const List<_SampleRow> _sampleRows = [
  (
    title: 'Sample University of Leeds',
    subtitle: 'BSc Computer Science',
    trailing: AppRowTrailing.chevron,
  ),
  (
    title: 'Sample Istanbul Technical University',
    subtitle: 'MSc Data Science',
    trailing: AppRowTrailing.price(r'$4,500'),
  ),
  (
    title: 'Sample University of Toronto',
    subtitle: 'BA Economics',
    trailing: AppRowTrailing.badge('Your pick'),
  ),
  (
    title: 'Sample Monash University',
    subtitle: 'MBA',
    trailing: AppRowTrailing.heart,
  ),
];

/// How many skeleton cards the loading state shows.
const int _skeletonCount = 3;

/// The dev-only sub-screen pushed inside a tab's branch (FR-039), so the
/// per-tab history and back behaviour can be checked before feature
/// screens exist. Dev builds only: nothing prod compiles imports
/// `lib/app/dev/` (R11).
///
/// It doubles as the sample list screen of SC-009: a back nav bar over a
/// card of rows, with a dev-only switch between the list, loading, empty,
/// error and offline states, all built from existing components and
/// tokens with no new styling.
class DevTabSubPage extends StatefulWidget {
  /// Creates the sub-screen pushed inside [tab]'s branch.
  const DevTabSubPage({required this.tab, super.key});

  /// The tab whose branch this screen is pushed in; it names the title and
  /// the rows' icon.
  final AppTab tab;

  @override
  State<DevTabSubPage> createState() => _DevTabSubPageState();
}

class _DevTabSubPageState extends State<DevTabSubPage> {
  // Local to the page: the switcher is a dev tool, not app state.
  _SampleState _state = _SampleState.list;

  void _show(_SampleState state) => setState(() => _state = state);

  @override
  Widget build(BuildContext context) {
    final tab = widget.tab;

    return AppScaffold(
      navBar: AppAppBar.back(
        title: '${tab.label(context.l10n)} test sub-screen',
        // A null onBack would render the control disabled (contract
        // rule 3), so the page pops its own branch route.
        onBack: () => context.pop(),
        trailing: _state == _SampleState.list ? '${_sampleRows.length}' : null,
      ),
      body: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          vertical: AppSpacing.screenMargin,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // A Wrap, not a Row: five chips don't fit one line at 360 wide
            // and text scale 1.3.
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                for (final state in _SampleState.values)
                  AppChip.sm(
                    label: state.label,
                    selected: state == _state,
                    // The chips act as one radio group: tapping the selected
                    // chip keeps it selected instead of clearing it.
                    onSelected: (_) => _show(state),
                  ),
              ],
            ),
            SizedBox(height: AppSpacing.sectionGap),
            _StateBody(
              state: _state,
              icon: tab.icon,
              onShowList: () => _show(_SampleState.list),
            ),
          ],
        ),
      ),
    );
  }
}

/// The body for the selected [state].
class _StateBody extends StatelessWidget {
  const _StateBody({
    required this.state,
    required this.icon,
    required this.onShowList,
  });

  final _SampleState state;
  final IconData icon;
  final VoidCallback onShowList;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      _SampleState.list => AppListCard(
        rows: [
          for (final row in _sampleRows)
            AppListRow(
              title: row.title,
              subtitle: row.subtitle,
              leading: AppRowLeading.icon(icon),
              trailing: row.trailing,
            ),
        ],
      ),
      _SampleState.loading => Column(
        spacing: AppSpacing.s12,
        children: [
          for (var i = 0; i < _skeletonCount; i++) const AppSkeletonCard(),
        ],
      ),
      // The default blush tone: an empty list, where nothing went wrong.
      _SampleState.empty => AppEmptyState(
        icon: icon,
        title: 'Nothing in the sample list',
        body:
            'This is the empty state a list screen shows when it has no '
            'items yet.',
        primaryLabel: 'Show the list',
        onPrimary: onShowList,
      ),
      _SampleState.error => AppErrorState(
        title: "We couldn't load the sample list",
        body: 'This is the error state. Retry shows the list again.',
        onRetry: onShowList,
      ),
      _SampleState.offline => AppOfflineState(
        title: "You're offline",
        body: 'This is the offline state. Retry shows the list again.',
        onRetry: onShowList,
      ),
    };
  }
}
