import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/selection.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/selection_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_sheet_programme.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_sheet_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// What Continue on the selection sheet does, with the context that opened
/// the sheet: the form for a student, "Sign in to apply" for a guest
/// (FR-010; wired by the app layer, US4 and US6).
typedef SelectionContinue = FutureOr<void> Function(BuildContext context);

/// How the selection sheet was left, other than by a dismissal.
enum SelectionSheetAction {
  /// Change: find another programme (US3 #4).
  change,

  /// Add universities: back to Pick universities (US2 #4).
  addUniversities,

  /// Continue · {n} universities.
  continueApplying,
}

/// Opens the selection sheet (AP.6) over the whole screen and carries out
/// what the student chose once it has closed: Change goes to Explore, Add
/// universities opens Pick universities, Continue calls [onContinue] (with
/// none, Continue only closes the sheet).
///
/// [context] must be under a [SelectionCubit]: the sheet sits on the root
/// navigator, outside the page's providers, so it is handed the same one.
Future<void> showSelectionSheet(
  BuildContext context, {
  SelectionContinue? onContinue,
}) async {
  final cubit = context.read<SelectionCubit>();
  unawaited(cubit.loadLabels());
  final action = await showModalBottomSheet<SelectionSheetAction>(
    context: context,
    // Over the whole screen, the tab bar included, as AP.6 draws it.
    useRootNavigator: true,
    // A large text scale scrolls the universities instead of cutting them.
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: AppRadii.sheet),
    ),
    clipBehavior: Clip.antiAlias,
    barrierLabel: context.l10n.actionClose,
    builder: (_) => BlocProvider<SelectionCubit>.value(
      value: cubit,
      child: const SelectionSheet(),
    ),
  );
  if (action == null || !context.mounted) return;
  switch (action) {
    case SelectionSheetAction.change:
      context.go(AppRoutes.explorePath);
    case SelectionSheetAction.addUniversities:
      unawaited(context.push(AppRoutes.pickUniversitiesPath));
    case SelectionSheetAction.continueApplying:
      await onContinue?.call(context);
  }
}

/// "Your application" (AP.6; spec 006 US2, FR-007): the programme with
/// Change, "{n} of 5", each university with a remove button, Add
/// universities while fewer than 5, and Continue · {n} universities.
///
/// The universities scroll; Continue stays at the bottom. Removing the last
/// one clears the selection and closes the sheet (US2 #2). It pops with a
/// [SelectionSheetAction]; open it with [showSelectionSheet].
class SelectionSheet extends StatefulWidget {
  /// Creates the sheet's content.
  const SelectionSheet({super.key});

  @override
  State<SelectionSheet> createState() => _SelectionSheetState();
}

class _SelectionSheetState extends State<SelectionSheet> {
  // The selection the sheet last showed: kept while the sheet closes after
  // the last university went, so it doesn't flash empty.
  Selection? _shown;
  bool _closing = false;

  void _close([SelectionSheetAction? action]) {
    if (_closing) return;
    _closing = true;
    Navigator.of(context).pop(action);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SelectionCubit, SelectionState>(
      listenWhen: (_, after) => after.selection == null,
      listener: (_, _) => _close(),
      builder: (context, state) {
        final selection = _shown = state.selection ?? _shown;
        if (selection == null) return const SizedBox.shrink();
        return _content(context, selection, state);
      },
    );
  }

  Widget _content(
    BuildContext context,
    Selection selection,
    SelectionState state,
  ) {
    final l10n = context.l10n;
    final text = context.appText;
    final colors = context.appColors;
    final cubit = context.read<SelectionCubit>();
    final universities = selection.universities;
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(bottom: AppSpacing.s20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSheetHandle(),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsetsDirectional.only(
                start: AppSpacing.screenMargin + AppSpacing.s4,
                end: AppSpacing.screenMargin + AppSpacing.s4,
                top: AppSpacing.s18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    container: true,
                    header: true,
                    child: Text(
                      l10n.applyYourApplication,
                      style: text.title.copyWith(color: colors.textPrimary),
                    ),
                  ),
                  SizedBox(height: AppSpacing.s12),
                  SelectionSheetProgramme(
                    programme: selection.subject,
                    labels: state.labels,
                    onChange: () => _close(SelectionSheetAction.change),
                  ),
                  SizedBox(height: AppSpacing.s16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            l10n.applyUniversitiesHeading,
                            style: text.bodyStrong.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                        ),
                      ),
                      Text(
                        // Interpolates the int itself: Western digits in
                        // both languages (tasks rule 6).
                        l10n.applyCountOfFive(selection.count),
                        style: text.bodyNote.copyWith(color: AppColors.slate),
                      ),
                    ],
                  ),
                  SizedBox(height: AppSpacing.s4),
                  for (final (i, offering) in universities.indexed)
                    DecoratedBox(
                      key: ValueKey(offering.universityId),
                      decoration: BoxDecoration(
                        border: i == 0
                            ? null
                            : Border(
                                top: BorderSide(
                                  color: AppColors.line,
                                  width: AppStrokes.hairline,
                                ),
                              ),
                      ),
                      child: SelectionSheetRow(
                        offering: offering,
                        onRemove: () => cubit.remove(offering.universityId),
                      ),
                    ),
                  if (!selection.isFull)
                    AppListRow(
                      title: l10n.applyAddUniversities,
                      leading: const AppRowLeading.icon(AppIcons.plus),
                      trailing: AppRowTrailing.none,
                      accent: true,
                      onTap: () => _close(SelectionSheetAction.addUniversities),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: AppSpacing.screenMargin,
              end: AppSpacing.screenMargin,
              top: AppSpacing.s18,
            ),
            child: AppButton.primary(
              label: l10n.applyContinue(selection.count),
              onPressed: () => _close(SelectionSheetAction.continueApplying),
            ),
          ),
        ],
      ),
    );
  }
}
