import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/extensions/step_counter_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/utils/phone_rules.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/domain/entities/application_draft.dart';
import 'package:apply_uni_app/features/apply/domain/entities/sent_application.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_state.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/pages/apply_form_page.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/already_applied_notice.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/documents_needed_notice.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/review_details_section.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/review_programme_section.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/review_universities_section.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_sheet.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/send_failed_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Review, step 2 of 2 (AP.9; AP.10 sending, AP.11 failed, AP.12 offline;
/// spec 006 US4, FR-013 – FR-016, FR-034).
///
/// It reads [ReviewCubit] from its route, and a `SelectionCubit` for the
/// programme's Edit, which opens the selection sheet without its Continue.
/// Navigation is passed in, so the page depends on no router:
///
/// - [onToForm] goes back to the form: back, the details' Edit, a draft
///   that isn't this student's, and the fields the server rejected
///   (FR-016), which it is given.
/// - [onEditUniversities] opens Pick universities (AP.3).
/// - [onSent] leaves for the Sent screen (AP.13) with what was sent.
/// - [onOpenDocuments] opens My documents over Review; the page waits for it
///   to close and checks the documents again (FR-023c). Review, its cubit
///   and the selection stay as they were.
/// - [onSelectionGone] leaves for Explore when the selection ends here,
///   such as when every university was removed (FR-034).
///
/// While sending, Send, every Edit, back and the system back are locked
/// (AP.10, FR-014).
class ReviewPage extends StatefulWidget {
  /// Creates the page.
  const ReviewPage({
    required this.onToForm,
    required this.onEditUniversities,
    required this.onSent,
    required this.onSelectionGone,
    required this.onOpenDocuments,
    super.key,
  });

  /// Back to the form, with the fields to fix or null.
  final void Function(Set<ApplyField>? rejected) onToForm;

  /// Opens Pick universities.
  final VoidCallback onEditUniversities;

  /// Leaves for the Sent screen.
  final void Function(SentApplication sent) onSent;

  /// Leaves for Explore.
  final VoidCallback onSelectionGone;

  /// Opens My documents; completes when it closes.
  final Future<void> Function() onOpenDocuments;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  // Set once the page leaves, so a later state can't navigate twice.
  bool _left = false;

  ReviewCubit get _cubit => context.read<ReviewCubit>();

  @override
  void initState() {
    super.initState();
    final state = _cubit.state;
    // Opened without the form's draft, or another student's, or with no
    // selection: nothing to review (research R5).
    if (state.selection == null) {
      _leaveAfterFrame(widget.onSelectionGone);
    } else if (state.draft == null) {
      _leaveAfterFrame(() => widget.onToForm(null));
    }
  }

  void _leaveAfterFrame(VoidCallback leave) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _leave(leave);
    });
  }

  void _leave(VoidCallback leave) {
    if (_left) return;
    _left = true;
    leave();
  }

  void _onState(BuildContext context, ReviewState state) {
    final sent = state.sent;
    if (state.status == ReviewStatus.sent && sent != null) {
      _leave(() => widget.onSent(sent));
    } else if (state.selection == null) {
      _leave(widget.onSelectionGone);
    } else if (state.backToForm case final fields?) {
      _leave(() => widget.onToForm(fields));
    }
  }

  // True while My documents is open, so a second tap can't push it twice.
  bool _documentsOpen = false;

  Future<void> _openDocuments() async {
    if (_documentsOpen) return;
    _documentsOpen = true;
    try {
      await widget.onOpenDocuments();
    } finally {
      _documentsOpen = false;
    }
    // The student may have left Review meanwhile (a sign-out).
    if (mounted) await _cubit.recheckDocuments();
  }

  void _showNotice(BuildContext context, ReviewState state) {
    final notice = state.notice;
    if (notice == null) return;
    final l10n = context.l10n;
    showAppSnackbar(
      context,
      message: switch (notice) {
        UniversitiesRemovedNotice(:final count, :final names) =>
          count == 1
              ? l10n.leftCatalogueNotice(ltr(names.single))
              : l10n.applyUniversitiesGone(count),
        ProgrammeLeftNotice(:final name) => l10n.leftCatalogueNotice(
          ltr(name),
        ),
      },
      tone: AppSnackbarTone.neutral,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        // The notice first: removing the last university, or a programme
        // that left, also ends the selection, and the notice must still
        // show (FR-034).
        BlocListener<ReviewCubit, ReviewState>(
          listenWhen: (before, after) =>
              !identical(before.notice, after.notice),
          listener: _showNotice,
        ),
        BlocListener<ReviewCubit, ReviewState>(
          listenWhen: (before, after) =>
              before.status != after.status ||
              before.selection != after.selection ||
              before.backToForm != after.backToForm,
          listener: _onState,
        ),
      ],
      child: BlocBuilder<ReviewCubit, ReviewState>(
        builder: (context, state) => PopScope(
          canPop: !state.isLocked,
          child: _ReviewView(
            state: state,
            onBack: () => _leave(() => widget.onToForm(null)),
            onEditUniversities: widget.onEditUniversities,
            onSend: () => unawaited(_cubit.send()),
            onOpenDocuments: () => unawaited(_openDocuments()),
          ),
        ),
      ),
    );
  }
}

