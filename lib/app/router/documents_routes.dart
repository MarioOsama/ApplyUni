import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/document_preview_options.dart';
import 'package:apply_uni_app/app/router/route_access.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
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
/// `/documents/:id` is one stored file's preview (D.15 – D.19), a full-screen
/// dialog on the root navigator, pushed over D.1 by a row's tap with the file
/// as `extra`. An `:id` that is not one to nine digits (the old
/// `/documents/passport` too) redirects to `/documents`, and so does an id
/// the student's list doesn't hold. The preview resolves the file itself, so
/// a link needs no special case.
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
              onOpen: (document) => unawaited(_openPreview(context, document)),
            ),
          ),
        ),
      ),
    ),
    GoRoute(
      name: AppRoutes.documentPreview,
      path: AppRoutes.documentPreviewPattern,
      // Anything but a file id (the old `/documents/passport` included) goes
      // back to the list.
      redirect: (_, state) =>
          isDocumentPreviewId(state.pathParameters[AppRoutes.documentIdParam])
          ? null
          : AppRoutes.documentsPath,
      // A full-screen dialog over D.1 (or over nothing, when a link opens it
      // cold). It makes its own cubits: the list's don't reach it.
      pageBuilder: (context, state) {
        // Safe: the redirect above sends every other id away, and nine
        // digits fit an int.
        final id = int.parse(state.pathParameters[AppRoutes.documentIdParam]!);
        final extra = state.extra;
        final options = switch (extra) {
          DocumentPreviewOptions() => extra,
          StoredDocument() => DocumentPreviewOptions(document: extra),
          _ => const DocumentPreviewOptions(),
        };
        return MaterialPage<DocumentPreviewResult>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: _preview(id, options: options),
        );
      },
    ),
  ];

  static Widget _preview(
    int id, {
    required DocumentPreviewOptions options,
  }) => BlocProvider<DocumentPreviewCubit>(
    create: (_) {
      final cubit = sl<DocumentPreviewCubit>();
      // The cubit finds the file: the one the list passed, else the session's
      // status (read once more if the id isn't there).
      unawaited(cubit.open(id, document: options.document));
      return cubit;
    },
    // A Builder, so the callbacks reach the router from below the page.
    child: Builder(
      builder: (context) => DocumentPreviewPage(
        passportReplacing: options.passportReplacing,
        onClose: () => _close(context),
        // Replace answers the list under it; the page draws it for the
        // passport only.
        onReplace: () => _replace(context),
        // Delete is the page's own flow; the route only closes after it.
        onDeleted: () => _deleted(context),
        // Not on the list (deleted from another phone, or not theirs).
        onNotFound: () => _close(context),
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

  // The repository's status stream has already taken the file out of the
  // list under the preview, so there is nothing to tell it but "deleted".
  static void _deleted(BuildContext context) {
    if (!_isCurrent(context)) return;
    if (context.canPop()) {
      context.pop(DocumentPreviewResult.deleted);
    } else {
      context.go(AppRoutes.documentsPath);
    }
  }

  // Replace answers the list under the preview. A link has none under it, so
  // the student lands on My documents and uses Upload from there.
  static void _replace(BuildContext context) {
    if (!_isCurrent(context)) return;
    if (context.canPop()) {
      context.pop(DocumentPreviewResult.replace);
    } else {
      context.go(AppRoutes.documentsPath);
    }
  }

  // Per list route (an Expando, so nothing outlives it): true while a preview
  // is being opened or is open over it. A second tap in the same frame must
  // not push another, and `isCurrent` only changes once the push is parsed.
  static final Expando<bool> _previewOpen = Expando<bool>('previewOpen');

  // Opens a file's preview over D.1. Replace (the passport's only) goes to
  // D.3 (no D.9: the tap already chose to replace). A delete needs nothing
  // more here: the list already follows the repository's status stream.
  static Future<void> _openPreview(
    BuildContext context,
    StoredDocument document,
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
        AppRoutes.documentPreviewPath(document.id),
        // A passport replacement still uploading makes Replace pointless (the
        // store would refuse the second file with no word to the student)
        // and deleting racy: the passport's preview gets no Replace and a
        // disabled trash. Attachments are never blocked by uploads.
        extra: DocumentPreviewOptions(
          document: document,
          passportReplacing: !documents.state.isIdleFor(DocumentType.passport),
        ),
      );
    } finally {
      if (route != null) _previewOpen[route] = false;
    }
    if (result != DocumentPreviewResult.replace) return;
    // Only the passport is ever replaced: an attachment adds a file.
    if (document.type != DocumentType.passport) return;
    flow.skipReplace(
      DocumentType.passport,
      currentName: switch (documents.state) {
        DocumentsLoaded(:final status) => status.passport?.fileName,
        _ => null,
      },
    );
  }

  // Opens D.2. The passport is disabled while its replacement uploads, and
  // the attachment at the limit; a failed job isn't running, since a new
  // pick replaces it.
  static void _beginUpload(BuildContext context) => context
      .read<UploadFlowCubit>()
      .beginFor(context.read<DocumentsCubit>().state);
}
