import 'package:apply_uni_app/app/dev/gallery/gallery_cubit.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_frame.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_sections.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_state.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The dev-only component gallery at `/dev/gallery` (US4, FR-039).
///
/// It shows every token and component in every state. The nav bar's action
/// switches the gallery between English and Arabic, and the chips under it
/// between text scale 1.0 and 1.3. Both change only the specimens, through
/// [GalleryFrame]: the page's own chrome and the app's `LocaleCubit` stay
/// as they are. English literals throughout (R15); dev builds only.
class GalleryPage extends StatelessWidget {
  /// Creates the gallery page; it needs a [GalleryCubit] above it.
  const GalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<GalleryCubit>();
    return BlocBuilder<GalleryCubit, GalleryState>(
      builder: (context, state) => AppScaffold(
        navBar: AppAppBar.modal(
          title: 'Component gallery',
          close: true,
          onBack: () => _close(context),
          // Names the language a tap switches to.
          actionLabel: state.isArabic ? 'EN' : 'AR',
          onAction: cubit.toggleLocale,
        ),
        top: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            children: [
              // Both chips keep a callback: a null one would draw the
              // selected chip disabled (contract rule 3). Tapping the
              // selected one does nothing.
              AppChip.sm(
                label: 'Text 1.0×',
                selected: !state.isLargeScale,
                onSelected: (_) {
                  if (state.isLargeScale) cubit.toggleTextScale();
                },
              ),
              AppChip.sm(
                label: 'Text 1.3×',
                selected: state.isLargeScale,
                onSelected: (_) {
                  if (!state.isLargeScale) cubit.toggleTextScale();
                },
              ),
            ],
          ),
        ),
        // The list scrolls itself and builds sections lazily: the gallery
        // is long, and each section is heavy.
        scrollable: false,
        body: GalleryFrame(
          state: state,
          child: ListView.builder(
            padding: EdgeInsetsDirectional.symmetric(
              vertical: AppSpacing.sectionGap,
            ),
            itemCount: gallerySections.length,
            itemBuilder: (_, index) => gallerySections[index].build(),
          ),
        ),
      ),
    );
  }

  // Opened by a deep link there is nothing to pop, so close goes home.
  void _close(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.homePath);
    }
  }
}
