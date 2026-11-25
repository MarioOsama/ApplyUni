import 'dart:async';

import 'package:apply_uni_app/app/router/app_routes.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_cubit.dart';
import 'package:apply_uni_app/core/connectivity/connectivity_status.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/documents/domain/entities/document_type.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/documents_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/bloc/upload_flow_cubit.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_list_view.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_skeleton.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/documents_status_view.dart';
import 'package:apply_uni_app/features/documents/presentation/widgets/file_rejected_banner.dart';
import 'package:flutter/material.dart' show RefreshIndicator;
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// My documents (D.1, D.10 – D.13; spec 007 US4).
///
/// A back bar titled "My documents", then, by state: the placeholders while
/// it loads (D.11); the Passport and Attachment groups, each only when its
/// slot is filled, with the privacy note, and the gradient "Upload a
/// document" pinned at the bottom (D.1); D.10 when both slots are empty,
/// with the upload action in the body; the error (D.12) and offline (D.13)
/// states with Try again. A pull reloads from the server from every state
/// but the placeholders.
///
/// Upload is also disabled while a picked file is being prepared.
///
/// Offline, the "You're offline" bar shows over the list too, Upload and the
/// trash buttons are disabled, and the list stays. D.13 keeps the pinned
/// Upload, disabled, as the frame draws it.
///
/// Uploads show in their slot's card: the running or failed row of a first
/// file, or under the stored row while replacing. A file the phone refused
/// shows D.6's banner at the top of the scrolling content, on the list and on
/// the empty screen, until the next Upload tap.
///
/// It reads the [DocumentsCubit], already loading, the [UploadFlowCubit] for
/// D.6, and the `ConnectivityCubit` the route provides. Opening, deleting and
/// starting an upload are the route's: [onOpen] (preview) and [onDelete] are
/// null until their stories land, and then the rows are not tappable and
/// have no trash. Cancel, Retry and Close on an upload row go to the
/// [DocumentsCubit]; a Retry with no connection says so in a snackbar.
class DocumentsPage extends StatelessWidget {
  /// Creates the page.
  ///
  /// [onUpload] starts an upload; [onOpen] and [onDelete] get the slot's
  /// type.
  const DocumentsPage({
    required this.onUpload,
    this.onOpen,
    this.onDelete,
    super.key,
  });

  /// Starts uploading a document.
  final VoidCallback onUpload;

  /// Opens a document's preview; null makes the rows not tappable.
  final ValueChanged<DocumentType>? onOpen;

  /// Deletes a document; null draws no trash buttons.
  final ValueChanged<DocumentType>? onDelete;

  // Back returns to where the page was opened from (Profile); opened by a
  // link there is nothing under it, so it goes to Profile instead.
  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profilePath);
    }
  }

  // A retry with no connection sends nothing: the note says why.
  Future<void> _retry(BuildContext context, DocumentType type) async {
    final sent = await context.read<DocumentsCubit>().retryUpload(type);
    if (sent || !context.mounted) return;
    showAppSnackbar(
      context,
      message: context.l10n.offlineBanner,
      tone: AppSnackbarTone.neutral,
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<UploadFlowCubit, UploadFlowState>(builder: _page);

  Widget _page(BuildContext context, UploadFlowState flow) {
    final cubit = context.read<DocumentsCubit>();
    // D.6, owned by the flow: the last refused file, until the next Upload.
    final rejected = flow is UploadFlowRejected ? flow : null;
    // While a file is being prepared (a HEIC or a big photo takes seconds)
    // Upload waits: a second flow would only be ignored.
    final preparing = flow is UploadFlowPicking;
    final banner = rejected == null
        ? null
        : FileRejectedBanner(
            rejection: rejected.rejection,
            name: rejected.name,
          );
    final deviceOffline = context.select<ConnectivityCubit, bool>(
      (cubit) => cubit.state.status == ConnectivityStatus.offline,
    );
    return BlocBuilder<DocumentsCubit, DocumentsState>(
      builder: (context, state) {
        // The cubit's own flag and the phone's agree; either one disables.
        final offline =
            deviceOffline ||
            state is DocumentsOffline ||
            (state is DocumentsLoaded && state.offline);
        final loaded = state is DocumentsLoaded ? state : null;
        // D.1 and D.13 pin Upload; D.10 has it in the body, and D.11 and
        // D.12 have none.
        final hasList = loaded != null && !loaded.isEmpty;
        final pinUpload = state is DocumentsOffline || hasList;
        return AppScaffold(
          navBar: AppAppBar.back(
            title: context.l10n.documentsTitle,
            onBack: () => _back(context),
          ),
          // D.13 draws the bar with the offline state, even once the phone
          // is back online, until Try again loads.
          top: state is DocumentsOffline
              ? AppBanner.offline(body: context.l10n.offlineBanner)
              : const OfflineBanner(),
          actionBar: pinUpload
              ? AppActionBar.primary(
                  label: context.l10n.documentsUpload,
                  icon: AppIcons.upload,
                  onPressed: offline || preparing ? null : onUpload,
                )
              : null,
          // The list and the status views scroll themselves, under the
          // pull to refresh.
          scrollable: false,
          body: switch (state) {
            DocumentsLoading() => const SingleChildScrollView(
              physics: NeverScrollableScrollPhysics(),
              child: DocumentsSkeleton(),
            ),
            DocumentsLoaded(:final status, :final uploads) when hasList =>
              RefreshIndicator(
                onRefresh: cubit.refresh,
                child: DocumentsListView(
                  status: status,
                  uploads: uploads,
                  banner: banner,
                  offline: offline,
                  onCancelUpload: (type) => unawaited(cubit.cancelUpload(type)),
                  onRetryUpload: (type) => unawaited(_retry(context, type)),
                  onDismissUpload: (type) =>
                      unawaited(cubit.dismissUpload(type)),
                  onOpen: onOpen,
                  onDelete: onDelete,
                ),
              ),
            _ => RefreshIndicator(
              onRefresh: cubit.refresh,
              child: DocumentsStatusView(
                state: state,
                onUpload: onUpload,
                canUpload: !offline && !preparing,
                // D.6 belongs to the lists: D.12 and D.13 have their own.
                banner: state is DocumentsLoaded ? banner : null,
                onRetry: () => unawaited(cubit.load()),
              ),
            ),
          },
        );
      },
    );
  }
}
