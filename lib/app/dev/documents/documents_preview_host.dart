import 'dart:async';

import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_dead_end.dart';
import 'package:apply_uni_app/app/dev/catalogue/catalogue_preview_exit.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_entry.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_flow_cubit.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_kinds.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_kit.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_openings.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_profile.dart';
import 'package:apply_uni_app/app/dev/documents/documents_preview_stubs.dart';
import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/app/router/document_preview_options.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/domain/entities/stored_document.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/document_preview_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_summary_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/document_preview_page.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/document_preview_result.dart';
import 'package:apply_uni_app/features/documents/presentation/pages/documents_page.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/upload_flow_listener.dart';
import 'package:flutter/material.dart'
    show MaterialPage, ScaffoldMessenger, ScaffoldMessengerState;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// One My documents screens entry (spec 007, T066): the real My documents,
/// preview or Profile row, in the state [entry] names, over a
/// [DocumentsPreviewKit].
///
/// The screens run under a router of the entry's own, wired as
/// `DocumentsRoutes` wires the app's (a row opens its preview over the
/// list, Replace answers the list, a delete closes the preview), so their
/// links stay in the entry: back closes it ([CataloguePreviewExit]), and a
/// link out shows where it would go ([CataloguePreviewDeadEnd]). The
/// entry's stubs and session are its own: nothing is sent and the app's
/// session and documents never change.
class DocumentsPreviewHost extends StatefulWidget {
  /// Creates the host for [entry].
  const DocumentsPreviewHost({required this.entry, super.key});

  /// The screen and state to show.
  final DocumentsPreviewEntry entry;

  @override
  State<DocumentsPreviewHost> createState() => _DocumentsPreviewHostState();
}

class _DocumentsPreviewHostState extends State<DocumentsPreviewHost> {
  static const String _listPath = 'documents';
  static const String _previewPath = 'preview';
  static const String _profilePath = 'profile';
  static const String _idParam = 'id';

  late final DocumentsPreviewKit _kit = DocumentsPreviewKit(widget.entry);
  late final ConnectivityCubit _connectivity = _kit.connectivityCubit();
  late final AuthBloc _auth = _kit.authBloc();
  late final DocumentsSummaryCubit _summary = _kit.summaryCubit();
  // One flow for the entry: the list and its sheets share it.
  late final DocumentsPreviewFlowCubit _flow = _kit.flowCubit();
  late final DocumentsPreviewSettingsOpener _settings =
      DocumentsPreviewSettingsOpener();
  late final GoRouter _router;
  ScaffoldMessengerState? _messenger;

  DocumentsPreviewEntry get _entry => widget.entry;

  // Per list route (an Expando, so nothing outlives it): true while a
  // preview is being opened or is open over it. A second tap in the same
  // frame must not push another.
  final Expando<bool> _previewOpen = Expando<bool>('previewOpen');

