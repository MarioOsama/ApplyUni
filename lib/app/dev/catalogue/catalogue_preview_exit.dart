import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:flutter/widgets.dart';

/// Where a Catalogue screens entry's own router keeps Explore's place: a
/// screen's back (a pop, or a `go` to Explore) lands here, which closes the
/// entry (spec 005, T074).
///
/// It sits under the screen from the start, built offstage, so it closes
/// the entry only once it becomes the current route.
class CataloguePreviewExit extends StatefulWidget {
  /// Creates the exit.
  const CataloguePreviewExit({super.key});

  @override
  State<CataloguePreviewExit> createState() => _CataloguePreviewExitState();
}

class _CataloguePreviewExitState extends State<CataloguePreviewExit> {
  bool _left = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // ModalRoute.of rebuilds this when the route becomes current.
    if (_left || !(ModalRoute.of(context)?.isCurrent ?? false)) return;
    _left = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // The app's navigator, whose top route is the entry.
      if (mounted) Navigator.of(context, rootNavigator: true).pop();
    });
  }

  @override
  Widget build(BuildContext context) =>
      const ColoredBox(color: AppColors.white);
}
