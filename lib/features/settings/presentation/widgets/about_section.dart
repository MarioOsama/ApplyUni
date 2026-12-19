import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/utils/bidi.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/settings_section.dart';
import 'package:flutter/widgets.dart';

/// The About section (PR.1): Rate ApplyUni and Version.
///
/// Rate is hidden while there is no store page to open ([showRate] false,
/// FR-049). Version shows "version (build)" left to right and does nothing
/// when tapped; with no [version] yet it shows no value.
class AboutSection extends StatelessWidget {
  /// Creates the section.
  const AboutSection({
    required this.showRate,
    required this.onRate,
    required this.version,
    super.key,
  });

  /// Whether the store page is configured, so Rate shows.
  final bool showRate;

  /// Opens the store page.
  final VoidCallback onRate;

  /// The app's version and build, such as "1.0.0 (12)", or null if unread.
  final String? version;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final version = this.version;
    return SettingsSection(
      title: l10n.settingsSectionAbout,
      rows: [
        if (showRate)
          AppListRow(
            title: l10n.settingsRateApp,
            leading: const AppRowLeading.icon(AppIcons.star),
            trailing: AppRowTrailing.external,
            onTap: onRate,
          ),
        AppListRow(
          title: l10n.settingsVersion,
          leading: const AppRowLeading.icon(AppIcons.info),
          trailing: version == null
              ? AppRowTrailing.none
              : AppRowTrailing.note(ltr(version)),
        ),
      ],
    );
  }
}