  @override
  void initState() {
    super.initState();
    const base = AppRoutes.explorePath;
    _router = GoRouter(
      initialLocation: switch (_entry.screen) {
        DocumentsPreviewScreen.list => '$base/$_listPath',
        DocumentsPreviewScreen.profile => '$base/$_profilePath',
        DocumentsPreviewScreen.preview =>
          '$base/$_previewPath/${_entry.fileId}',
      },
      // A preview entry stands for how the list pushed it. The options carry
      // no file: the preview finds it by its id in the stub's status.
      initialExtra: switch (_entry.slot) {
        _ when _entry.screen != DocumentsPreviewScreen.preview => null,
        DocumentsPreviewSlot.idle => const DocumentPreviewOptions(),
        DocumentsPreviewSlot.busy => const DocumentPreviewOptions(
          passportReplacing: true,
        ),
      },
      routes: [
        GoRoute(
          path: base,
          builder: (_, _) => const CataloguePreviewExit(),
          routes: [
            GoRoute(path: _listPath, builder: (_, _) => _list()),
            GoRoute(
              path: _profilePath,
              builder: (_, _) => DocumentsPreviewProfile(
                onOpenDocuments: (context) =>
                    unawaited(context.push<void>('$base/$_listPath')),
              ),
            ),
            GoRoute(
              path: '$_previewPath/:$_idParam',
              pageBuilder: (context, state) {
                final extra = state.extra;
                return MaterialPage<DocumentPreviewResult>(
                  key: state.pageKey,
                  fullscreenDialog: true,
                  child: _preview(
                    // The entries and the rows only build valid ids.
                    int.tryParse(state.pathParameters[_idParam] ?? '') ?? 0,
                    options: extra is DocumentPreviewOptions ? extra : null,
                  ),
                );
              },
            ),
          ],
        ),
      ],
      errorBuilder: (_, state) =>
          CataloguePreviewDeadEnd(location: state.uri.toString()),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _messenger = ScaffoldMessenger.maybeOf(context);
  }

  @override
  void dispose() {
    // The app's messenger outlives the entry; its note should not.
    final messenger = _messenger;
    if (messenger != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (messenger.mounted) messenger.clearSnackBars();
      });
    }
    _router.dispose();
    unawaited(_flow.close());
    unawaited(_summary.close());
    unawaited(_auth.close());
    unawaited(_connectivity.close());
    unawaited(_kit.close());
    super.dispose();
  }

  // My documents, as `DocumentsRoutes` builds it: its own cubits, the list
  // loading at once.
  Widget _list() => BlocProvider<DocumentsCubit>(
    create: (_) {
      final cubit = _kit.documentsCubit();
      unawaited(cubit.load());
      unawaited(
        runDocumentsListOpening(
          entry: _entry,
          kit: _kit,
          documents: cubit,
          flow: _flow,
        ),
      );
      return cubit;
    },
    child: BlocProvider<UploadFlowCubit>.value(
      value: _flow,
      // A Builder, so the callbacks read the cubits the providers made.
      child: Builder(
        builder: (context) => UploadFlowListener(
          settingsOpener: _settings,
          child: DocumentsPage(
            onUpload: () => _beginUpload(context),
            onOpen: (document) => unawaited(_openPreview(context, document)),
          ),
        ),
      ),
    ),
  );

  // A document's preview, as `DocumentsRoutes` builds it: its own cubits,
  // opening at once. Replace answers the list under it and is drawn for the
  // passport only.
  Widget _preview(
    int id, {
    required DocumentPreviewOptions? options,
  }) => MultiBlocProvider(
    providers: [
      BlocProvider<DocumentPreviewCubit>(
        create: (_) {
          final cubit = _kit.previewCubit();
          unawaited(cubit.open(id, document: options?.document));
          unawaited(
            runDocumentsPreviewOpening(entry: _entry, preview: cubit),
          );
          return cubit;
        },
      ),
      BlocProvider<DocumentsSummaryCubit>.value(value: _summary),
    ],
    child: Builder(
      builder: (context) => DocumentPreviewPage(
        pdfBuilder: DocumentsPreviewKit.pdfBuilder,
        passportReplacing: options?.passportReplacing ?? false,
        onClose: () => _close(context),
        onReplace: () => _replace(context),
        onDeleted: () => _deleted(context),
        onNotFound: () => _close(context),
      ),
    ),
  );

  // The three below ignore a second tap: the first one is already leaving.
  bool _isCurrent(BuildContext context) =>
      ModalRoute.of(context)?.isCurrent ?? true;

  void _close(BuildContext context) {
    if (!_isCurrent(context)) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('${AppRoutes.explorePath}/$_listPath');
    }
  }

  void _deleted(BuildContext context) {
    if (!_isCurrent(context)) return;
    if (context.canPop()) {
      context.pop(DocumentPreviewResult.deleted);
    } else {
      context.go('${AppRoutes.explorePath}/$_listPath');
    }
  }

  void _replace(BuildContext context) {
    if (!_isCurrent(context)) return;
    context.pop(DocumentPreviewResult.replace);
  }

  // Opens a file's preview over the list; Replace (the passport's only) goes
  // to D.3 (no D.9: the tap already chose to replace).
  Future<void> _openPreview(
    BuildContext context,
    StoredDocument document,
  ) async {
    final route = ModalRoute.of(context);
    if (route != null && (!route.isCurrent || (_previewOpen[route] ?? false))) {
      return;
    }
    final documents = context.read<DocumentsCubit>();
    if (route != null) _previewOpen[route] = true;
    final DocumentPreviewResult? result;
    try {
      result = await context.push<DocumentPreviewResult>(
        '${AppRoutes.explorePath}/$_previewPath/${document.id}',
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
    _flow.skipReplace(
      DocumentType.passport,
      currentName: switch (documents.state) {
        DocumentsLoaded(:final status) => status.passport?.fileName,
        _ => null,
      },
    );
  }

  // Opens D.2. A type with a file going up is disabled there.
  void _beginUpload(BuildContext context) => context
      .read<UploadFlowCubit>()
      .beginFor(context.read<DocumentsCubit>().state);

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider<ConnectivityCubit>.value(value: _connectivity),
      BlocProvider<AuthBloc>.value(value: _auth),
      BlocProvider<DocumentsSummaryCubit>.value(value: _summary),
    ],
    child: Router.withConfig(config: _router),
  );
}
