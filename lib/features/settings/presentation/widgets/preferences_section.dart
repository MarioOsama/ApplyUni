import 'package:apply_uni_app/core/extensions/context_l10n.dart';
import 'package:apply_uni_app/core/theme/app_icons.dart';
import 'package:apply_uni_app/core/widgets/widgets.dart';
import 'package:apply_uni_app/features/settings/presentation/widgets/settings_section.dart';
import 'package:flutter/widgets.dart';

/// The Preferences section (PR.1, ST.1): Language and Notifications.
///
/// Language shows the app's language in its own name and opens the picker.
/// Notifications shows the phone's permission for the app, "On" or "Off";
/// off is highlighted with a hint (ST.1), and a tap opens the phone's own
/// settings, so there is no switch here. [notificationsOn] null (the status
/// isn't read yet) shows the row with no value.
class PreferencesSection extends StatelessWidget {
  /// Creates the section.
  const PreferencesSection({
    required this.language,
    required this.onLanguage,
    required this.notificationsOn,
    required this.onNotifications,
    super.key,
  });

  /// The current language in its own name, as the Language row's value.
  final String language;

  /// Opens the language picker.
  final VoidCallback onLanguage;

  /// Whether the phone allows notifications for the app; null if unknown.
  final bool? notificationsOn;

  /// Opens the phone's notification settings for the app.
  final VoidCallback onNotifications;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final on = notificationsOn;
    return SettingsSection(
      title: l10n.settingsSectionPreferences,
      rows: [
        AppListRow(
          title: l10n.languageRowLabel,
          leading: const AppRowLeading.icon(AppIcons.globe),
          trailing: AppRowTrailing.value(language),
          onTap: onLanguage,
        ),
        AppListRow(
          title: l10n.notificationsLabel,
          subtitle: on == false ? l10n.settingsNotificationsOffHint : null,
          leading: const AppRowLeading.icon(AppIcons.bell),
          trailing: on == null
              ? AppRowTrailing.external
              : AppRowTrailing.externalValue(
                  on
                      ? l10n.settingsNotificationsOn
                      : l10n.settingsNotificationsOff,
                  alert: !on,
                ),
          onTap: onNotifications,
        ),
      ],
    );
  }
}
