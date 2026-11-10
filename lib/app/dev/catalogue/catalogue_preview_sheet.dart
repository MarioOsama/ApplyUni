import 'dart:async';

import 'package:apply_uni_app/app/router/account_prompt.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/require_account.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_text.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens a sheet over a Catalogue screens entry's [child] once its screen
/// has loaded (spec 005, T074), as the screen's own tap would:
///
/// - [CataloguePreviewSheet.level]: U.7's level sheet, token-drawn after
///   G.8 (plan Complexity Tracking), with the same items as U.7's
///   selector;
/// - [CataloguePreviewSheet.account]: G.3, through the app's
///   `requireAccount` with P.1's copy, for the entry's guest.
class CataloguePreviewSheet extends StatefulWidget {
  /// U.7's level sheet over [child], once [cubit] has the levels.
  const CataloguePreviewSheet.level({
    required UniversityDetailsCubit cubit,
    required this.child,
    super.key,
  }) : _university = cubit,
       _programme = null;

  /// G.3 over [child], once [cubit] has the programme.
  const CataloguePreviewSheet.account({
    required ProgrammeDetailsCubit cubit,
    required this.child,
    super.key,
  }) : _programme = cubit,
       _university = null;

  /// The screen under the sheet.
  final Widget child;

  final UniversityDetailsCubit? _university;
  final ProgrammeDetailsCubit? _programme;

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
    final programme = widget._programme;
    if (university != null) {
      await _until(
        university,
        (state) =>
            state.status == CatalogueStatus.success && state.levels.isNotEmpty,
      );
      await _afterFrame();
      if (mounted) await _levelSheet(university);
    } else if (programme != null) {
      await _until(
        programme,
        (state) =>
            state.status == CatalogueStatus.success && state.programme != null,
      );
      await _afterFrame();
      if (mounted) await _accountSheet(programme);
    }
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

  Future<void> _accountSheet(ProgrammeDetailsCubit cubit) async {
    final l10n = context.l10n;
    final state = cubit.state;
    // Safe: _open waited for the programme.
    final programme = state.programme!;
    await requireAccount(
      context,
      returnTo: AppRoutes.applyLocation(programme.id, programme.university.id),
      prompt: AccountPrompt(
        title: l10n.applyPromptTitle,
        message: l10n.applyPromptMessage(
          isolate(programme.name),
          isolate(state.university?.name ?? programme.university.name),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
