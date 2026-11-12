import 'dart:async';

import 'package:apply_uni_app/app/dev/compare/compare_preview_kit.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_scenario.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/pages/compare_page.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The comparison of a preview entry (C.1 – C.3, C.6; spec 006, T079): the
/// real page over the entry's comparison, refreshed against its stub
/// catalogue once it is on screen, as its route does.
///
/// [signedIn] is the entry's choice, not the app's session: it decides
/// whether C.6 offers "Open Saved".
class PreviewCompareScreen extends StatefulWidget {
  /// Creates the screen over [compare]'s comparison.
  const PreviewCompareScreen({
    required this.compare,
    required this.signedIn,
    required this.action,
    super.key,
  });

  /// The entry's comparison and catalogue.
  final ComparePreviewKit compare;

  /// Whether the student is signed in.
  final bool signedIn;

  /// What to do once the page is on screen: [PreviewAction.onlyDifferences]
  /// or nothing.
  final PreviewAction action;

  @override
  State<PreviewCompareScreen> createState() => _PreviewCompareScreenState();
}

class _PreviewCompareScreenState extends State<PreviewCompareScreen> {
  late final CompareCubit _cubit = widget.compare.compareCubit();

  @override
  void initState() {
    super.initState();
    // After the first frame: a notice from the refresh would otherwise
    // come before the page listens, and be missed.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_cubit.refresh());
      if (widget.action == PreviewAction.onlyDifferences) {
        _cubit.setOnlyDifferences(value: true);
      }
    });
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CompareCubit>.value(
      value: _cubit,
      child: ComparePage(
        onOpenSaved: widget.signedIn
            ? () => GoRouter.of(context).go(AppRoutes.savedPath)
            : null,
      ),
    );
  }
}
