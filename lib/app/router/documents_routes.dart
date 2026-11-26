import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/document_preview_page.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/document_preview_result.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/documents_page.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/upload_flow_listener.dart';
import 'package:flutter/material.dart' show MaterialPage;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// My documents' routes (spec 007 US4, contracts/routing-and-slots.md §2).
///
/// `/documents` is a top-level route, on the root navigator and outside the
/// shell, so D.1 covers the tab bar as its frame draws. It is account-only:
/// `accessOf` treats everything outside the tab roots, the auth screens and
/// the catalogue as account-only, so a guest who opens it lands on Sign in
/// and returns here after signing in.
///
/// `/documents/:type` is a document's preview (D.15 – D.19), a full-screen
/// dialog on the root navigator, pushed over D.1 by a row's tap. An unknown
/// `:type` redirects to `/documents`.
abstract final class DocumentsRoutes {
  /// The top-level routes: My documents.
  static List<RouteBase> rootRoutes() => [
    GoRoute(
      name: AppRoutes.documents,
      path: AppRoutes.documentsPath,
      // Outside the shell, so it makes its own cubits: the shell's don't
      // reach it. The list loads at once.
      builder: (_, _) => MultiBlocProvider(
        providers: [
          BlocProvider<DocumentsCubit>(
            create: (_) {
              final cubit = sl<DocumentsCubit>();
              unawaited(cubit.load());
              return cubit;
            },
          ),
          // The way to a started upload: its sheets and D.6's banner.
          BlocProvider<UploadFlowCubit>(create: (_) => sl<UploadFlowCubit>()),
          // For the offline bar, as the other root-navigator screens do.
          BlocProvider<ConnectivityCubit>(
            create: (_) => sl<ConnectivityCubit>(),
          ),
        ],
        // A Builder, so the callbacks read the cubits the providers made.
        child: Builder(
          builder: (context) => UploadFlowListener(
            settingsOpener: sl<AppSettingsOpener>(),
            child: DocumentsPage(
              onUpload: () => _beginUpload(context),
              onOpen: (type) => unawaited(_openPreview(context, type)),
              // TODO(T061): delete a document. Null: no trash buttons.
            ),
          ),
        ),
      ),
    ),
    GoRoute(
      name: AppRoutes.documentPreview,
      path: AppRoutes.documentPreviewPattern,
      // A type that is neither slot goes back to the list.
      redirect: (_, state) =>
          _typeOf(state) == null ? AppRoutes.documentsPath : null,
      // A full-screen dialog over D.1 (or over nothing, when a link opens it
      // cold). It makes its own cubits: the list's don't reach it.
      pageBuilder: (context, state) => MaterialPage<DocumentPreviewResult>(
        key: state.pageKey,
        fullscreenDialog: true,
        // Safe: the redirect above sends every other type away. The list
        // that pushed the preview says whether Replace can work (`extra`).
        child: _preview(_typeOf(state)!, canReplace: state.extra == true),
      ),
    ),
  ];

  static DocumentType? _typeOf(GoRouterState state) {
    final name = state.pathParameters[AppRoutes.documentTypeParam];
    for (final type in DocumentType.values) {
      if (type.name == name) return type;
    }
    return null;
  }

  static Widget _preview(DocumentType type, {required bool canReplace}) =>
      MultiBlocProvider(
        providers: [
          BlocProvider<DocumentPreviewCubit>(
            create: (_) {
              final cubit = sl<DocumentPreviewCubit>();
              unawaited(cubit.open(type));
              return cubit;
            },
          ),
          // The slot's name and date, from the session copy when there is one.
          BlocProvider<DocumentsSummaryCubit>(
            create: (_) {
              final cubit = sl<DocumentsSummaryCubit>();
              unawaited(cubit.load());
              return cubit;
            },
          ),
        ],
        // A Builder, so the callbacks reach the router from below the page.
        child: Builder(
          builder: (context) => DocumentPreviewPage(
            type: type,
            onClose: () => _close(context),
            // Replace answers the list under it, so only a preview that list
            // pushed has one, and not for a slot whose replacement is still
            // uploading (D.2 disables that type too).
            onReplace: canReplace ? () => _replace(context) : null,
          ),
        ),
      );

  // Both ignore a second tap: the first one is already leaving, and a second
  // pop would close the list too.
  static bool _isCurrent(BuildContext context) =>
      ModalRoute.of(context)?.isCurrent ?? true;

  static void _close(BuildContext context) {
    if (!_isCurrent(context)) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.documentsPath);
    }
  }

  static void _replace(BuildContext context) {
    if (!_isCurrent(context)) return;
    context.pop(DocumentPreviewResult.replace);
  }

  // Per list route (an Expando, so nothing outlives it): true while a preview
  // is being opened or is open over it. A second tap in the same frame must
  // not push another, and `isCurrent` only changes once the push is parsed.
  static final Expando<bool> _previewOpen = Expando<bool>('previewOpen');

  // Opens a document's preview over D.1. Replace, its one answer, goes to
  // D.3 for that type (no D.9: the tap already chose to replace).
  static Future<void> _openPreview(
    BuildContext context,
    DocumentType type,
  ) async {
    final route = ModalRoute.of(context);
    if (route != null && (!route.isCurrent || (_previewOpen[route] ?? false))) {
      return;
    }
    final documents = context.read<DocumentsCubit>();
    final flow = context.read<UploadFlowCubit>();
    if (route != null) _previewOpen[route] = true;
    final DocumentPreviewResult? result;
    try {
      result = await context.push<DocumentPreviewResult>(
        AppRoutes.documentPreviewPath(type),
        // A replacement still uploading makes Replace pointless: the store
        // would refuse the second file with no word to the student.
        extra: !_running(documents.state).contains(type),
      );
    } finally {
      if (route != null) _previewOpen[route] = false;
    }
    if (result != DocumentPreviewResult.replace) return;
    flow.skipReplace(
      type,
      currentName: switch (documents.state) {
        DocumentsLoaded(:final status) => status.of(type)?.fileName,
        _ => null,
      },
    );
  }

  // Opens D.2. A type with a file going up is disabled there; a failed one
  // isn't, since a new pick replaces it.
  static void _beginUpload(BuildContext context) {
    final documents = context.read<DocumentsCubit>().state;
    context.read<UploadFlowCubit>().begin(_running(documents));
  }

  // The types with a file going up: a failed or cancelled job isn't one,
  // since a new pick replaces it.
  static Set<DocumentType> _running(DocumentsState documents) => {
    if (documents is DocumentsLoaded)
      for (final MapEntry(:key, :value) in documents.uploads.entries)
        if (value.state is! UploadJobFailed &&
            value.state is! UploadJobCancelled)
          key,
  };
}
