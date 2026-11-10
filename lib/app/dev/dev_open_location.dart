import 'package:apply_uni_app/core/theme/app_spacing.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Dev tools' "Open location": a field for an app location and "Go", which
/// replaces the stack with it (`GoRouter.go`), as a cold open by identifier
/// would (spec 005 US6, T056).
///
/// It lets a reviewer open `/explore/university/7` or
/// `/explore/programme/999999` on a device without an outside link, which
/// 005 doesn't have. A location must start with `/`; anything else shows
/// the field's error and goes nowhere. It is left to right in both
/// languages. Dev builds only, so its texts are English (research R15).
class DevOpenLocation extends StatefulWidget {
  /// Creates the field and its button.
  const DevOpenLocation({super.key});

  @override
  State<DevOpenLocation> createState() => _DevOpenLocationState();
}

class _DevOpenLocationState extends State<DevOpenLocation> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _go() {
    final location = _controller.text.trim();
    if (!location.startsWith('/')) {
      setState(() => _error = 'A location starts with /');
      return;
    }
    setState(() => _error = null);
    GoRouter.of(context).go(location);
  }

  @override
  Widget build(BuildContext context) {
    // A location reads left to right in either language: in Arabic the
    // leading `/` would otherwise show at the end.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Location',
            hint: '/explore/university/7',
            controller: _controller,
            errorText: _error,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => _go(),
          ),
          SizedBox(height: AppSpacing.s12),
          AppButton.outline(label: 'Go', onPressed: _go),
        ],
      ),
    );
  }
}
