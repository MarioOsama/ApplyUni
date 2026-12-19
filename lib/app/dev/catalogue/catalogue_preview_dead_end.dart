import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/theme/app_text_styles.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// What a Catalogue screens entry shows for a link out of its screen (a
/// university card, Sign in, "See every programme"): the location it would
/// open in the app, which the preview doesn't (spec 005, T074). Back
/// returns to the screen, or closes the entry when nothing is under it.
class CataloguePreviewDeadEnd extends StatelessWidget {
  /// Creates the page for [location].
  const CataloguePreviewDeadEnd({required this.location, super.key});

  /// The location the tap would open.
  final String location;

  void _back(BuildContext context) {
    final router = GoRouter.of(context);
    if (router.canPop()) {
      router.pop();
    } else {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      navBar: AppAppBar.back(
        title: 'Not in the preview',
        onBack: () => _back(context),
      ),
      body: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          vertical: AppSpacing.screenMargin,
        ),
        child: Text(
          'In the app, this opens $location. The Catalogue screens show '
          'one screen at a time.',
          style: context.appText.body,
        ),
      ),
    );
  }
}
