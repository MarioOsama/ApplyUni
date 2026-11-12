import 'dart:async';

import 'package:apply_uni_app/app/dev/apply/apply_preview_entry.dart';
import 'package:apply_uni_app/app/dev/apply/apply_preview_kinds.dart';
import 'package:apply_uni_app/app/router/apply_routes.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/apply_form_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/bloc/review_cubit.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/apply_action.dart';
import 'package:apply_uni_app/features/apply/presentation/widgets/selection_sheet.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/university_details_cubit.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What an entry does by itself once its screen has loaded (spec 006,
/// T079), as the student's tap would. Run it from an `ApplyPreviewTrigger`
/// under the screen's providers.
Future<void> runApplyPreviewOpening(
  BuildContext context,
  ApplyPreviewEntry entry,
) async {
  switch (entry.opening) {
    case ApplyPreviewOpening.none:
      return;
    case ApplyPreviewOpening.apply:
      await _apply(context);
    case ApplyPreviewOpening.sheet:
      await _afterUniversity(
        context,
        (context) => showSelectionSheet(context, onContinue: continueToApply),
      );
    case ApplyPreviewOpening.continueApplying:
      await _afterUniversity(context, continueToApply);
    case ApplyPreviewOpening.validate:
      final form = context.read<ApplyFormCubit>();
      if (entry.form == ApplyPreviewForm.rejected) {
        // A valid form the server then rejected (FR-016).
        form.serverRejected({ApplyField.fullName, ApplyField.phone});
      } else {
        form.submit();
      }
    case ApplyPreviewOpening.send:
      final review = context.read<ReviewCubit>();
      await review.init();
      await review.send();
  }
}

// P.1 has loaded: Apply is tapped on its programme.
Future<void> _apply(BuildContext context) async {
  final cubit = context.read<ProgrammeDetailsCubit>();
  await _until(cubit, (state) => state.status == CatalogueStatus.success);
  final programme = cubit.state.programme;
  if (programme == null || !context.mounted) return;
  await startApplying(context, programme);
}

// U.7 has loaded: the sheet, or the sheet's Continue, opens over it.
Future<void> _afterUniversity(
  BuildContext context,
  FutureOr<void> Function(BuildContext context) open,
) async {
  final cubit = context.read<UniversityDetailsCubit>();
  await _until(cubit, (state) => state.status == CatalogueStatus.success);
  if (context.mounted) await open(context);
}

Future<void> _until<S>(BlocBase<S> bloc, bool Function(S state) test) async {
  if (!test(bloc.state)) await bloc.stream.firstWhere(test);
  // One more frame, so the page is drawn before a sheet opens over it.
  final drawn = Completer<void>();
  WidgetsBinding.instance.addPostFrameCallback((_) => drawn.complete());
  await drawn.future;
}
