import 'package:apply_uni_app/core/error/failure_message_mapper.dart';
import 'package:apply_uni_app/core/error/failures.dart';
import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/catalogue/presentation/widgets/catalogue_state_layout.dart';
import 'package:flutter/widgets.dart';

enum _Kind { loading, offline, failure }

/// A catalogue screen's loading, offline or failure state, mapped to the
/// shared states (spec 005 U.8, U.9, U.12, U.13, U.15, U.16, P.7–P.9).
///
/// There is never an "Open Saved" action and no copy about saved items:
/// 005 keeps nothing offline (FR-036). Error and offline say "Try again".
///
/// By itself the state scrolls, so a pull to refresh reaches it, and fills
/// the screen (`CatalogueStateLayout`). A page that already scrolls, such
/// as Explore with its header, passes `embedded: true` and gets the state
/// only inset by the screen margins.
class CatalogueStatusView extends StatelessWidget {
  /// The screen's placeholders while it loads: [skeleton], built by the
  /// caller from `AppShimmer` and `AppSkeletonCard`.
  const CatalogueStatusView.loading({required Widget this.skeleton, super.key})
    : _kind = _Kind.loading,
      failure = null,
      title = null,
      body = null,
      onRetry = null,
      embedded = false;

  /// No connection and nothing loaded: [title] ("Connect to see this"
  /// when null) and the screen's own [body] ("This field needs a
  /// connection.", …).
  const CatalogueStatusView.offline({
    required String this.body,
    required VoidCallback this.onRetry,
    this.title,
    this.embedded = false,
    super.key,
  }) : _kind = _Kind.offline,
       skeleton = null,
       failure = null;

  /// The load failed: [title] (the shared "Something went wrong" when
  /// null) and the screen's own [body], or [failure]'s localized message
  /// when the screen has none. Server text is never shown.
  const CatalogueStatusView.failure({
    required Failure this.failure,
    required VoidCallback this.onRetry,
    this.title,
    this.body,
    this.embedded = false,
    super.key,
  }) : _kind = _Kind.failure,
       skeleton = null;

  final _Kind _kind;

  /// The loading placeholders.
  final Widget? skeleton;

  /// Why the load failed.
  final Failure? failure;

  /// The error headline, if the screen has its own.
  final String? title;

  /// The screen's offline or error body.
  final String? body;

  /// Loads the screen again; "Try again" calls it.
  final VoidCallback? onRetry;

  /// Whether the page around the state already scrolls.
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return switch (_kind) {
      _Kind.loading => skeleton ?? const SizedBox.shrink(),
      _Kind.offline => _place(
        AppOfflineState(
          title: title ?? l10n.catalogueOfflineTitle,
          body: body ?? '',
          onRetry: onRetry,
          retryLabel: l10n.catalogueTryAgain,
        ),
      ),
      _Kind.failure => _place(
        AppErrorState(
          title: title ?? l10n.catalogueErrorTitle,
          body:
              body ?? failureMessage(failure ?? const Failure.unknown(), l10n),
          onRetry: onRetry ?? () {},
          retryLabel: l10n.catalogueTryAgain,
        ),
      ),
    };
  }

  Widget _place(Widget state) => embedded
      ? Padding(padding: CatalogueStateLayout.padding, child: state)
      : CatalogueStateLayout(child: state);
}
