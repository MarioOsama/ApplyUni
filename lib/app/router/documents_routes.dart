import 'dart:async';

import 'package:apply_uni_app/app/di/injection.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/documents_page.dart';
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
          // For the offline bar, as the other root-navigator screens do.
          BlocProvider<ConnectivityCubit>(
            create: (_) => sl<ConnectivityCubit>(),
          ),
        ],
        child: DocumentsPage(
          // TODO(T046): open the upload flow.
          onUpload: () {},
          // TODO(T058): open the preview. Null: rows are not tappable.
          // TODO(T061): delete a document. Null: no trash buttons.
        ),
      ),
    ),
  ];
}
