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
  static const String _typeParam = 'type';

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
          '$base/$_previewPath/${_entry.type.name}',
      },
      // A preview entry stands for how the list pushed it, or a cold link.
      initialExtra: switch (_entry.slot) {
        _ when _entry.screen != DocumentsPreviewScreen.preview => null,
        DocumentsPreviewSlot.cold => null,
        DocumentsPreviewSlot.idle => const DocumentPreviewOptions(
          slotIdle: true,
        ),
        DocumentsPreviewSlot.busy => const DocumentPreviewOptions(
          slotIdle: false,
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
              path: '$_previewPath/:$_typeParam',
              pageBuilder: (context, state) {
                final extra = state.extra;
                return MaterialPage<DocumentPreviewResult>(
                  key: state.pageKey,
                  fullscreenDialog: true,
                  child: _preview(
                    state.pathParameters[_typeParam] == 'attachment'
                        ? DocumentType.attachment
                        : DocumentType.passport,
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
            onOpen: (type) => unawaited(_openPreview(context, type)),
          ),
        ),
      ),
    ),
  );

  // A document's preview, as `DocumentsRoutes` builds it: its own cubits,
  // opening at once. Replace answers the list under it, so only a preview
  // the list pushed has one; a link has no trash.
  Widget _preview(
    DocumentType type, {
    required DocumentPreviewOptions? options,
  }) => MultiBlocProvider(
    providers: [
      BlocProvider<DocumentPreviewCubit>(
        create: (_) {
          final cubit = _kit.previewCubit();
          unawaited(cubit.open(type));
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
        type: type,
        pdfBuilder: DocumentsPreviewKit.pdfBuilder,
        onClose: () => _close(context),
        onReplace: options?.slotIdle ?? false ? () => _replace(context) : null,
        onDeleted: options == null ? null : () => _deleted(context),
        canDelete: options?.slotIdle ?? false,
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

  // Opens a document's preview over the list; Replace goes to D.3 for that
  // type (no D.9: the tap already chose to replace).
  Future<void> _openPreview(BuildContext context, DocumentType type) async {
    final route = ModalRoute.of(context);
    if (route != null && (!route.isCurrent || (_previewOpen[route] ?? false))) {
      return;
    }
    final documents = context.read<DocumentsCubit>();
    if (route != null) _previewOpen[route] = true;
    final DocumentPreviewResult? result;
    try {
      result = await context.push<DocumentPreviewResult>(
        '${AppRoutes.explorePath}/$_previewPath/${type.name}',
        extra: DocumentPreviewOptions(
          slotIdle: !runningUploads(documents.state).contains(type),
        ),
      );
    } finally {
      if (route != null) _previewOpen[route] = false;
    }
    if (result != DocumentPreviewResult.replace) return;
    _flow.skipReplace(
      type,
      currentName: switch (documents.state) {
        DocumentsLoaded(:final status) => status.of(type)?.fileName,
        _ => null,
      },
    );
  }

  // Opens D.2. A type with a file going up is disabled there.
  void _beginUpload(BuildContext context) => context
      .read<UploadFlowCubit>()
      .begin(runningUploads(context.read<DocumentsCubit>().state));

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
