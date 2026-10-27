import 'package:apply_uni_app/app/router/onboarding_status.dart';
import 'package:flutter/widgets.dart';

/// Marks onboarding as seen when [child], Sign in or Create account, is
/// first shown (FR-033), so Welcome no longer opens by itself.
///
/// Once per route: a rebuild doesn't mark again, and [OnboardingStatus]
/// ignores every mark after the first anyway.
class EndsOnboarding extends StatefulWidget {
  /// Marks [onboarding] as seen when [child] is first shown.
  const EndsOnboarding({
    required this.onboarding,
    required this.child,
    super.key,
  });

  /// The status the guard reads.
  final OnboardingStatus onboarding;

  /// The auth screen.
  final Widget child;

  @override
  State<EndsOnboarding> createState() => _EndsOnboardingState();
}

class _EndsOnboardingState extends State<EndsOnboarding> {
  @override
  void initState() {
    super.initState();
    widget.onboarding.markSeen();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
