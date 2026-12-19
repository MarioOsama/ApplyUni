import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_state_layout.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// What [NotFoundView] couldn't find.
enum NotFoundSubject {
  /// A university id that isn't in the catalogue (U.10).
  university,

  /// A programme id the catalogue doesn't have (U.10's layout with
  /// programme copy; there is no separate frame).
  programme,
}

/// U.10: a university or programme that isn't in the catalogue, opened
/// from an identifier (spec 005 US6, FR-024).
///
/// The title stays generic because the name is unknown. "Browse
/// universities" and "Back to Explore" use `go`, so they work whatever is
/// below, even after a cold start (contracts/catalogue-routing.md §1). The
/// page around it gives the back app bar ("University" / "Programme").
class NotFoundView extends StatelessWidget {
  /// Creates the state for [subject].
  const NotFoundView({required this.subject, super.key});

  /// What wasn't found.
  final NotFoundSubject subject;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return CatalogueStateLayout(
      child: AppEmptyState(
        icon: switch (subject) {
          NotFoundSubject.university => AppIcons.building2,
          NotFoundSubject.programme => AppIcons.graduationCap,
        },
        title: switch (subject) {
          NotFoundSubject.university => l10n.universityNotFoundTitle,
          NotFoundSubject.programme => l10n.programmeNotFoundTitle,
        },
        body: l10n.catalogueNotFoundBody,
        primaryLabel: l10n.catalogueBrowseUniversities,
        onPrimary: () => context.go(AppRoutes.universitiesPath),
        secondaryLabel: l10n.catalogueBackToExplore,
        onSecondary: () => context.go(AppRoutes.explorePath),
      ),
    );
  }
}