class _ReviewView extends StatelessWidget {
  const _ReviewView({
    required this.state,
    required this.onBack,
    required this.onEditUniversities,
    required this.onSend,
    required this.onOpenDocuments,
  });

  final ReviewState state;
  final VoidCallback onBack;
  final VoidCallback onEditUniversities;
  final VoidCallback onSend;
  final VoidCallback onOpenDocuments;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final selection = state.selection;
    final draft = state.draft;
    final locked = state.isLocked;
    final retry =
        state.status == ReviewStatus.failed ||
        state.status == ReviewStatus.offline;
    final count = selection?.count ?? 0;
    return AppScaffold(
      navBar: AppAppBar.modal(
        title: l10n.applyReviewTitle,
        onBack: locked ? null : onBack,
        trailing: l10n.stepCounterLtr(
          ApplyFormPage.steps,
          ApplyFormPage.steps,
        ),
      ),
      actionBar: AppActionBar.primary(
        label: retry ? l10n.applyTryAgain : l10n.applySendTo(count),
        isLoading: locked,
        // No Send while the documents are missing (FR-023a).
        onPressed: selection == null || draft == null || state.needsDocuments
            ? null
            : onSend,
      ),
      body: selection == null || draft == null
          ? const SizedBox.shrink()
          : Padding(
              padding: EdgeInsetsDirectional.symmetric(
                vertical: AppSpacing.s20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state.needsDocuments) ...[
                    DocumentsNeededNotice(
                      missing: state.documentsMissing ?? const {},
                      onOpenDocuments: onOpenDocuments,
                    ),
                    SizedBox(height: AppSpacing.sectionGap),
                  ] else if (retry) ...[
                    SendFailedBanner(
                      offline: state.status == ReviewStatus.offline,
                    ),
                    SizedBox(height: AppSpacing.sectionGap),
                  ],
                  if (state.alreadyApplied.isNotEmpty) ...[
                    AlreadyAppliedNotice(
                      universityNames: [
                        for (final o in selection.universities)
                          if (state.alreadyApplied.contains(o.universityId))
                            o.universityName,
                      ],
                    ),
                    SizedBox(height: AppSpacing.sectionGap),
                  ],
                  ReviewProgrammeSection(
                    programme: selection.subject,
                    labels: state.labels,
                    onEdit: locked
                        ? null
                        : () => unawaited(showSelectionSheet(context)),
                  ),
                  SizedBox(height: AppSpacing.sectionGap),
                  ReviewUniversitiesSection(
                    universities: selection.universities,
                    alreadyApplied: state.alreadyApplied,
                    onEdit: locked ? null : onEditUniversities,
                  ),
                  SizedBox(height: AppSpacing.sectionGap),
                  ReviewDetailsSection(
                    fullName: draft.fullName.trim(),
                    phone: _phone(draft),
                    country: _country(context, state, draft),
                    onEdit: locked ? null : onBack,
                  ),
                  SizedBox(height: AppSpacing.s16),
                  Text(
                    l10n.applyNextSteps,
                    style: context.appText.bodySmallLoose.copyWith(
                      color: AppColors.slate,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  // The country the application is for, named in the shown language from
  // the app's catalogue; its code until the catalogue has loaded, or when it
  // has no name for it.
  static String _country(
    BuildContext context,
    ReviewState state,
    ApplicationDraft draft,
  ) {
    final iso = draft.effectiveCountryIso;
    return state.countryNames
            ?.byIso(iso)
            ?.name(Localizations.localeOf(context)) ??
        iso;
  }

  // As it will be sent, written for reading; the digits as typed when the
  // draft no longer makes a valid number (the send then returns to the
  // form).
  static String _phone(ApplicationDraft draft) =>
      PhoneRules.display(draft.countryIso, draft.phoneDigits) ??
      '+${PhoneRules.dialCodeOf(draft.countryIso)} ${draft.phoneDigits}';
}
