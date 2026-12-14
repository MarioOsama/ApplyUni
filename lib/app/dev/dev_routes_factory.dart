import 'package:apply_uni_app/app/dev/applications_preview_page.dart';
import 'package:apply_uni_app/app/dev/apply_preview_page.dart';
import 'package:apply_uni_app/app/dev/catalogue_preview_page.dart';
import 'package:apply_uni_app/app/dev/compare_preview_page.dart';
import 'package:apply_uni_app/app/dev/dev_flow_page.dart';
import 'package:apply_uni_app/app/dev/dev_tab_sub_page.dart';
import 'package:apply_uni_app/app/dev/dev_token_log.dart';
import 'package:apply_uni_app/app/dev/dev_tools_page.dart';
import 'package:apply_uni_app/app/dev/documents_preview_page.dart';
import 'package:apply_uni_app/app/dev/firebase_token_page.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_cubit.dart';
import 'package:apply_uni_app/app/dev/gallery/gallery_page.dart';
import 'package:apply_uni_app/app/dev/notifications_preview_page.dart';
import 'package:apply_uni_app/app/dev/recovery_preview_page.dart';
import 'package:apply_uni_app/app/dev/saved_preview_page.dart';
import 'package:apply_uni_app/app/router/app_router.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/dev_routes.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Builds the dev-only routes and entry that `main_dev.dart` passes through
/// `bootstrap` to `AppRouter.create` (research R11, contracts/app-shell.md).
///
/// It lives in `lib/app/dev/` so that only the dev entry point references
/// the dev pages, and prod builds drop them.
///
/// - `routes`: `/dev` ([DevToolsPage]), `/dev/gallery` ([GalleryPage]),
///   `/dev/flow` ([DevFlowPage]), `/dev/recovery`
///   ([RecoveryPreviewPage]) and `/dev/catalogue`
///   ([CataloguePreviewPage]), `/dev/apply` ([ApplyPreviewPage]),
///   `/dev/saved` ([SavedPreviewPage]) and `/dev/compare`
///   ([ComparePreviewPage]), `/dev/applications`
///   ([ApplicationsPreviewPage]) and `/dev/documents`
///   ([DocumentsPreviewPage]) and `/dev/notifications`
///   ([NotificationsPreviewPage]) and `/dev/firebase-token`
///   ([FirebaseTokenPage], spec 009's token action for captures), on the
///   root navigator so they cover the tab bar.
/// - `tabSubRoutes`: one `dev-sub` route per tab ([DevTabSubPage]), named
///   with `AppRoutes.devTabSubOf` because go_router rejects duplicate
///   names.
/// - `entry`: the "Dev tools" button the tab placeholders show.
///
/// [services] are the app services the dev pages call, such as the session
/// expiry Dev tools simulates.
DevRoutes createDevRoutes(DevServices services) => DevRoutes(
  routes: [
    GoRoute(
      name: AppRoutes.devTools,
      path: AppRoutes.devToolsPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => DevToolsPage(
        onSimulateSessionExpiry: services.simulateSessionExpiry,
        push: services.push,
      ),
    ),
    GoRoute(
      name: AppRoutes.devGallery,
      path: AppRoutes.devGalleryPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => BlocProvider(
        create: (_) => GalleryCubit(),
        child: const GalleryPage(),
      ),
    ),
    GoRoute(
      name: AppRoutes.devFlow,
      path: AppRoutes.devFlowPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => const DevFlowPage(),
    ),
    GoRoute(
      name: AppRoutes.devRecovery,
      path: AppRoutes.devRecoveryPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => const RecoveryPreviewPage(),
    ),
    GoRoute(
      name: AppRoutes.devCatalogue,
      path: AppRoutes.devCataloguePath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => const CataloguePreviewPage(),
    ),
    GoRoute(
      name: AppRoutes.devApply,
      path: AppRoutes.devApplyPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => const ApplyPreviewPage(),
    ),
    GoRoute(
      name: AppRoutes.devSaved,
      path: AppRoutes.devSavedPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => const SavedPreviewPage(),
    ),
    GoRoute(
      name: AppRoutes.devCompare,
      path: AppRoutes.devComparePath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => const ComparePreviewPage(),
    ),
    GoRoute(
      name: AppRoutes.devApplications,
      path: AppRoutes.devApplicationsPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => const ApplicationsPreviewPage(),
    ),
    GoRoute(
      name: AppRoutes.devDocuments,
      path: AppRoutes.devDocumentsPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => const DocumentsPreviewPage(),
    ),
    GoRoute(
      name: AppRoutes.devNotifications,
      path: AppRoutes.devNotificationsPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => const NotificationsPreviewPage(),
    ),
    GoRoute(
      name: AppRoutes.devFirebaseToken,
      path: AppRoutes.devFirebaseTokenPath,
      parentNavigatorKey: AppRouter.rootNavigatorKey,
      builder: (_, _) => FirebaseTokenPage(
        service: services.socialAuth,
        tokenLog: DevTokenLog(),
      ),
    ),
  ],
  tabSubRoutes: (tab) => [
    GoRoute(
      name: AppRoutes.devTabSubOf(tab.routeName),
      path: AppRoutes.devTabSubPath,
      builder: (_, _) => DevTabSubPage(tab: tab),
    ),
  ],
  entry: (context) => AppButton.outline(
    label: context.l10n.devToolsLabel,
    icon: AppIcons.cog,
    // Push, not go: Dev tools opens on top of the tab it was opened from,
    // so back returns to that tab with its history, instead of the shell
    // being rebuilt at Explore.
    onPressed: () => context.pushNamed(AppRoutes.devTools),
  ),
);
