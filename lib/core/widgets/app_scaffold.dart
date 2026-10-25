import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// The shared page scaffold.
///
/// It keeps content inside the safe area, applies the standard horizontal
/// gutter, and offers a [top] slot above the body for app-wide banners such
/// as the offline banner. Colours come from the theme.
class AppScaffold extends StatelessWidget {
  /// Creates an [AppScaffold].
  const AppScaffold({
    required this.body,
    this.top,
    this.appBar,
    super.key,
  });

  /// The page content, padded by the standard gutter.
  final Widget body;

  /// An optional full-width widget shown above [body], outside the gutter.
  final Widget? top;

  /// An optional app bar.
  final PreferredSizeWidget? appBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?top,
            Expanded(
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  horizontal: AppSpacing.s16,
                ),
                child: body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
