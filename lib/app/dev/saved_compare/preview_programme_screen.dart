import 'dart:async';

import 'package:apply_uni_app/app/dev/compare/compare_preview_kit.dart';
import 'package:apply_uni_app/app/dev/saved/saved_preview_kit.dart';
import 'package:apply_uni_app/app/dev/saved_compare/preview_scenario.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/domain/entities/programme.dart';
import 'package:apply_uni_app/features/catalogue/presentation/bloc/programme_details_cubit.dart';
import 'package:apply_uni_app/features/catalogue/presentation/catalogue_slots.dart';
import 'package:apply_uni_app/features/catalogue/presentation/pages/programme_details_page.dart';
import 'package:apply_uni_app/features/compare/presentation/bloc/compare_button_cubit.dart';
import 'package:apply_uni_app/features/compare/presentation/widgets/compare_button.dart';
import 'package:apply_uni_app/features/saved/presentation/bloc/heart_cubit.dart';
import 'package:apply_uni_app/features/saved/presentation/widgets/heart_button.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// P.1 of a preview entry, with the heart (F.7 – F.9) and the compare
/// button (C.4, C.5) in their slots (spec 006, T079).
///
/// The slots are filled as the app layer fills them, from the entry's own
/// kits: a signed-in student's heart reads a [HeartCubit]; a guest's asks
/// for an account with F.9's sheet. Which of the two is the entry's
/// choice, not the app's session. Once the programme has loaded it runs
/// [action], as a tap would.
class PreviewProgrammeScreen extends StatefulWidget {
  /// Creates the screen for programme [programmeId].
  const PreviewProgrammeScreen({
    required this.saved,
    required this.compare,
    required this.scenario,
    required this.programmeId,
    required this.action,
    super.key,
  });

  /// The entry's Saved list.
  final SavedPreviewKit saved;

  /// The entry's comparison and catalogue.
  final ComparePreviewKit compare;

  /// What the entry sets up.
  final PreviewScenario scenario;

  /// The programme to open.
  final int programmeId;

  /// What to do once the programme is on screen.
  final PreviewAction action;

  @override
  State<PreviewProgrammeScreen> createState() => _PreviewProgrammeScreenState();
}

class _PreviewProgrammeScreenState extends State<PreviewProgrammeScreen> {
  late final ProgrammeDetailsCubit _details = widget.compare.programmeCubit();
  late final CompareButtonCubit _button = widget.compare.buttonCubit();
  // A guest has none: nothing of a guest's reaches the Saved list.
  late final HeartCubit? _heart = widget.scenario.signedIn
      ? widget.saved.heartCubit(widget.programmeId)
      : null;

  @override
  void initState() {
    super.initState();
    unawaited(_details.load(widget.programmeId));
    final heart = _heart;
    if (heart != null) unawaited(heart.init());
    unawaited(_run());
  }

  @override
  void dispose() {
    unawaited(_details.close());
    unawaited(_button.close());
    final heart = _heart;
    if (heart != null) unawaited(heart.close());
    super.dispose();
  }

  Future<void> _run() async {
    if (widget.action == PreviewAction.none) return;
    if (_details.state.status != CatalogueStatus.success) {
      await _details.stream.firstWhere(
        (state) => state.status == CatalogueStatus.success,
      );
    }
    // The slots appear with the programme; a message shown before they
    // listen would be missed.
    await WidgetsBinding.instance.endOfFrame;
    final heart = _heart;
    if (heart != null && !heart.state.enabled) {
      await heart.stream.firstWhere((state) => state.enabled);
    }
    final programme = _details.state.programme;
    if (!mounted || programme == null) return;
    switch (widget.action) {
      case PreviewAction.tapHeart when heart != null:
        unawaited(heart.toggle(programme));
      case PreviewAction.tapCompare:
        unawaited(_button.toggle(programme));
      case PreviewAction.openSheet:
        unawaited(_askToSave(context, programme));
      case PreviewAction.tapHeart ||
          PreviewAction.none ||
          PreviewAction.removeFirst ||
          PreviewAction.saveExtra ||
          PreviewAction.pick ||
          PreviewAction.pickAndCompare ||
          PreviewAction.onlyDifferences:
        break;
    }
  }

  // F.9, with the copy and the choices `requireAccount` gives it.
  Future<void> _askToSave(BuildContext context, Programme programme) async {
    final l10n = context.l10n;
    final router = GoRouter.of(context);
    final name = ltr(programme.name);
    final choice = await showAppAccountPromptSheet(
      context,
      title: l10n.savedPromptTitle,
      message: l10n.savedPromptMessage(name),
      signInLabel: l10n.guestPromptSignIn,
      createAccountLabel: l10n.accountPromptCreateAccount,
      stayLabel: l10n.savedPromptNotNow,
      closeLabel: l10n.actionClose,
      icon: AppIcons.heart,
      emphasis: name,
    );
    final path = switch (choice) {
      AccountPromptChoice.signIn => AppRoutes.signInPath,
      AccountPromptChoice.createAccount => AppRoutes.signUpPath,
      null => null,
    };
    if (path != null) unawaited(router.push(path));
  }

  Widget _heartSlot(BuildContext context, Programme programme) {
    final router = GoRouter.of(context);
    return _heart == null
        ? HeartButton.guest(
            programme: programme,
            onGuestTap: () => unawaited(_askToSave(context, programme)),
          )
        : HeartButton(
            programme: programme,
            onViewSaved: () => router.go(AppRoutes.savedPath),
          );
  }

  Widget _compareSlot(BuildContext context, Programme programme) {
    final router = GoRouter.of(context);
    return CompareButton(
      programme: programme,
      onViewComparison: () => unawaited(router.push(AppRoutes.comparePath)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final heart = _heart;
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProgrammeDetailsCubit>.value(value: _details),
        BlocProvider<CompareButtonCubit>.value(value: _button),
        if (heart != null) BlocProvider<HeartCubit>.value(value: heart),
      ],
      child: CatalogueSlots(
        programmeBarLeading: _heartSlot,
        programmeHeroAction: _compareSlot,
        child: const ProgrammeDetailsPage(),
      ),
    );
  }
}
