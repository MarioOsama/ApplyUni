import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens a sheet over a Catalogue screens entry's [child] once its screen
/// has loaded (spec 005, T074), as the screen's own tap would:
///
/// - [CataloguePreviewSheet.level]: U.7's level sheet, token-drawn after
///   G.8 (plan Complexity Tracking), with the same items as U.7's
///   selector.
///
/// P.1's G.3 went with spec 006: P.1's Apply no longer asks a guest to sign
/// in.
class CataloguePreviewSheet extends StatefulWidget {
  /// U.7's level sheet over [child], once [cubit] has the levels.
  const CataloguePreviewSheet.level({
    required UniversityDetailsCubit cubit,
    required this.child,
    super.key,
  }) : _university = cubit;

  /// The screen under the sheet.
  final Widget child;

  final UniversityDetailsCubit _university;

  @override
  State<CataloguePreviewSheet> createState() => _CataloguePreviewSheetState();
}

class _CataloguePreviewSheetState extends State<CataloguePreviewSheet> {
  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    final university = widget._university;
    await _until(
      university,
      (state) =>
          state.status == CatalogueStatus.success && state.levels.isNotEmpty,
    );
    await _afterFrame();
    if (mounted) await _levelSheet(university);
  }

  static Future<void> _until<S>(BlocBase<S> bloc, bool Function(S) test) =>
      test(bloc.state) ? Future.value() : bloc.stream.firstWhere(test);

  static Future<void> _afterFrame() {
    final done = Completer<void>();
    WidgetsBinding.instance.addPostFrameCallback((_) => done.complete());
    return done.future;
  }

  // 0 stands for "All levels": the sheet answers null when dismissed.
  Future<void> _levelSheet(UniversityDetailsCubit cubit) async {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context);
    final state = cubit.state;
    final picked = await showAppPickerSheet<int>(
      context,
      title: l10n.levelSheetTitle,
      items: [
        AppPickerItem(value: 0, label: l10n.levelAll),
        for (final level in state.levels)
          AppPickerItem(
            value: level.id,
            label: CatalogueText.levelName(level, locale),
          ),
      ],
      selected: state.section.levelId ?? 0,
      closeLabel: l10n.actionClose,
    );
    if (picked != null) await cubit.selectLevel(picked == 0 ? null : picked);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
