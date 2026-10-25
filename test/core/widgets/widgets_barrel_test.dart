// Every component below comes through the barrel alone (T045). The
// connectivity and bloc imports are not components: `OfflineBanner` reads a
// `ConnectivityCubit`, so the page has to provide one.
import 'dart:io';

import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_state.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/component_harness.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

const String _widgetsDir = 'lib/core/widgets';
const String _barrelName = 'widgets.dart';

/// The `export '…';` URIs in [file].
List<String> _exportsOf(File file) =>
    RegExp(r'''^export\s+['"]([^'"]+)['"]''', multiLine: true)
        .allMatches(file.readAsStringSync())
        // Safe: group 1 is not optional, so every match captures it.
        .map((m) => m.group(1)!)
        .toList();

/// The file name an export URI points at.
String _basename(String uri) => Uri.parse(uri).pathSegments.last;

/// Whether an export URI points into `src/`.
bool _isSrc(String uri) => Uri.parse(uri).pathSegments.contains('src');

/// The public `.dart` files in `lib/core/widgets/` (not `src/`, not the
/// barrel), by name.
Set<String> _publicFiles() => Directory(_widgetsDir)
    .listSync()
    .whereType<File>()
    .map((file) => file.uri.pathSegments.last)
    .where((name) => name.endsWith('.dart') && name != _barrelName)
    .toSet();

/// Every file the barrel exports, directly or through a re-export, by name,
/// mapped to the export URIs that reached it.
Map<String, List<String>> _reachableExports() {
  final reached = <String, List<String>>{};
  final pending = [File('$_widgetsDir/$_barrelName')];
  while (pending.isNotEmpty) {
    for (final uri in _exportsOf(pending.removeLast())) {
      final name = _basename(uri);
      final firstVisit = !reached.containsKey(name);
      reached.putIfAbsent(name, () => []).add(uri);
      // Only re-exports of this folder are followed; `src/` files are
      // reported, not walked.
      if (firstVisit && !_isSrc(uri)) {
        final file = File('$_widgetsDir/$name');
        if (file.existsSync()) pending.add(file);
      }
    }
  }
  return reached;
}

/// One of each barrel component, in a scrollable column.
Widget _allComponents() {
  final rows = [
    AppListRow(
      title: 'Row with logo',
      subtitle: 'Subtitle',
      leading: const AppRowLeading.logo(null),
      trailing: AppRowTrailing.chevron,
      onTap: () {},
    ),
    const AppListRow(
      title: 'Row with icon',
      subtitleName: 'Name',
      leading: AppRowLeading.icon(Icons.description),
      trailing: AppRowTrailing.price('1,000'),
      divider: true,
    ),
  ];
  return SingleChildScrollView(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const AppBanner.info(body: 'Info banner'),
        AppButton.primary(label: 'Primary', onPressed: () {}),
        const AppCard(child: Text('Card')),
        Wrap(
          children: [
            AppChip.md(label: 'Chip', selected: true, onSelected: (_) {}),
            const AppStatusChip(label: 'Status', tone: AppStatusTone.rose),
            AppIconButton.outlined(
              icon: Icons.close,
              semanticLabel: 'Close',
              onPressed: () {},
            ),
          ],
        ),
        AppEmptyState(
          icon: Icons.search,
          title: 'Empty',
          body: 'Nothing here',
          primaryLabel: 'Action',
          onPrimary: () {},
          tone: AppEmptyTone.neutral,
        ),
        AppErrorState(title: 'Error', body: 'Try again', onRetry: () {}),
        AppOfflineState(
          title: 'Offline',
          body: 'No connection',
          onRetry: () {},
        ),
        AppFieldTile(label: 'Field tile', icon: Icons.add, onTap: () {}),
        AppListCard(rows: rows),
        AppNotificationRow(
          title: 'Notification',
          body: 'Body',
          time: '2h',
          icon: Icons.notifications,
          tone: AppNotificationTone.apricot,
          unread: true,
          university: 'University',
          onTap: () {},
        ),
        const AppTextField(label: 'Text field', hint: 'Hint'),
        AppPhoneField(
          label: 'Phone',
          countryCode: '+20',
          onCountryCodeTap: () {},
        ),
        const AppProgressSegments(step: 1, total: 3, label: 'Step 1 of 3'),
        const AppShimmer(child: AppCard(child: Text('Shimmer'))),
        const AppSkeletonCard(),
        const Row(
          children: [
            Expanded(
              child: AppStatTile.outline(label: 'Rank', value: '12'),
            ),
            Expanded(
              child: AppStatTile.detail(
                label: 'Duration',
                value: '4 years',
                icon: Icons.schedule,
              ),
            ),
            Expanded(
              child: AppStatTile.fee(label: 'Fee', value: '1,000', note: 'yr'),
            ),
          ],
        ),
        const AppTrackerTimeline(
          steps: [
            AppTrackerStep(label: 'Applied', date: '1 Oct'),
            AppTrackerStep(label: 'Reviewed'),
          ],
          current: 1,
          note: 'Note',
        ),
        AppUniversityCard.full(
          name: 'University',
          country: 'Country',
          stats: const [
            (label: 'Rank', value: '1'),
            (label: 'Students', value: '2'),
            (label: 'Fee', value: '3'),
          ],
          onTap: () {},
        ),
        const AppUniversityCard.compact(name: 'University', fee: '1,000'),
      ],
    ),
  );
}

