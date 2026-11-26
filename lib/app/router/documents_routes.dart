import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/utils/app_settings_opener.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/upload_job.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/documents_page.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/upload_flow_listener.dart';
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
              // TODO(T058): open the preview. Null: rows are not tappable.
              // TODO(T061): delete a document. Null: no trash buttons.
            ),
          ),
        ),
      ),
    ),
  ];

  // Opens D.2. A type with a file going up is disabled there; a failed one
  // isn't, since a new pick replaces it.
  static void _beginUpload(BuildContext context) {
    final documents = context.read<DocumentsCubit>().state;
    final running = <DocumentType>{
      if (documents is DocumentsLoaded)
        for (final MapEntry(:key, :value) in documents.uploads.entries)
          if (value.state is! UploadJobFailed &&
              value.state is! UploadJobCancelled)
            key,
    };
    context.read<UploadFlowCubit>().begin(running);
  }
}
