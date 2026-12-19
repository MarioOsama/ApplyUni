import 'dart:math' as math;

import 'package:apply_uni_app/core/theme/app_colors.dart';
import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// The shared page frame (S:Shell layout): a fixed nav bar, an optional
/// [top] banner, the [body] and a pinned action bar, on the Ghost
/// background unless [background] says otherwise.
///
/// From top to bottom:
///
/// - [navBar], at the very top of the screen.
/// - [top], for page-wide banners such as `OfflineBanner`.
/// - [body], inset by `AppSpacing.screenMargin` on both sides. It scrolls
///   when [scrollable] is true; only this area moves.
/// - [actionBar], pinned to the bottom.
///
/// **Safe area.** There is no outer `SafeArea`: the export paints the nav
/// bar's white and the action bar's white through the system insets, so
/// those bars pad the insets themselves, reading `MediaQuery.paddingOf`.
/// Without a [navBar] the scaffold keeps [top] and [body] clear of the top
/// inset, and without an [actionBar] it keeps them clear of the bottom
/// inset. Inside the tab shell, the tab bar is hosted as
/// `Scaffold.bottomNavigationBar`, and Flutter's `Scaffold` already removes
/// the bottom inset from the page below it, so it is not added twice.
/// [top] and [body] then see zero top and bottom padding, so a nested
/// `ListView` or `SafeArea` doesn't add the insets a second time.
///
/// **Keyboard.** The action bar sits in the page's column, not in
/// `Scaffold.bottomNavigationBar`, so it rises with the keyboard and a
/// flow's primary action stays reachable while a field has focus.
class AppScaffold extends StatelessWidget {
  /// Creates an [AppScaffold].
  ///
  /// Pass `scrollable: false` when [body] scrolls by itself (a `ListView`)
  /// or must fill the remaining height (a centred empty state).
  const AppScaffold({
    required this.body,
    this.navBar,
    this.actionBar,
    this.top,
    this.scrollable = true,
    this.background = AppColors.ghost,
    super.key,
  });

  /// The page content, inset by the screen margin.
  final Widget body;

  /// The nav bar at the top (`AppAppBar`). It owns the top inset: it must
  /// paint through it and pad its content below it.
  final Widget? navBar;

  /// The bar pinned at the bottom (`AppActionBar`). It owns the bottom
  /// inset, like [navBar] owns the top one.
  final Widget? actionBar;

  /// An optional banner between [navBar] and [body], such as
  /// `OfflineBanner`. It is inset like the body, with a small gap above and
  /// below; when it lays out at zero height (the offline banner while
  /// online) the gap collapses too, so the page doesn't shift.
  final Widget? top;

  /// Whether [body] scrolls inside the scaffold. When false, [body] gets
  /// the remaining height as a tight constraint.
  final bool scrollable;

  /// The page colour: Ghost by default. The auth screens are White (A.5),
  /// so their Ghost controls and banners stand out.
  final Color background;

  @override
  Widget build(BuildContext context) {
    final margin = EdgeInsetsDirectional.symmetric(
      horizontal: AppSpacing.screenMargin,
    );
    final top = this.top;

    return Scaffold(
      backgroundColor: background,
      // Read MediaQuery below the Scaffold, as its body slot provides it:
      // the body is already shrunk above the keyboard and its viewInsets
      // zeroed. Rebuilding from the context above would hand the keyboard
      // inset back to the page, which would then avoid it twice.
      body: Builder(
        builder: (bodyContext) {
          final insets = MediaQuery.paddingOf(bodyContext);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              navBar ?? SizedBox(height: insets.top),
              Expanded(
                // The bars and spacers around this region have consumed
                // the insets, so its descendants must not add them again.
                child: MediaQuery.removePadding(
                  context: bodyContext,
                  removeTop: true,
                  removeBottom: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (top != null)
                        _CollapsingPadding(
                          // The navy offline bar has rounded corners, so
                          // it sits in the screen margin like a card
                          // instead of touching the screen edges. The
                          // vertical s8 is our choice: the Shell export
                          // never places a banner on a page.
                          padding: EdgeInsetsDirectional.symmetric(
                            horizontal: AppSpacing.screenMargin,
                            vertical: AppSpacing.s8,
                          ),
                          child: top,
                        ),
                      Expanded(
                        child: scrollable
                            ? SingleChildScrollView(
                                padding: margin,
                                child: body,
                              )
                            : Padding(padding: margin, child: body),
                      ),
                    ],
                  ),
                ),
              ),
              actionBar ?? SizedBox(height: insets.bottom),
            ],
          );
        },
      ),
    );
  }
}

/// Pads its child, unless the child lays out at zero height: then it is
/// zero height too.
///
/// A plain `Padding` around the offline banner would leave an empty band
/// above the body whenever the device is online, pushing every page down.
class _CollapsingPadding extends SingleChildRenderObjectWidget {
  const _CollapsingPadding({required this.padding, required super.child});

  final EdgeInsetsGeometry padding;

  @override
  _RenderCollapsingPadding createRenderObject(BuildContext context) {
    return _RenderCollapsingPadding(
      padding.resolve(Directionality.of(context)),
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderCollapsingPadding renderObject,
  ) {
    renderObject.padding = padding.resolve(Directionality.of(context));
  }
}

class _RenderCollapsingPadding extends RenderShiftedBox {
  _RenderCollapsingPadding(this._padding) : super(null);

  EdgeInsets _padding;

  EdgeInsets get padding => _padding;

  set padding(EdgeInsets value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  Size _sizeFor(BoxConstraints constraints, Size childSize) {
    if (childSize.height == 0) return constraints.constrain(Size.zero);
    return constraints.constrain(
      Size(
        childSize.width + _padding.horizontal,
        childSize.height + _padding.vertical,
      ),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final child = this.child;
    if (child == null) return constraints.constrain(Size.zero);
    return _sizeFor(
      constraints,
      child.getDryLayout(constraints.deflate(_padding)),
    );
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(Size.zero);
      return;
    }
    child.layout(constraints.deflate(_padding), parentUsesSize: true);
    final collapsed = child.size.height == 0;
    // Safe: RenderShiftedBox's setupParentData gives every child a
    // BoxParentData.
    (child.parentData! as BoxParentData).offset = collapsed
        ? Offset.zero
        : Offset(_padding.left, _padding.top);
    size = _sizeFor(constraints, child.size);
  }

  double _height(double childHeight) =>
      childHeight == 0 ? 0 : childHeight + _padding.vertical;

  @override
  double computeMinIntrinsicHeight(double width) => _height(
    child?.getMinIntrinsicHeight(
          math.max<double>(0, width - _padding.horizontal),
        ) ??
        0,
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _height(
    child?.getMaxIntrinsicHeight(
          math.max<double>(0, width - _padding.horizontal),
        ) ??
        0,
  );

  @override
  double computeMinIntrinsicWidth(double height) =>
      (child?.getMinIntrinsicWidth(height) ?? 0) + _padding.horizontal;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(height) ?? 0) + _padding.horizontal;
}
