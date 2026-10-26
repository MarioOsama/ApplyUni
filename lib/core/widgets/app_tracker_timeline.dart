import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_icon_sizes.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/theme/app_radii.dart';
import 'package:apply_uni_app/core/theme/app_sizes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_strokes.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/app_tracker_step.dart';
import 'package:flutter/material.dart';

/// An application's status as a vertical timeline of steps in a white card
/// (C:TrackerTimeline, FR-024).
///
/// Steps before [current] are done: a check on the step's plumage colour,
/// joined to the next step by a gradient into that step's colour. The
/// current step is a solid dot with an Apricot Tint halo and the optional
/// [note] under it. Later steps are empty rings with a Slate label and no
/// date. Plumage is one of the two places FR-003 allows those colours.
class AppTrackerTimeline extends StatelessWidget {
  /// Creates a timeline of [steps] with [current] as the step in progress.
  ///
  /// [current] is clamped to 0…`steps.length` rather than asserted, because
  /// it comes from server data (spec edge case "Out-of-range tracker
  /// values"). `steps.length` means every step is done, as the export's
  /// `current` editor allows: there is then no current step and no note.
  ///
  /// [steps] must not be empty; that is asserted in [build], because a
  /// List's length can't be read in a const constructor's assert.
  const AppTrackerTimeline({
    required this.steps,
    required this.current,
    this.note,
    super.key,
  });

  /// The steps in order. More than five reuse the plumage colours in order.
  final List<AppTrackerStep> steps;

  /// The index of the step in progress; clamped to 0…`steps.length`.
  final int current;

  /// Guidance shown under the current step on Apricot Tint
  /// (caller-localized). Hidden when null or empty.
  final String? note;

  @override
  Widget build(BuildContext context) {
    assert(steps.isNotEmpty, 'a timeline needs at least one step');
    final currentIndex = current.clamp(0, steps.length);
    final plumage = context.appColors.plumage;
    final noteText = note;
    // A Container, not a DecoratedBox, so the hairline border insets the
    // content as the export's border-box does.
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: Border.all(color: AppColors.line, width: AppStrokes.hairline),
        borderRadius: AppRadii.cardLargeBorder,
      ),
      // The 6 at the bottom adds to the last step's 18 gap, as in the
      // export, so the card ends 24 below the last label.
      padding: EdgeInsetsDirectional.only(
        top: AppSpacing.s18,
        start: AppSpacing.s16,
        end: AppSpacing.s16,
        bottom: AppSpacing.s6,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < steps.length; i++)
            _TrackerStepRow(
              step: steps[i],
              state: i < currentIndex
                  ? _StepState.done
                  : i == currentIndex
                  ? _StepState.current
                  : _StepState.upcoming,
              color: plumage[i % plumage.length],
              nextColor: plumage[(i + 1) % plumage.length],
              isLast: i == steps.length - 1,
              note: i == currentIndex && noteText != null && noteText != ''
                  ? noteText
                  : null,
            ),
        ],
      ),
    );
  }
}

enum _StepState { done, current, upcoming }

/// One step: the dot and its connector on the start side, the label, date
/// and note on the end side.
class _TrackerStepRow extends StatelessWidget {
  const _TrackerStepRow({
    required this.step,
    required this.state,
    required this.color,
    required this.nextColor,
    required this.isLast,
    required this.note,
  });

  final AppTrackerStep step;
  final _StepState state;
  final Color color;
  final Color nextColor;
  final bool isLast;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // The state is shown only by the dot, so a screen reader hears it in
    // the step's label instead: one node per step reading the state label,
    // then the date and the note. The label carries the step's name, so
    // the visible name is excluded below to avoid reading it twice.
    final stateLabel = switch (state) {
      _StepState.done => l10n.timelineStepDoneLabel(step.label),
      _StepState.current => l10n.timelineStepCurrentLabel(step.label),
      _StepState.upcoming => l10n.timelineStepUpcomingLabel(step.label),
    };
    return MergeSemantics(
      child: Semantics(
        label: stateLabel,
        // IntrinsicHeight lets the connector stretch to the content's
        // height, as the export's flex column does, while keeping its 20
        // minimum.
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Decorative: the state label above already says what the
              // dot, check and connector show.
              ExcludeSemantics(
                child: Column(
                  children: [
                    _dot(context),
                    if (!isLast)
                      Expanded(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: AppSizes.timelineConnectorMin,
                          ),
                          child: SizedBox(
                            width: AppSizes.timelineConnector,
                            child: DecoratedBox(decoration: _connector()),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              SizedBox(width: AppSpacing.s14),
              Expanded(
                child: Padding(
                  padding: EdgeInsetsDirectional.only(bottom: AppSpacing.s18),
                  child: _content(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dot(BuildContext context) {
    final size = AppSizes.timelineDot;
    final decoration = switch (state) {
      _StepState.done => BoxDecoration(color: color, shape: BoxShape.circle),
      // The halo is drawn outside the dot, like the export's spread
      // box-shadow, so it takes no layout space and the 14 gap holds.
      _StepState.current => BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: context.appColors.warningSurface,
          width: AppSizes.timelineHalo,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      _StepState.upcoming => BoxDecoration(
        color: AppColors.white,
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.controlSoft,
          width: AppStrokes.checkbox,
        ),
      ),
    };
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: decoration,
        child: state == _StepState.done
            ? Center(
                child: Icon(
                  AppIcons.check,
                  size: AppIconSizes.inlineSmall,
                  color: AppColors.white,
                ),
              )
            : null,
      ),
    );
  }

  // Vertical, so it needs no mirroring in RTL.
  BoxDecoration _connector() => state == _StepState.done
      ? BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color, nextColor],
          ),
        )
      : const BoxDecoration(color: AppColors.line);

  Widget _content(BuildContext context) {
    final text = context.appText;
    final secondary = context.appColors.textSecondary;
    final labelStyle = switch (state) {
      _StepState.done => text.timelineStepDone,
      _StepState.current => text.timelineStepCurrent,
      _StepState.upcoming => text.timelineStep.copyWith(color: secondary),
    };
    final date = step.date;
    final showDate =
        state != _StepState.upcoming && date != null && date.isNotEmpty;
    final noteText = note;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _onDotLine(
                // Read through the row's state label instead.
                ExcludeSemantics(child: Text(step.label, style: labelStyle)),
              ),
            ),
            if (showDate) ...[
              SizedBox(width: AppSpacing.s8),
              _onDotLine(
                Text(date, style: text.caption.copyWith(color: secondary)),
              ),
            ],
          ],
        ),
        if (noteText != null) ...[
          SizedBox(height: AppSpacing.s8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: context.appColors.warningSurface,
              borderRadius: AppRadii.bubbleBorder,
            ),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: AppSpacing.s14,
                vertical: AppSpacing.s12,
              ),
              child: Text(
                noteText,
                style: text.bodyNote.copyWith(color: AppColors.navy),
              ),
            ),
          ),
        ],
      ],
    );
  }

  // The export gives the label and date a 28 line height so they centre on
  // the dot. A min-height box does the same without fixing the line height,
  // which would clip text at a 1.3 scale; a wrapped label grows downward
  // and the date stays on its first line.
  Widget _onDotLine(Widget child) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: AppSizes.timelineDot),
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: child,
    ),
  );
}
