import 'dart:async';

import 'package:flutter/widgets.dart';

/// Runs [run] once, right after its [child] first appears (spec 006,
/// T079): what an Apply screens entry does by itself, such as opening
/// AP.6's sheet or tapping Send, so the state to review is on screen.
///
/// [run] gets this widget's context, which sits under the page's
/// providers, as the page's own tap would.
class ApplyPreviewTrigger extends StatefulWidget {
  /// Creates the trigger around [child].
  const ApplyPreviewTrigger({
    required this.run,
    required this.child,
    super.key,
  });

  /// What to do once the first frame has been drawn.
  final Future<void> Function(BuildContext context) run;

  /// The screen the trigger acts on.
  final Widget child;

  @override
  State<ApplyPreviewTrigger> createState() => _ApplyPreviewTriggerState();
}

class _ApplyPreviewTriggerState extends State<ApplyPreviewTrigger> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(widget.run(context));
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
