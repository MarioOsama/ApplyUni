import 'dart:async';

import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/extensions/step_counter_l10n.dart';
import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_colors_extension.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/apply_form_fields.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/apply_programme_card.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/pick_home_country.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Opens Review. It completes when the student comes back, with the fields
/// the server rejected when Review sent them back for those (FR-016), else
/// null.
typedef OpenReview = Future<Set<ApplyField>?> Function();

/// The application form (AP.7, step 1 of 2; AP.8 with its messages): the
/// programme card, the full name, the phone with its country code, the
/// student's country, the account note, and Review (spec 006 US4, FR-011,
/// FR-012, FR-012a).
///
/// It reads [ApplyFormCubit] from its route. Navigation is passed in, so
/// the page depends on no router: [onClose] is the ×, [onReview] opens
/// Review once every field is valid.
class ApplyFormPage extends StatefulWidget {
  /// Creates the page.
  const ApplyFormPage({
    required this.onClose,
    required this.onReview,
    super.key,
  });

  /// The form's step, of [steps] (form, then Review).
  static const int step = 1;

  /// How many steps the application has.
  static const int steps = 2;

  /// The ×: back to what opened the form, or Explore.
  final VoidCallback onClose;

  /// Opens Review.
  final OpenReview onReview;

  @override
  State<ApplyFormPage> createState() => _ApplyFormPageState();
}

class _ApplyFormPageState extends State<ApplyFormPage> {
  late final ApplyFieldControls _controls = ApplyFieldControls(
    context.read<ApplyFormCubit>().state,
  );
  // Set while Review is open, so a quick second tap can't open it twice.
  bool _reviewing = false;

  ApplyFormCubit get _cubit => context.read<ApplyFormCubit>();

  @override
  void dispose() {
    _controls.dispose();
    super.dispose();
  }

  Future<void> _review() async {
    if (_reviewing) return;
    if (!_cubit.submit()) {
      _focusFirstToFix();
      return;
    }
    FocusScope.of(context).unfocus();
    _reviewing = true;
    try {
      final rejected = await widget.onReview();
      if (!mounted || rejected == null) return;
      _cubit.serverRejected(rejected);
      _focusFirstToFix();
    } finally {
      _reviewing = false;
    }
  }

  void _focusFirstToFix() {
    final field = _cubit.state.fieldsToFix.firstOrNull;
    if (field == null) return;
    _controls.focus[field]?.requestFocus();
    // A text field scrolls itself into view when focused; the Country
    // field is not one, so every field is kept in view the same way.
    final target = _controls.keys[field]?.currentContext;
    if (target != null) unawaited(Scrollable.ensureVisible(target));
  }

  Future<void> _pickHomeCountry() async {
    final picked = await pickHomeCountry(context, cubit: _cubit);
    if (picked != null && mounted) _cubit.homeCountrySelected(picked);
  }

  Future<void> _pickCountry() async {
    final state = _cubit.state;
    final catalog = state.catalog;
    if (catalog == null) return;
    final picked = await pickCountryCode(
      context,
      catalog: catalog,
      selected: state.country,
    );
    if (picked != null && mounted) _cubit.selectCountry(picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = context.appText;
    return BlocBuilder<ApplyFormCubit, ApplyFormState>(
      builder: (context, state) {
        final selection = state.selection;
        final toFix = state.fieldsToFix;
        return AppScaffold(
          navBar: AppAppBar.modal(
            title: l10n.applyYourApplication,
            close: true,
            onBack: widget.onClose,
            trailing: l10n.stepCounterLtr(
              ApplyFormPage.step,
              ApplyFormPage.steps,
            ),
          ),
          actionBar: AppActionBar.primary(
            label: l10n.applyReview,
            onPressed: () => unawaited(_review()),
          ),
          body: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              vertical: AppSpacing.s20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (toFix.isNotEmpty) ...[
                  AppBanner.error(
                    title: l10n.applyFixCount(toFix.length),
                    body: state.onlyPhoneMissing
                        ? l10n.applyFixPhoneEmpty
                        : l10n.applyFixFields,
                  ),
                  SizedBox(height: AppSpacing.s16),
                ],
                if (selection != null)
                  ApplyProgrammeCard(
                    programme: selection.subject.name,
                    count: selection.count,
                  ),
                SizedBox(height: AppSpacing.sectionGap),
                Semantics(
                  header: true,
                  child: Text(
                    l10n.applyYourDetails,
                    style: text.heading.copyWith(
                      color: context.appColors.textPrimary,
                    ),
                  ),
                ),
                SizedBox(height: AppSpacing.s16),
                ApplyFormFields(
                  state: state,
                  controls: _controls,
                  onCountryCode: state.catalog == null
                      ? null
                      : () => unawaited(_pickCountry()),
                  onHomeCountry: () => unawaited(_pickHomeCountry()),
                ),
                SizedBox(height: AppSpacing.s16),
                Text(
                  l10n.applyAccountNote,
                  style: text.bodySmallLoose.copyWith(color: AppColors.slate),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