void main() {
  testWidgets('builds one of each barrel component without errors', (
    tester,
  ) async {
    final cubit = MockConnectivityCubit();
    whenListen(
      cubit,
      const Stream<ConnectivityState>.empty(),
      initialState: const ConnectivityState(
        status: ConnectivityStatus.offline,
      ),
    );
    // The page shape features use: the offline banner in the scaffold's top
    // slot, the components in its body.
    await tester.pumpApp(
      BlocProvider<ConnectivityCubit>.value(
        value: cubit,
        child: AppScaffold(top: const OfflineBanner(), body: _allComponents()),
      ),
      // Shimmer and the skeleton animate forever, so the tree never settles.
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 300));

    expectNoOverflow(tester);
    for (final type in [
      AppScaffold,
      OfflineBanner,
      AppBanner,
      AppButton,
      AppCard,
      AppChip,
      AppStatusChip,
      AppIconButton,
      AppEmptyState,
      AppErrorState,
      AppOfflineState,
      AppFieldTile,
      AppListCard,
      AppListRow,
      AppNotificationRow,
      AppTextField,
      AppPhoneField,
      AppProgressSegments,
      AppShimmer,
      AppSkeletonCard,
      AppStatTile,
      AppTrackerTimeline,
      AppUniversityCard,
    ]) {
      expect(find.byType(type), findsWidgets, reason: '$type is not built');
    }

    // Unmounts the animating tree so no ticker outlives the test.
    await tester.pumpWidget(const SizedBox.shrink());
  });

  group('barrel file', () {
    test('never exports src/, directly or through a re-export', () {
      final reached = _reachableExports();
      expect(reached, isNotEmpty, reason: 'no exports found');
      final srcExports = reached.values
          .expand((uris) => uris)
          .where(_isSrc)
          .toList();
      expect(srcExports, isEmpty);
    });

    test('exports every public file in lib/core/widgets/', () {
      final public = _publicFiles();
      expect(public, isNotEmpty, reason: 'no component files found');
      final missing = public.difference(_reachableExports().keys.toSet());
      expect(
        missing,
        isEmpty,
        reason: 'add these to $_widgetsDir/$_barrelName',
      );
    });

    test('exports each file once', () {
      final duplicates = {
        for (final MapEntry(:key, :value) in _reachableExports().entries)
          if (value.length > 1) key: value,
      };
      expect(duplicates, isEmpty);
    });
  });
}
